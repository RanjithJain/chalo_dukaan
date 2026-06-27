import 'package:chalo_dukaan/data/datasources/bill_local_datasource.dart';
import 'package:chalo_dukaan/data/models/bill_model.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/repositories/bill_repository.dart';

class BillRepositoryImpl implements BillRepository {
  final BillLocalDataSource _localDataSource;

  BillRepositoryImpl(this._localDataSource);

  @override
  Future<String> createBill(Bill bill) async {
    final billModel = BillModel.fromEntity(bill);
    return await _localDataSource.insertBill(billModel);
  }

  @override
  Future<void> updateBill(Bill bill) async {
    final billModel = BillModel.fromEntity(bill);
    await _localDataSource.updateBill(billModel);
  }

  @override
  Future<void> deleteBill(String id) async {
    await _localDataSource.deleteBill(id);
  }

  @override
  Future<Bill?> getBill(String id) async {
    return await _localDataSource.getBill(id);
  }

  @override
  Future<List<Bill>> getAllBills() async {
    return await _localDataSource.getAllBills();
  }
}