import 'package:chalo_dukaan/domain/entities/bill.dart';

abstract class BillRepository {
  Future<String> createBill(Bill bill);
  Future<void> updateBill(Bill bill);
  Future<void> deleteBill(String id);
  Future<Bill?> getBill(String id);
  Future<List<Bill>> getAllBills();
}