// F6 + F7: seller promotion rules and the cost-sharing calculator.
//
// A seller can attach a PromotionRule to a promotion, for example
// "Buy 3, the 3rd is free". Promotions WITHOUT a rule keep using the
// existing quantity tiers, so nothing changes for them.
//
// Everything in this file is pure Dart (no Firebase, no widgets), so it is
// easy to test and to explain.

/// Which pricing system a deal uses. Every deal uses exactly ONE, so two
/// discounts are never applied at the same time.
///
/// Future option: a seller could explicitly combine both systems. Add a
/// `combined` value here and handle it in [PromotionCalculator]; until then
/// a deal with a promotion rule ignores its tier discounts.
enum PricingMethod {
  /// The team's existing quantity tiers (unit price drops as the group grows).
  tierPricing,

  /// A seller promotion rule (this file).
  sellerPromotion;

  static PricingMethod of(PromotionRule? rule) =>
      rule == null ? PricingMethod.tierPricing : PricingMethod.sellerPromotion;

  String get label => switch (this) {
    PricingMethod.tierPricing => 'Tier pricing',
    PricingMethod.sellerPromotion => 'Seller promotion',
  };
}

/// The two promotion types of the MVP.
enum PromotionRuleType {
  /// "Every Nth item is X% off" (100% = free).
  nthItemDiscount,

  /// "X% off the group total when the group buys at least N items".
  percentOffTotal,
}

/// A promotion configured by the SELLER. CoDeal applies exactly these
/// settings and never invents rules of its own.
class PromotionRule {
  const PromotionRule({
    required this.type,
    required this.minUnits,
    required this.discountPercent,
    this.nthItem,
    this.repeats = false,
    this.maxDiscountedItems,
    this.maxUnitsPerMember,
  });

  final PromotionRuleType type;

  /// Units the group needs before the promotion applies.
  final int minUnits;

  /// 1 to 100. 100 means "free".
  final int discountPercent;

  /// Nth-item only: every Nth item is discounted.
  final int? nthItem;

  /// Nth-item only: apply again for every further full set of N items?
  final bool repeats;

  /// Nth-item only: maximum number of discounted items (null = no cap).
  final int? maxDiscountedItems;

  /// Optional: maximum units one member may commit (null = no limit).
  final int? maxUnitsPerMember;

  /// The real number of units needed ("every 3rd item" needs at least 3).
  int get requiredUnits {
    if (type == PromotionRuleType.nthItemDiscount) {
      final n = nthItem ?? 1;
      return n > minUnits ? n : minUnits;
    }
    return minUnits;
  }

  /// Short title, e.g. "Buy 3, the 3rd is free" or "15% off from 4 items".
  String get title {
    if (type == PromotionRuleType.percentOffTotal) {
      return '$discountPercent% off when the group buys $minUnits+';
    }
    final n = nthItem ?? requiredUnits;
    return discountPercent >= 100
        ? 'Buy $n, the ${_ordinal(n)} is free'
        : 'Buy $n, the ${_ordinal(n)} is $discountPercent% off';
  }

  /// The rule in plain words, one line per setting.
  List<String> get descriptionLines {
    final lines = <String>[];
    if (type == PromotionRuleType.nthItemDiscount) {
      final n = nthItem ?? requiredUnits;
      final what = discountPercent >= 100 ? 'free' : '$discountPercent% off';
      lines.add(
        'Every ${_ordinal(n)} item is $what (the cheapest item gets it)',
      );
      if (!repeats) {
        lines.add('Applies once per group');
      } else if (maxDiscountedItems != null) {
        lines.add('Repeats · at most $maxDiscountedItems discounted items');
      } else {
        lines.add('Repeats for every $n items');
      }
    } else {
      lines.add('$discountPercent% off the group total from $minUnits items');
    }
    if (maxUnitsPerMember != null) {
      lines.add('Max $maxUnitsPerMember units per member');
    }
    lines.add(
      'The final total is shared in proportion to what each member orders',
    );
    return lines;
  }

  /// Reads the rule from a Firestore map. Returns null when the promotion has
  /// no rule (it then keeps using its quantity tiers) or the data is invalid.
  static PromotionRule? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final type = switch (map['type']) {
      'nthItemDiscount' => PromotionRuleType.nthItemDiscount,
      'percentOffTotal' => PromotionRuleType.percentOffTotal,
      _ => null,
    };
    if (type == null) return null;
    final percent = _int(map['discountPercent']);
    final minUnits = _int(map['minUnits']) ?? _int(map['nthItem']);
    if (percent == null || percent < 1 || percent > 100) return null;
    if (minUnits == null || minUnits < 1) return null;
    final nth = _int(map['nthItem']);
    if (type == PromotionRuleType.nthItemDiscount && (nth == null || nth < 1)) {
      return null;
    }
    return PromotionRule(
      type: type,
      minUnits: minUnits,
      discountPercent: percent,
      nthItem: nth,
      repeats: map['repeats'] == true,
      maxDiscountedItems: _positiveOrNull(map['maxDiscountedItems']),
      maxUnitsPerMember: _positiveOrNull(map['maxUnitsPerMember']),
    );
  }

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'minUnits': minUnits,
    'discountPercent': discountPercent,
    if (nthItem != null) 'nthItem': nthItem,
    'repeats': repeats,
    if (maxDiscountedItems != null) 'maxDiscountedItems': maxDiscountedItems,
    if (maxUnitsPerMember != null) 'maxUnitsPerMember': maxUnitsPerMember,
  };
}

/// What one member committed, as the calculator sees it.
class MemberOrder {
  const MemberOrder({
    required this.userId,
    required this.name,
    required this.units,
    required this.unitPrice,
  });

  final String userId;
  final String name;
  final int units;

  /// Normal price of one unit (in a team promotion: the promotion's base price).
  final int unitPrice;
}

/// F7 - turns member orders + the seller's rule into totals and shares.
class PromotionCalculator {
  PromotionCalculator._();

  /// [orders] must be in join order (earliest first): ties in rounding go to
  /// the member who joined first. [promotionEnded] = the seller's promotion
  /// deadline has passed, so no discount can be applied any more.
  static PromotionResult calculate({
    required PromotionRule rule,
    required List<MemberOrder> orders,
    bool promotionEnded = false,
  }) {
    // 1. One price per unit, and each member's original value.
    final unitPrices = <int>[];
    final originals = <int>[];
    for (final order in orders) {
      if (order.units <= 0 || order.unitPrice < 0) {
        originals.add(0); // invalid or empty order counts as nothing
        continue;
      }
      for (var u = 0; u < order.units; u++) {
        unitPrices.add(order.unitPrice);
      }
      originals.add(order.units * order.unitPrice);
    }
    final units = unitPrices.length;
    final originalTotal = originals.fold(0, (a, b) => a + b);

    // 2. Eligibility.
    final required = rule.requiredUnits;
    final conditionsMet = units >= required;
    final eligible = conditionsMet && !promotionEnded;

    // 3. Discount.
    var discount = 0;
    var discountedItems = 0;
    int? nextDiscountAt;
    var bestReached = false;
    switch (rule.type) {
      case PromotionRuleType.nthItemDiscount:
        final n = rule.nthItem ?? required;
        final fullSets = n <= 0 ? 0 : units ~/ n;
        var applications = rule.repeats ? fullSets : (fullSets > 0 ? 1 : 0);
        final cap = rule.maxDiscountedItems;
        if (cap != null && applications > cap) applications = cap;
        if (eligible) {
          discountedItems = applications;
          final cheapestFirst = [...unitPrices]..sort();
          for (final price in cheapestFirst.take(applications)) {
            discount += price * rule.discountPercent ~/ 100;
          }
        }
        if (!promotionEnded) {
          if (!conditionsMet) {
            nextDiscountAt = required;
          } else if (rule.repeats && !(cap != null && applications >= cap)) {
            nextDiscountAt = (fullSets + 1) * n;
          } else {
            bestReached = true;
          }
        }
      case PromotionRuleType.percentOffTotal:
        if (eligible) {
          discountedItems = units;
          discount = originalTotal * rule.discountPercent ~/ 100;
          bestReached = true;
        } else if (!promotionEnded) {
          nextDiscountAt = required;
        }
    }

    // 4. Final total and proportional shares.
    final finalTotal = originalTotal - discount;
    final shares = splitProportionally(originals, finalTotal);

    return PromotionResult(
      unitsCommitted: units,
      unitsRequired: required,
      isEligible: eligible,
      promotionEnded: promotionEnded,
      discountedItemCount: discountedItems,
      nextDiscountAtUnits: nextDiscountAt,
      bestDiscountReached: bestReached,
      originalTotal: originalTotal,
      discount: discount,
      finalTotal: finalTotal,
      shares: [
        for (var i = 0; i < orders.length; i++)
          MemberShare(
            userId: orders[i].userId,
            name: orders[i].name,
            units: orders[i].units,
            originalValue: originals[i],
            finalShare: shares[i],
          ),
      ],
    );
  }

  /// Splits [finalTotal] in proportion to [values], in whole DA, with the
  /// largest-remainder method. The result ALWAYS adds up to [finalTotal].
  /// Ties go to the earlier position (the member who joined first).
  static List<int> splitProportionally(List<int> values, int finalTotal) {
    final total = values.fold(0, (a, b) => a + b);
    if (total <= 0 || finalTotal <= 0) return List.filled(values.length, 0);

    final shares = <int>[];
    final remainders = <int>[];
    for (final value in values) {
      final exact = value * finalTotal; // whole-number maths, no doubles
      shares.add(exact ~/ total);
      remainders.add(exact % total);
    }
    var leftover = finalTotal - shares.fold(0, (a, b) => a + b);
    final order = List<int>.generate(values.length, (i) => i)
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (final i in order) {
      if (leftover == 0) break;
      shares[i]++;
      leftover--;
    }
    return shares;
  }
}

/// Everything F6 and F7 display for one group.
class PromotionResult {
  const PromotionResult({
    required this.unitsCommitted,
    required this.unitsRequired,
    required this.isEligible,
    required this.promotionEnded,
    required this.discountedItemCount,
    required this.nextDiscountAtUnits,
    required this.bestDiscountReached,
    required this.originalTotal,
    required this.discount,
    required this.finalTotal,
    required this.shares,
  });

  final int unitsCommitted;
  final int unitsRequired;
  final bool isEligible;
  final bool promotionEnded;
  final int discountedItemCount;
  final int? nextDiscountAtUnits;
  final bool bestDiscountReached;
  final int originalTotal;
  final int discount;
  final int finalTotal;
  final List<MemberShare> shares;

  int get unitsMissing =>
      unitsRequired > unitsCommitted ? unitsRequired - unitsCommitted : 0;

  double get unitsProgress => unitsRequired <= 0
      ? 1
      : (unitsCommitted / unitsRequired).clamp(0.0, 1.0).toDouble();

  MemberShare? shareFor(String userId) {
    for (final s in shares) {
      if (s.userId == userId) return s;
    }
    return null;
  }
}

/// One member's part of the final total.
class MemberShare {
  const MemberShare({
    required this.userId,
    required this.name,
    required this.units,
    required this.originalValue,
    required this.finalShare,
  });

  final String userId;
  final String name;
  final int units;
  final int originalValue;
  final int finalShare;

  int get savings => originalValue - finalShare;
}

String _ordinal(int n) {
  if (n % 100 >= 11 && n % 100 <= 13) return '${n}th';
  return switch (n % 10) {
    1 => '${n}st',
    2 => '${n}nd',
    3 => '${n}rd',
    _ => '${n}th',
  };
}

int? _int(Object? value) {
  if (value is num && value.isFinite) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

int? _positiveOrNull(Object? value) {
  final number = _int(value);
  return number != null && number > 0 ? number : null;
}

/// Group size options a buyer can pick when creating a group for a rule
/// promotion. The smallest option is the size that unlocks the promotion;
/// repeating promotions also offer each multiple; the largest is the
/// seller's maximum group size.
List<int> groupTargetOptions(PromotionRule rule, int maxGroupTarget) {
  final start = rule.requiredUnits;
  final max = maxGroupTarget < start ? start : maxGroupTarget;
  final options = <int>{start};
  if (rule.repeats) {
    for (var units = start * 2; units <= max; units += start) {
      options.add(units);
    }
  }
  options.add(max);
  return options.toList()..sort();
}
