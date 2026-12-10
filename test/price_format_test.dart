import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

void main() {
  test('keeps grouped Arabic prices in an isolated left-to-right run', () {
    expect(formatPrice(10000, 'دج'), '\u206610 000 دج\u2069');
    expect(formatPrice(10000.5, 'دج'), '\u206610 000.50 دج\u2069');
  });
}
