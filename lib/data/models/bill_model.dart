import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';
import 'bill_item_model.dart';

class BillModel extends Bill {
  const BillModel({
    super.id,
    required super.items,
    required super.totalAmount,
    required super.createdAt,
    super.customerName,
    super.customerPhone,
    super.isShared = false,
    super.isPrinted = false,
  });

  factory BillModel.fromEntity(Bill entity) {
    return BillModel(
      id: entity.id,
      items: entity.items,
      totalAmount: entity.totalAmount,
      createdAt: entity.createdAt,
      customerName: entity.customerName,
      customerPhone: entity.customerPhone,
      isShared: entity.isShared,
      isPrinted: entity.isPrinted,
    );
  }

  factory BillModel.fromMap(Map<String, dynamic> map, List<BillItem> items) {
    return BillModel(
      id: map['id']?.toString(),
      items: items,
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at']),
      customerName: map['customer_name']?.toString(),
      customerPhone: map['customer_phone']?.toString(),
      isShared: map['is_shared'] == 1,
      isPrinted: map['is_printed'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total_amount': totalAmount,
      'created_at': createdAt.toIso8601String(),
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'is_shared': isShared ? 1 : 0,
      'is_printed': isPrinted ? 1 : 0,
    };
  }

  factory BillModel.fromJson(Map<String, dynamic> json, List<BillItem> items) {
    return BillModel.fromMap(json, items);
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  @override
  BillModel copyWith({
    String? id,
    List<BillItem>? items,
    double? totalAmount,
    DateTime? createdAt,
    String? customerName,
    String? customerPhone,
    bool? isShared,
    bool? isPrinted,
  }) {
    return BillModel(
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
}