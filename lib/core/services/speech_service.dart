import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;
  bool _isInitialized = false;

  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Initialize Speech-to-Text
    final sttAvailable = await _speechToText.initialize(
      onError: (error) {
        print('STT Error: ${error.errorMsg}');
        _isListening = false;
      },
      onStatus: (status) {
        print('STT Status: $status');
        if (status == 'notListening') {
          _isListening = false;
        }
      },
    );

    // Initialize Text-to-Speech
    await _flutterTts.setLanguage('en-IN'); // English India for better Hindi pronunciation
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    // Set TTS completion handler
    _flutterTts.setCompletionHandler(() {
      print('TTS Completed');
    });

    _isInitialized = sttAvailable;
    return _isInitialized;
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }

    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }

  Future<void> startListening({
    required Function(String) onResult,
    String localeId = 'en_IN', // English India supports Hindi words
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return;
    }

    if (_isListening) {
      await stopListening();
    }

    _isListening = true;
    
    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          _isListening = false;
        }
      },
      listenFor: timeout,
      pauseFor: const Duration(seconds: 3),
      partialResults: false,
      localeId: localeId,
      onSoundLevelChange: (level) {
        // Handle sound level changes if needed
      },
    );
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      _isListening = false;
    }
  }

  List<LocaleName> get availableLocales => _speechToText.locales;

  bool get hasPermission => _speechToText.hasPermission;

  void dispose() {
    _flutterTts.stop();
    _speechToText.stop();
  }
}