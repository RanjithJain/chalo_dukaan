import 'package:chalo_dukaan/domain/entities/bill_item.dart';

class BillItemModel extends BillItem {
  const BillItemModel({
    super.id,
    super.billId,
    super.itemName,
    required super.quantity,
    required super.rate,
    required super.amount,
    required super.createdAt,
  });

  factory BillItemModel.fromEntity(BillItem entity) {
    return BillItemModel(
      id: entity.id,
      billId: entity.billId,
      itemName: entity.itemName,
      quantity: entity.quantity,
      rate: entity.rate,
      amount: entity.amount,
      createdAt: entity.createdAt,
    );
  }

  factory BillItemModel.fromMap(Map<String, dynamic> map) {
    return BillItemModel(
      id: map['id']?.toString(),
      billId: map['bill_id']?.toString(),
      itemName: map['item_name']?.toString(),
      quantity: map['quantity']?.toInt() ?? 0,
      rate: map['rate']?.toDouble() ?? 0.0,
      amount: map['amount']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bill_id': billId,
      'item_name': itemName,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory BillItemModel.fromJson(Map<String, dynamic> json) {
    return BillItemModel.fromMap(json);
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  @override
  BillItemModel copyWith({
    String? id,
    String? billId,
    String? itemName,
    int? quantity,
    double? rate,
    double? amount,
    DateTime? createdAt,
  }) {
    return BillItemModel(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      itemName: itemName ?? this.itemName,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}