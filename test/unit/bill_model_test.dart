import 'package:flutter_test/flutter_test.dart';
import 'package:chalo_dukaan/data/models/bill_model.dart';
import 'package:chalo_dukaan/data/models/bill_item_model.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';

void main() {
  group('BillModel', () {
    late DateTime testDate;
    late List<BillItem> testItems;

    setUp(() {
      testDate = DateTime.now();
      testItems = [
        BillItem(
          id: '1',
          itemName: 'Test Item 1',
          quantity: 2,
          rate: 100.0,
          amount: 200.0,
          createdAt: testDate,
        ),
        BillItem(
          id: '2',
          itemName: 'Test Item 2',
          quantity: 1,
          rate: 50.0,
          amount: 50.0,
          createdAt: testDate,
        ),
      ];
    });

    group('fromEntity', () {
      test('should create BillModel from Bill entity', () {
        // Arrange
        final bill = Bill(
          id: 'test_id',
          items: testItems,
          totalAmount: 250.0,
          createdAt: testDate,
          customerName: 'Test Customer',
          customerPhone: '1234567890',
          isShared: true,
          isPrinted: false,
        );

        // Act
        final billModel = BillModel.fromEntity(bill);

        // Assert
        expect(billModel.id, equals('test_id'));
        expect(billModel.items, equals(testItems));
        expect(billModel.totalAmount, equals(250.0));
        expect(billModel.createdAt, equals(testDate));
        expect(billModel.customerName, equals('Test Customer'));
        expect(billModel.customerPhone, equals('1234567890'));
        expect(billModel.isShared, isTrue);
        expect(billModel.isPrinted, isFalse);
      });
    });

    group('fromMap', () {
      test('should create BillModel from map', () {
        // Arrange
        final map = {
          'id': 'test_id',
          'total_amount': 250.0,
          'created_at': testDate.toIso8601String(),
          'customer_name': 'Test Customer',
          'customer_phone': '1234567890',
          'is_shared': 1,
          'is_printed': 0,
        };

        // Act
        final billModel = BillModel.fromMap(map, testItems);

        // Assert
        expect(billModel.id, equals('test_id'));
        expect(billModel.items, equals(testItems));
        expect(billModel.totalAmount, equals(250.0));
        expect(billModel.customerName, equals('Test Customer'));
        expect(billModel.customerPhone, equals('1234567890'));
        expect(billModel.isShared, isTrue);
        expect(billModel.isPrinted, isFalse);
      });

      test('should handle null values correctly', () {
        // Arrange
        final map = {
          'id': null,
          'total_amount': null,
          'created_at': testDate.toIso8601String(),
          'customer_name': null,
          'customer_phone': null,
          'is_shared': 0,
          'is_printed': 0,
        };

        // Act
        final billModel = BillModel.fromMap(map, []);

        // Assert
        expect(billModel.id, isNull);
        expect(billModel.totalAmount, equals(0.0));
        expect(billModel.customerName, isNull);
        expect(billModel.customerPhone, isNull);
        expect(billModel.isShared, isFalse);
        expect(billModel.isPrinted, isFalse);
      });
    });

    group('toMap', () {
      test('should convert BillModel to map correctly', () {
        // Arrange
        final billModel = BillModel(
          id: 'test_id',
          items: testItems,
          totalAmount: 250.0,
          createdAt: testDate,
          customerName: 'Test Customer',
          customerPhone: '1234567890',
          isShared: true,
          isPrinted: false,
        );

        // Act
        final map = billModel.toMap();

        // Assert
        expect(map['id'], equals('test_id'));
        expect(map['total_amount'], equals(250.0));
        expect(map['created_at'], equals(testDate.toIso8601String()));
        expect(map['customer_name'], equals('Test Customer'));
        expect(map['customer_phone'], equals('1234567890'));
        expect(map['is_shared'], equals(1));
        expect(map['is_printed'], equals(0));
      });

      test('should handle null values in toMap', () {
        // Arrange
        final billModel = BillModel(
          items: [],
          totalAmount: 0.0,
          createdAt: testDate,
        );

        // Act
        final map = billModel.toMap();

        // Assert
        expect(map['id'], isNull);
        expect(map['customer_name'], isNull);
        expect(map['customer_phone'], isNull);
        expect(map['is_shared'], equals(0));
        expect(map['is_printed'], equals(0));
      });
    });

    group('copyWith', () {
      test('should create copy with updated values', () {
        // Arrange
        final originalBill = BillModel(
          id: 'original_id',
          items: testItems,
          totalAmount: 250.0,
          createdAt: testDate,
          isShared: false,
          isPrinted: false,
        );

        // Act
        final copiedBill = originalBill.copyWith(
          id: 'new_id',
          isShared: true,
        );

        // Assert
        expect(copiedBill.id, equals('new_id'));
        expect(copiedBill.isShared, isTrue);
        expect(copiedBill.totalAmount, equals(250.0)); // unchanged
        expect(copiedBill.isPrinted, isFalse); // unchanged
      });
    });
  });

  group('BillItemModel', () {
    late DateTime testDate;

    setUp(() {
      testDate = DateTime.now();
    });

    group('fromEntity', () {
      test('should create BillItemModel from BillItem entity', () {
        // Arrange
        final billItem = BillItem(
          id: 'test_id',
          billId: 'bill_id',
          itemName: 'Test Item',
          quantity: 3,
          rate: 75.0,
          amount: 225.0,
          createdAt: testDate,
        );

        // Act
        final billItemModel = BillItemModel.fromEntity(billItem);

        // Assert
        expect(billItemModel.id, equals('test_id'));
        expect(billItemModel.billId, equals('bill_id'));
        expect(billItemModel.itemName, equals('Test Item'));
        expect(billItemModel.quantity, equals(3));
        expect(billItemModel.rate, equals(75.0));
        expect(billItemModel.amount, equals(225.0));
        expect(billItemModel.createdAt, equals(testDate));
      });
    });

    group('fromMap', () {
      test('should create BillItemModel from map', () {
        // Arrange
        final map = {
          'id': 'test_id',
          'bill_id': 'bill_id',
          'item_name': 'Test Item',
          'quantity': 3,
          'rate': 75.0,
          'amount': 225.0,
          'created_at': testDate.toIso8601String(),
        };

        // Act
        final billItemModel = BillItemModel.fromMap(map);

        // Assert
        expect(billItemModel.id, equals('test_id'));
        expect(billItemModel.billId, equals('bill_id'));
        expect(billItemModel.itemName, equals('Test Item'));
        expect(billItemModel.quantity, equals(3));
        expect(billItemModel.rate, equals(75.0));
        expect(billItemModel.amount, equals(225.0));
      });

      test('should handle null values correctly', () {
        // Arrange
        final map = {
          'id': null,
          'bill_id': null,
          'item_name': null,
          'quantity': null,
          'rate': null,
          'amount': null,
          'created_at': testDate.toIso8601String(),
        };

        // Act
        final billItemModel = BillItemModel.fromMap(map);

        // Assert
        expect(billItemModel.id, isNull);
        expect(billItemModel.billId, isNull);
        expect(billItemModel.itemName, isNull);
        expect(billItemModel.quantity, equals(0));
        expect(billItemModel.rate, equals(0.0));
        expect(billItemModel.amount, equals(0.0));
      });
    });

    group('toMap', () {
      test('should convert BillItemModel to map correctly', () {
        // Arrange
        final billItemModel = BillItemModel(
          id: 'test_id',
          billId: 'bill_id',
          itemName: 'Test Item',
          quantity: 3,
          rate: 75.0,
          amount: 225.0,
          createdAt: testDate,
        );

        // Act
        final map = billItemModel.toMap();

        // Assert
        expect(map['id'], equals('test_id'));
        expect(map['bill_id'], equals('bill_id'));
        expect(map['item_name'], equals('Test Item'));
        expect(map['quantity'], equals(3));
        expect(map['rate'], equals(75.0));
        expect(map['amount'], equals(225.0));
        expect(map['created_at'], equals(testDate.toIso8601String()));
      });
    });
  });
}