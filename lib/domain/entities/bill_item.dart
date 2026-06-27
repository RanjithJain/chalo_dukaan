class BillItem {
  final String? id;
  final String? billId;
  final String? itemName;
  final int quantity;
  final double rate;
  final double amount;
  final DateTime createdAt;

  const BillItem({
    this.id,
    this.billId,
    this.itemName,
    required this.quantity,
    required this.rate,
    required this.amount,
    required this.createdAt,
  });

  BillItem copyWith({
    String? id,
    String? billId,
    String? itemName,
    int? quantity,
    double? rate,
    double? amount,
    DateTime? createdAt,
  }) {
    return BillItem(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BillItem &&
        other.id == id &&
        other.billId == billId &&
        other.itemName == itemName &&
        other.quantity == quantity &&
        other.rate == rate &&
        other.amount == amount &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        billId.hashCode ^
        itemName.hashCode ^
        quantity.hashCode ^
        rate.hashCode ^
        amount.hashCode ^
        createdAt.hashCode;
  }

  @override
  String toString() {
    return 'BillItem(id: $id, billId: $billId, itemName: $itemName, quantity: $quantity, rate: $rate, amount: $amount, createdAt: $createdAt)';
  }
}