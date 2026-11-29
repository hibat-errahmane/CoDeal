class PriceTierModel {
  final int minQuantity;
  final double pricePerUnit;

  const PriceTierModel({required this.minQuantity, required this.pricePerUnit});

  // Check if this is an individual purchase.
  bool get isBuyAlone => minQuantity == 1;

  // Display label.
  String get label {
    return isBuyAlone ? 'Buy alone' : '$minQuantity+ group units';
  }

  // Calculate savings per unit.
  double savingsPerUnit(double basePrice) {
    final savings = basePrice - pricePerUnit;

    return savings > 0 ? savings : 0.0;
  }

  // Calculate the savings percentage.
  double savingsPercentage(double basePrice) {
    if (basePrice <= 0) return 0;

    return (savingsPerUnit(basePrice) / basePrice) * 100;
  }

  // Calculate subtotal for personal quantity.
  double calculateSubtotal(int quantity) {
    if (quantity <= 0) return 0;

    return pricePerUnit * quantity;
  }

  // Create a tier from Firestore.
  factory PriceTierModel.fromMap(Map<String, dynamic> map) {
    final quantity = _readNumber(
      map['minQuantity'] ??
          map['minQty'] ??
          map['quantity'] ??
          map['targetQuantity'] ??
          map['minUnits'] ??
          map['targetUnits'],
    );

    final price = _readNumber(
      map['pricePerUnit'] ?? map['unitPrice'] ?? map['price'],
    );

    if (quantity == null ||
        quantity <= 0 ||
        quantity != quantity.toInt() ||
        price == null ||
        price <= 0) {
      throw const FormatException('Invalid promotion price tier.');
    }

    return PriceTierModel(
      minQuantity: quantity.toInt(),
      pricePerUnit: price.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'minQuantity': minQuantity, 'pricePerUnit': pricePerUnit};
  }

  static num? _readNumber(dynamic value) {
    if (value is num) {
      return value.isFinite ? value : null;
    }

    if (value is String) {
      final number = num.tryParse(value);

      return number != null && number.isFinite ? number : null;
    }

    return null;
  }
}
