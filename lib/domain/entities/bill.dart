import 'bill_item.dart';

class Bill {
  final String? id;
  final List<BillItem> items;
  final double totalAmount;
  final DateTime createdAt;
  final String? customerName;
  final String? customerPhone;
  final bool isShared;
  final bool isPrinted;

  const Bill({
    this.id,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
    this.isShared = false,
    this.isPrinted = false,
  });

  Bill copyWith({
    String? id,
    List<BillItem>? items,
    double? totalAmount,
    DateTime? createdAt,
    String? customerName,
    String? customerPhone,
    bool? isShared,
    bool? isPrinted,
  }) {
    return Bill(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      isShared: isShared ?? this.isShared,
      isPrinted: isPrinted ?? this.isPrinted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Bill &&
        other.id == id &&
        other.items == items &&
        other.totalAmount == totalAmount &&
        other.createdAt == createdAt &&
        other.customerName == customerName &&
        other.customerPhone == customerPhone &&
        other.isShared == isShared &&
        other.isPrinted == isPrinted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        items.hashCode ^
        totalAmount.hashCode ^
        createdAt.hashCode ^
        customerName.hashCode ^
        customerPhone.hashCode ^
        isShared.hashCode ^
        isPrinted.hashCode;
  }

  @override
  String toString() {
    return 'Bill(id: $id, items: $items, totalAmount: $totalAmount, createdAt: $createdAt, customerName: $customerName, customerPhone: $customerPhone, isShared: $isShared, isPrinted: $isPrinted)';
  }
}