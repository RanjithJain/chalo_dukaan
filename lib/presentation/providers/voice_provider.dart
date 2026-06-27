import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chalo_dukaan/core/services/speech_service.dart';
import 'package:chalo_dukaan/core/services/voice_command_service.dart';
import 'package:chalo_dukaan/presentation/providers/providers.dart';
import 'package:chalo_dukaan/presentation/providers/billing_provider.dart';

enum VoiceState {
  idle,
  listening,
  processing,
  speaking,
  error,
}

class VoiceEngineState {
  final VoiceState state;
  final String? currentCommand;
  final String? lastRecognizedText;
  final String? errorMessage;
  final bool isInitialized;

  const VoiceEngineState({
    this.state = VoiceState.idle,
    this.currentCommand,
    this.lastRecognizedText,
    this.errorMessage,
    this.isInitialized = false,
  });

  VoiceEngineState copyWith({
    VoiceState? state,
    String? currentCommand,
    String? lastRecognizedText,
    String? errorMessage,
    bool? isInitialized,
    bool clearError = false,
  }) {
    return VoiceEngineState(
      state: state ?? this.state,
      currentCommand: currentCommand ?? this.currentCommand,
      lastRecognizedText: lastRecognizedText ?? this.lastRecognizedText,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class VoiceEngineNotifier extends StateNotifier<VoiceEngineState> {
  final Ref ref;
  late final SpeechService _speechService;
  late final VoiceCommandService _voiceCommandService;

  VoiceEngineNotifier(this.ref) : super(const VoiceEngineState()) {
    _speechService = ref.read(speechServiceProvider);
    _voiceCommandService = ref.read(voiceCommandServiceProvider);
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final initialized = await _speechService.initialize();
      state = state.copyWith(isInitialized: initialized);
      
      if (initialized) {
        // Welcome message
        await _speak(_voiceCommandService.generateWelcomeMessage());
      } else {
        state = state.copyWith(
          state: VoiceState.error,
          errorMessage: 'Failed to initialize voice services',
        );
      }
    } catch (e) {
      state = state.copyWith(
        state: VoiceState.error,
        errorMessage: 'Error initializing voice engine: $e',
      );
    }
  }

  Future<void> startListening() async {
    if (state.state == VoiceState.listening) return;
    
    state = state.copyWith(state: VoiceState.listening, clearError: true);
    
    try {
      await _speechService.startListening(
        onResult: _processVoiceCommand,
        timeout: const Duration(seconds: 10),
      );
      
      // Update billing provider listening state
      ref.read(billingProvider.notifier).setListening(true);
    } catch (e) {
      state = state.copyWith(
        state: VoiceState.error,
        errorMessage: 'Failed to start listening: $e',
      );
      ref.read(billingProvider.notifier).setListening(false);
    }
  }

  Future<void> stopListening() async {
    if (state.state != VoiceState.listening) return;
    
    await _speechService.stopListening();
    state = state.copyWith(state: VoiceState.idle);
    ref.read(billingProvider.notifier).setListening(false);
  }

  void _processVoiceCommand(String recognizedText) async {
    if (recognizedText.isEmpty) return;
    
    state = state.copyWith(
      state: VoiceState.processing,
      lastRecognizedText: recognizedText,
    );
    
    ref.read(billingProvider.notifier).setLastVoiceCommand(recognizedText);
    
    try {
      // Check for new bill command
      if (_voiceCommandService.isNewBillCommand(recognizedText)) {
        await _handleNewBillCommand();
        return;
      }
      
      // Check for WhatsApp command
      if (_voiceCommandService.isWhatsAppCommand(recognizedText)) {
        await _handleWhatsAppCommand();
        return;
      }
      
      // Check for print command
      if (_voiceCommandService.isPrintCommand(recognizedText)) {
        await _handlePrintCommand();
        return;
      }
      
      // Try to parse as order command
      final billItem = _voiceCommandService.parseOrderCommand(recognizedText);
      if (billItem != null) {
        await _handleOrderCommand(billItem);
        return;
      }
      
      // If no command matched
      await _handleUnknownCommand();
      
    } catch (e) {
      state = state.copyWith(
        state: VoiceState.error,
        errorMessage: 'Error processing command: $e',
      );
    }
  }

  Future<void> _handleNewBillCommand() async {
    ref.read(billingProvider.notifier).startNewBill();
    await _speak(_voiceCommandService.generateBillCreatedMessage());
    state = state.copyWith(state: VoiceState.idle);
  }

  Future<void> _handleOrderCommand(billItem) async {
    ref.read(billingProvider.notifier).addItem(billItem);
    final billingState = ref.read(billingProvider);
    
    // Save bill automatically
    await ref.read(billingProvider.notifier).saveBill();
    
    // Announce the bill total
    final message = _voiceCommandService.generateBillSummary(billingState.totalAmount);
    await _speak(message);
    
    // Ask for next action
    await _speak(_voiceCommandService.generateActionPrompt());
    
    state = state.copyWith(state: VoiceState.idle);
  }

  Future<void> _handleWhatsAppCommand() async {
    final billingState = ref.read(billingProvider);
    if (billingState.currentBill == null) {
      await _speak('Pehle bill banayiye. No bill to share.');
      state = state.copyWith(state: VoiceState.idle);
      return;
    }
    
    await _speak('WhatsApp share kar raha hun...');
    
    try {
      final sharingService = ref.read(sharingServiceProvider);
      final success = await sharingService.shareToWhatsApp(billingState.currentBill!);
      
      if (success) {
        await _speak('WhatsApp share ho gaya!');
      } else {
        await _speak('WhatsApp share nahi hua. Try again.');
      }
    } catch (e) {
      await _speak('WhatsApp share mein problem hai.');
    }
    
    state = state.copyWith(state: VoiceState.idle);
  }

  Future<void> _handlePrintCommand() async {
    final billingState = ref.read(billingProvider);
    if (billingState.currentBill == null) {
      await _speak('Pehle bill banayiye. No bill to print.');
      state = state.copyWith(state: VoiceState.idle);
      return;
    }
    
    await _speak('Print kar raha hun...');
    
    try {
      final pdfService = ref.read(pdfServiceProvider);
      final pdfData = await pdfService.generateBillPdf(billingState.currentBill!);
      await pdfService.printPdf(pdfData);
      
      await _speak('Print ho gaya!');
    } catch (e) {
      await _speak('Print mein problem hai.');
    }
    
    state = state.copyWith(state: VoiceState.idle);
  }

  Future<void> _handleUnknownCommand() async {
    await _speak(_voiceCommandService.generateErrorMessage());
    state = state.copyWith(state: VoiceState.idle);
  }

  Future<void> _speak(String text) async {
    state = state.copyWith(state: VoiceState.speaking);
    await _speechService.speak(text);
    
    // Wait for speech to complete
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (state.state == VoiceState.speaking) {
      state = state.copyWith(state: VoiceState.idle);
    }
  }

  Future<void> speak(String text) async {
    await _speak(text);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _speechService.dispose();
    super.dispose();
  }
}

final voiceEngineProvider = StateNotifierProvider<VoiceEngineNotifier, VoiceEngineState>((ref) {
  return VoiceEngineNotifier(ref);
});