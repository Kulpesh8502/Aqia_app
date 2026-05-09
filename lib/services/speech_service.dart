import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isListening = false;
  bool _isInitialized = false;
  
  // Initialize speech to text
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
        }
      },
      onError: (error) {
        _isListening = false;
      },
    );
    
    _isInitialized = available;
    
    // Initialize TTS
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    
    return available;
  }
  
  // Start listening
  Future<void> startListening({
    required Function(String) onResult,
    Function()? onError,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    if (_isListening) return;
    
    _isListening = true;
    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          _isListening = false;
        }
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: "en_US",
      onSoundLevelChange: (level) {},
      cancelOnError: true,
      listenMode: stt.ListenMode.confirmation,
    );
  }
  
  // Stop listening
  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }
  }
  
  // Cancel listening
  Future<void> cancelListening() async {
    if (_isListening) {
      await _speech.cancel();
      _isListening = false;
    }
  }
  
  // Check if listening
  bool get isListening => _isListening;
  
  // Speak text
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }
  
  // Stop speaking
  Future<void> stopSpeaking() async {
    await _tts.stop();
  }
  
  // Dispose
  void dispose() {
    _speech.cancel();
    _tts.stop();
  }
}

