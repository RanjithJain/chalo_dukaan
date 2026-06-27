import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/domain/entities/bill.dart';
import 'package:chalo_dukaan/domain/entities/bill_item.dart';
import 'package:chalo_dukaan/presentation/providers/providers.dart';

class BillingState {
  final Bill? currentBill;
  final List<BillItem> items;
  final double totalAmount;
  final bool isListening;
  final bool isProcessing;
  final String? errorMessage;
  final String? lastVoiceCommand;

  const BillingState({
    this.currentBill,
    this.items = const [],
    this.totalAmount = 0.0,
    this.isListening = false,
    this.isProcessing = false,
    this.errorMessage,
    this.lastVoiceCommand,
  });

  BillingState copyWith({
    Bill? currentBill,
    List<BillItem>? items,
    double? totalAmount,
    bool? isListening,
    bool? isProcessing,
    String? errorMessage,
    String? lastVoiceCommand,
    bool clearError = false,
  }) {
    return BillingState(
      currentBill: currentBill ?? this.currentBill,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      isListening: isListening ?? this.isListening,
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastVoiceCommand: lastVoiceCommand ?? this.lastVoiceCommand,
    );
  }
}

class BillingNotifier extends StateNotifier<BillingState> {
  final Ref ref;

  BillingNotifier(this.ref) : super(const BillingState());

  void startNewBill() {
    final items = <BillItem>[];
    final totalAmount = 0.0;
    
    state = state.copyWith(
      items: items,
      totalAmount: totalAmount,
      currentBill: null,
      clearError: true,
    );
  }

  void addItem(BillItem item) {
    final updatedItems = [...state.items, item];
    final totalAmount = updatedItems.fold(0.0, (sum, item) => sum + item.amount);
    
    state = state.copyWith(
      items: updatedItems,
      totalAmount: totalAmount,
      clearError: true,
    );
  }

  void removeItem(int index) {
    if (index >= 0 && index < state.items.length) {
      final updatedItems = [...state.items];
      updatedItems.removeAt(index);
      final totalAmount = updatedItems.fold(0.0, (sum, item) => sum + item.amount);
      
      state = state.copyWith(
        items: updatedItems,
        totalAmount: totalAmount,
      );
    }
  }

  void updateItem(int index, BillItem newItem) {
    if (index >= 0 && index < state.items.length) {
      final updatedItems = [...state.items];
      updatedItems[index] = newItem;
      final totalAmount = updatedItems.fold(0.0, (sum, item) => sum + item.amount);
      
      state = state.copyWith(
        items: updatedItems,
        totalAmount: totalAmount,
      );
    }
  }

  Future<String?> saveBill() async {
    if (state.items.isEmpty) {
      state = state.copyWith(errorMessage: 'No items to save');
      return null;
    }

    state = state.copyWith(isProcessing: true, clearError: true);
    
    try {
      final bill = Bill(
        items: state.items,
        totalAmount: state.totalAmount,
        createdAt: DateTime.now(),
      );

      final billRepository = ref.read(billRepositoryProvider);
      final billId = await billRepository.createBill(bill);
      
      final savedBill = bill.copyWith(id: billId);
      
      state = state.copyWith(
        currentBill: savedBill,
        isProcessing: false,
      );
      
      return billId;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Failed to save bill: $e',
      );
      return null;
    }
  }

  void setListening(bool isListening) {
    state = state.copyWith(isListening: isListening);
  }

  void setProcessing(bool isProcessing) {
    state = state.copyWith(isProcessing: isProcessing);
  }

  void setLastVoiceCommand(String command) {
    state = state.copyWith(lastVoiceCommand: command);
  }

  void setError(String error) {
    state = state.copyWith(errorMessage: error);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearBill() {
    state = const BillingState();
  }
}

final billingProvider = StateNotifierProvider<BillingNotifier, BillingState>((ref) {
  return BillingNotifier(ref);
});