import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/presentation/providers/voice_provider.dart';
import 'package:chalo_dukaan/presentation/providers/billing_provider.dart';

class VoiceControlWidget extends ConsumerWidget {
  const VoiceControlWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceState = ref.watch(voiceEngineProvider);
    final billingState = ref.watch(billingProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Voice Status
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusIcon(voiceState.state),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getStatusText(voiceState, billingState),
                  style: TextStyle(
                    fontSize: 14,
                    color: _getStatusColor(voiceState.state),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Control Buttons
          Row(
            children: [
              // Listen Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: voiceState.state == VoiceState.listening
                      ? () async {
                          await ref.read(voiceEngineProvider.notifier).stopListening();
                        }
                      : voiceState.state == VoiceState.idle
                          ? () async {
                              await ref.read(voiceEngineProvider.notifier).startListening();
                            }
                          : null,
                  icon: Icon(
                    voiceState.state == VoiceState.listening
                        ? Icons.stop
                        : Icons.mic,
                    size: 20,
                  ),
                  label: Text(
                    voiceState.state == VoiceState.listening ? 'Stop' : 'Listen',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: voiceState.state == VoiceState.listening
                        ? Colors.red
                        : const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Speak Button (for testing)
              ElevatedButton.icon(
                onPressed: voiceState.state == VoiceState.idle
                    ? () async {
                        await ref.read(voiceEngineProvider.notifier).speak(
                          'Test message. Voice working properly.'
                        );
                      }
                    : null,
                icon: const Icon(Icons.volume_up, size: 20),
                label: const Text('Test'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          
          // Last Command Display
          if (voiceState.lastRecognizedText != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last Command:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    voiceState.lastRecognizedText!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Error Display
          if (voiceState.errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, size: 20, color: Colors.red[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      voiceState.errorMessage!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red[700],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(voiceEngineProvider.notifier).clearError();
                    },
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(VoiceState state) {
    IconData iconData;
    Color color;

    switch (state) {
      case VoiceState.listening:
        iconData = Icons.hearing;
        color = Colors.red;
        break;
      case VoiceState.processing:
        iconData = Icons.psychology;
        color = Colors.orange;
        break;
      case VoiceState.speaking:
        iconData = Icons.record_voice_over;
        color = Colors.green;
        break;
      case VoiceState.error:
        iconData = Icons.error;
        color = Colors.red;
        break;
      default:
        iconData = Icons.mic_off;
        color = Colors.grey;
    }

    return Icon(iconData, size: 20, color: color);
  }

  String _getStatusText(VoiceEngineState voiceState, BillingState billingState) {
    switch (voiceState.state) {
      case VoiceState.listening:
        return 'सुन रहा हूं... बोलिए';
      case VoiceState.processing:
        return 'समझ रहा हूं...';
      case VoiceState.speaking:
        return 'बोल रहा हूं...';
      case VoiceState.error:
        return 'Error occurred';
      default:
        if (billingState.items.isEmpty) {
          return 'Ready to listen - Say "नया बिल बनाओ"';
        } else {
          return 'Add items or say "WhatsApp" / "Print"';
        }
    }
  }

  Color _getStatusColor(VoiceState state) {
    switch (state) {
      case VoiceState.listening:
        return Colors.red;
      case VoiceState.processing:
        return Colors.orange;
      case VoiceState.speaking:
        return Colors.green;
      case VoiceState.error:
        return Colors.red;
      default:
        return Colors.grey[600]!;
    }
  }
}