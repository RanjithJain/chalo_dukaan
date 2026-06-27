import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:chalo_dukaan/data/repositories/bill_repository_impl.dart';
import 'package:chalo_dukaan/data/datasources/bill_local_datasource.dart';
import 'package:chalo_dukaan/data/models/bill_model.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';

import 'bill_repository_test.mocks.dart';

@GenerateMocks([BillLocalDataSource])
void main() {
  group('BillRepositoryImpl', () {
    late BillRepositoryImpl repository;
    late MockBillLocalDataSource mockLocalDataSource;

    setUp(() {
      mockLocalDataSource = MockBillLocalDataSource();
      repository = BillRepositoryImpl(mockLocalDataSource);
    });

    group('createBill', () {
      test('should return bill id when bill is created successfully', () async {
        // Arrange
        final billItems = [
          BillItem(
            quantity: 2,
            rate: 100.0,
            amount: 200.0,
            createdAt: DateTime.now(),
            itemName: 'Test Item',
          ),
        ];
        
        final bill = Bill(
          items: billItems,
          totalAmount: 200.0,
          createdAt: DateTime.now(),
        );

        const expectedId = 'test_bill_id';
        when(mockLocalDataSource.insertBill(any)).thenAnswer((_) async => expectedId);

        // Act
        final result = await repository.createBill(bill);

        // Assert
        expect(result, equals(expectedId));
        verify(mockLocalDataSource.insertBill(any)).called(1);
      });

      test('should throw exception when local data source throws', () async {
        // Arrange
        final bill = Bill(
          items: [],
          totalAmount: 0.0,
          createdAt: DateTime.now(),
        );

        when(mockLocalDataSource.insertBill(any)).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(() => repository.createBill(bill), throwsException);
      });
    });

    group('updateBill', () {
      test('should call local data source update method', () async {
        // Arrange
        final bill = Bill(
          id: 'test_id',
          items: [],
          totalAmount: 0.0,
          createdAt: DateTime.now(),
        );

        when(mockLocalDataSource.updateBill(any)).thenAnswer((_) async {});

        // Act
        await repository.updateBill(bill);

        // Assert
        verify(mockLocalDataSource.updateBill(any)).called(1);
      });
    });

    group('deleteBill', () {
      test('should call local data source delete method with correct id', () async {
        // Arrange
        const billId = 'test_bill_id';
        when(mockLocalDataSource.deleteBill(billId)).thenAnswer((_) async {});

        // Act
        await repository.deleteBill(billId);

        // Assert
        verify(mockLocalDataSource.deleteBill(billId)).called(1);
      });
    });

    group('getBill', () {
      test('should return bill when found', () async {
        // Arrange
        const billId = 'test_bill_id';
        final expectedBill = BillModel(
          id: billId,
          items: [],
          totalAmount: 0.0,
          createdAt: DateTime.now(),
        );

        when(mockLocalDataSource.getBill(billId)).thenAnswer((_) async => expectedBill);

        // Act
        final result = await repository.getBill(billId);

        // Assert
        expect(result, isNotNull);
        expect(result!.id, equals(billId));
        verify(mockLocalDataSource.getBill(billId)).called(1);
      });

      test('should return null when bill not found', () async {
        // Arrange
        const billId = 'non_existent_id';
        when(mockLocalDataSource.getBill(billId)).thenAnswer((_) async => null);

        // Act
        final result = await repository.getBill(billId);

        // Assert
        expect(result, isNull);
        verify(mockLocalDataSource.getBill(billId)).called(1);
      });
    });

    group('getAllBills', () {
      test('should return list of bills', () async {
        // Arrange
        final expectedBills = [
          BillModel(
            id: 'bill_1',
            items: [],
            totalAmount: 100.0,
            createdAt: DateTime.now(),
          ),
          BillModel(
            id: 'bill_2',
            items: [],
            totalAmount: 200.0,
            createdAt: DateTime.now(),
          ),
        ];

        when(mockLocalDataSource.getAllBills()).thenAnswer((_) async => expectedBills);

        // Act
        final result = await repository.getAllBills();

        // Assert
        expect(result, hasLength(2));
        expect(result[0].id, equals('bill_1'));
        expect(result[1].id, equals('bill_2'));
        verify(mockLocalDataSource.getAllBills()).called(1);
      });

      test('should return empty list when no bills found', () async {
        // Arrange
        when(mockLocalDataSource.getAllBills()).thenAnswer((_) async => []);

        // Act
        final result = await repository.getAllBills();

        // Assert
        expect(result, isEmpty);
        verify(mockLocalDataSource.getAllBills()).called(1);
      });
    });
  });
}