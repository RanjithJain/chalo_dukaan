import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:chalo_dukaan/presentation/providers/billing_provider.dart';
import 'package:chalo_dukaan/presentation/providers/voice_provider.dart';
import 'package:chalo_dukaan/presentation/pages/bill_display_page.dart';
import 'package:chalo_dukaan/presentation/widgets/voice_control_widget.dart';
import 'package:chalo_dukaan/presentation/widgets/bill_item_widget.dart';

class BillingPage extends ConsumerWidget {
  const BillingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billingState = ref.watch(billingProvider);
    final voiceState = ref.watch(voiceEngineProvider);

    // Navigate to bill display when bill is saved
    ref.listen<BillingState>(billingProvider, (previous, next) {
      if (previous?.currentBill == null && next.currentBill != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => BillDisplayPage(bill: next.currentBill!),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Chalo Dukaan - New Bill',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (billingState.items.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                final billId = await ref.read(billingProvider.notifier).saveBill();
                if (billId != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => BillDisplayPage(
                        bill: billingState.currentBill!,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text(
                'Save',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Header with total
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Total Amount',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${billingState.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${billingState.items.length} item(s)',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          
          // Items list
          Expanded(
            child: billingState.items.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: billingState.items.length,
                    itemBuilder: (context, index) {
                      final item = billingState.items[index];
                      return BillItemWidget(
                        item: item,
                        index: index,
                        onRemove: () {
                          ref.read(billingProvider.notifier).removeItem(index);
                        },
                        onEdit: (newItem) {
                          ref.read(billingProvider.notifier).updateItem(index, newItem);
                        },
                      );
                    },
                  ),
          ),
          
          // Voice control
          const VoiceControlWidget(),
          
          // Action buttons
          if (billingState.items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: billingState.isProcessing
                          ? null
                          : () async {
                              final billId = await ref.read(billingProvider.notifier).saveBill();
                              if (billId != null && context.mounted) {
                                await ref.read(voiceEngineProvider.notifier).speak(
                                  "Bill saved successfully!"
                                );
                              }
                            },
                      icon: billingState.isProcessing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(billingState.isProcessing ? 'Saving...' : 'Save Bill'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(billingProvider.notifier).clearBill();
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.mic,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          Text(
            'Ready to Listen',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Speak your order:\n"2 bottle 100"',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'या हिंदी में:\n"2 बोतल 100 रुपये"',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}