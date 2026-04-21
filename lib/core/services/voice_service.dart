import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Encapsulates all Speech-To-Text logic for Mitra AI.
/// Provides a clean API over the speech_to_text package.
class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();

  /// Whether the STT engine initialized successfully.
  bool _isAvailable = false;

  /// Notifier for active listening state — observe this in UI.
  final ValueNotifier<bool> isListening = ValueNotifier(false);

  /// Notifier for error messages.
  final ValueNotifier<String?> errorMessage = ValueNotifier(null);

  // ─────────────────────────────────────────────
  // Init
  // ─────────────────────────────────────────────

  /// Must be called once before using [startListening].
  Future<void> init() async {
    // Ensure mic permission is granted
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      debugPrint('🎙 VoiceService: Mic permission denied.');
      errorMessage.value = 'Microphone permission denied.';
      return;
    }

    _isAvailable = await _speech.initialize(
      onError: (error) {
        debugPrint('🎙 VoiceService error: ${error.errorMsg}');
        isListening.value = false;
        // Surface "no speech" as a friendly message
        if (error.errorMsg == 'error_no_match' ||
            error.errorMsg == 'error_speech_timeout') {
          errorMessage.value = "Couldn't hear you, please try again.";
        } else {
          errorMessage.value = error.errorMsg;
        }
      },
      onStatus: (status) {
        debugPrint('🎙 VoiceService status: $status');
        if (status == 'done' || status == 'notListening') {
          isListening.value = false;
        }
      },
    );

    debugPrint(
      _isAvailable
          ? '🎙 VoiceService: STT ready.'
          : '🎙 VoiceService: STT not available on this device.',
    );
  }

  // ─────────────────────────────────────────────
  // Listen
  // ─────────────────────────────────────────────

  /// Start listening. [onResult] is called with partial and final words.
  /// [onDone] is called when listening ends (by silence or stopListening()).
  Future<void> startListening({
    required void Function(String words, bool isFinal) onResult,
    VoidCallback? onDone,
    String localeId = 'en_US',
  }) async {
    if (!_isAvailable) {
      debugPrint('🎙 VoiceService: Not available, cannot listen.');
      errorMessage.value = 'Speech recognition not available.';
      return;
    }

    if (_speech.isListening) {
      debugPrint('🎙 VoiceService: Already listening.');
      return;
    }

    errorMessage.value = null;
    isListening.value = true;

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        final words = result.recognizedWords;
        debugPrint(
          '🎙 Recognized: "$words" (final: ${result.finalResult})',
        );
        onResult(words, result.finalResult);

        if (result.finalResult) {
          isListening.value = false;
          onDone?.call();
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      localeId: localeId,
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      ),
    );
  }

  // ─────────────────────────────────────────────
  // Stop
  // ─────────────────────────────────────────────

  /// Manually stop listening.
  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
    isListening.value = false;
    debugPrint('🎙 VoiceService: Stopped listening.');
  }

  // ─────────────────────────────────────────────
  // Dispose
  // ─────────────────────────────────────────────

  void dispose() {
    _speech.cancel();
    isListening.dispose();
    errorMessage.dispose();
    debugPrint('🎙 VoiceService: Disposed.');
  }
}
