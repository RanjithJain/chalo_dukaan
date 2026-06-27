import 'package:sqflite/sqflite.dart';
import 'package:chalo_dukaan/core/database/database_helper.dart';
import 'package:chalo_dukaan/data/models/bill_model.dart';
import 'package:chalo_dukaan/data/models/bill_item_model.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';

abstract class BillLocalDataSource {
  Future<String> insertBill(BillModel bill);
  Future<void> updateBill(BillModel bill);
  Future<void> deleteBill(String id);
  Future<BillModel?> getBill(String id);
  Future<List<BillModel>> getAllBills();
  Future<void> insertBillItem(BillItemModel item);
  Future<List<BillItemModel>> getBillItems(String billId);
}

class BillLocalDataSourceImpl implements BillLocalDataSource {
  final DatabaseHelper _databaseHelper;

  BillLocalDataSourceImpl(this._databaseHelper);

  @override
  Future<String> insertBill(BillModel bill) async {
    final db = await _databaseHelper.database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    
    final billWithId = bill.copyWith(id: id);
    
    await db.insert(
      'bills',
      billWithId.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Insert bill items
    for (final item in bill.items) {
      final itemModel = BillItemModel.fromEntity(item);
      final itemWithIds = itemModel.copyWith(
        id: DateTime.now().millisecondsSinceEpoch.toString() + 
            item.hashCode.toString(),
        billId: id,
      );
      
      await db.insert(
        'bill_items',
        itemWithIds.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    return id;
  }

  @override
  Future<void> updateBill(BillModel bill) async {
    final db = await _databaseHelper.database;
    
    await db.update(
      'bills',
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  @override
  Future<void> deleteBill(String id) async {
    final db = await _databaseHelper.database;
    
    await db.delete(
      'bills',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<BillModel?> getBill(String id) async {
    final db = await _databaseHelper.database;
    
    final billMaps = await db.query(
      'bills',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (billMaps.isEmpty) return null;

    final items = await getBillItems(id);
    
    return BillModel.fromMap(billMaps.first, items);
  }

  @override
  Future<List<BillModel>> getAllBills() async {
    final db = await _databaseHelper.database;
    
    final billMaps = await db.query(
      'bills',
      orderBy: 'created_at DESC',
    );

    final bills = <BillModel>[];
    
    for (final billMap in billMaps) {
      final id = billMap['id'] as String;
      final items = await getBillItems(id);
      bills.add(BillModel.fromMap(billMap, items));
    }

    return bills;
  }

  @override
  Future<void> insertBillItem(BillItemModel item) async {
    final db = await _databaseHelper.database;
    
    await db.insert(
      'bill_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<BillItemModel>> getBillItems(String billId) async {
    final db = await _databaseHelper.database;
    
    final itemMaps = await db.query(
      'bill_items',
      where: 'bill_id = ?',
      whereArgs: [billId],
      orderBy: 'created_at ASC',
    );

    return itemMaps.map((map) => BillItemModel.fromMap(map)).toList();
  }
}