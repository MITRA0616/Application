import 'package:flutter/foundation.dart';
import 'package:mitra/core/services/tts_service.dart';
import 'package:mitra/core/services/voice_service.dart';

/// Manages the Voice Assistant Mode state for ChatScreen.
///
/// Responsibilities:
///  - Toggle hands-free Voice Mode ON/OFF
///  - Coordinate the listen → AI → speak → listen again loop
///  - Surface isListening, isSpeaking, isVoiceMode to the UI
class VoiceModeController extends ChangeNotifier {
  final VoiceService _voiceService;
  final TTSService _ttsService;

  VoiceModeController({
    required VoiceService voiceService,
    required TTSService ttsService,
  })  : _voiceService = voiceService,
        _ttsService = ttsService {
    // Wire TTS completion → auto listen in voice mode
    _ttsService.onSpeakingComplete = _onTTSDone;

    // Mirror service notifiers into this controller so widgets can use
    // a single ChangeNotifier instead of multiple ValueListenableBuilders.
    _voiceService.isListening.addListener(_onListeningChanged);
    _ttsService.isSpeaking.addListener(_onSpeakingChanged);
  }

  // ─────────────────────────────────────────────
  // State
  // ─────────────────────────────────────────────

  bool _isVoiceMode = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isDisposed = false;

  /// Whether hands-free loop is active.
  bool get isVoiceMode => _isVoiceMode;

  /// Whether STT is currently listening.
  bool get isListening => _isListening;

  /// Whether TTS is currently speaking.
  bool get isSpeaking => _isSpeaking;

  /// Callback set by ChatScreen to send recognized text to AI.
  void Function(String text)? onSendMessage;

  // ─────────────────────────────────────────────
  // Voice Mode Toggle
  // ─────────────────────────────────────────────

  /// Toggles Voice Mode ON/OFF.
  /// When turned ON, immediately starts listening.
  Future<void> toggleVoiceMode() async {
    _isVoiceMode = !_isVoiceMode;
    notifyListeners();

    if (_isVoiceMode) {
      debugPrint('🤖 Voice Mode: ON — starting listen loop');
      await startListening();
    } else {
      debugPrint('🤖 Voice Mode: OFF — stopping all voice activity');
      await stopAll();
    }
  }

  // ─────────────────────────────────────────────
  // Mic Button (manual mode)
  // ─────────────────────────────────────────────

  /// Toggle listening on/off (used by mic button tap in normal mode).
  Future<void> toggleListening() async {
    if (_isListening) {
      await _voiceService.stopListening();
    } else {
      await startListening();
    }
  }

  // ─────────────────────────────────────────────
  // Listen
  // ─────────────────────────────────────────────

  Future<void> startListening() async {
    if (_isSpeaking) {
      debugPrint('🎙 Waiting for TTS to finish before listening…');
      return; // Don't listen while speaking
    }

    await _voiceService.startListening(
      onResult: (words, isFinal) {
        if (isFinal && words.isNotEmpty) {
          debugPrint('🎙 Final result: "$words" → sending to AI');
          onSendMessage?.call(words);
        }
      },
      onDone: () {
        // If no final result and voice mode is OFF, nothing to do.
        // If voice mode is ON and nothing spoke, re-listen.
        if (_isVoiceMode && !_isSpeaking) {
          _restartListenAfterDelay();
        }
      },
    );
  }

  /// Stop listening and speaking.
  Future<void> stopAll() async {
    await _voiceService.stopListening();
    await _ttsService.stop();
  }

  // ─────────────────────────────────────────────
  // TTS
  // ─────────────────────────────────────────────

  /// Called by ChatScreen when AI response arrives.
  Future<void> speakReply(String text) async {
    // Stop listening before TTS starts (prevents feedback loop)
    await _voiceService.stopListening();
    await _ttsService.speak(text);
  }

  /// Called when TTS finishes speaking.
  void _onTTSDone() {
    debugPrint('🔊 TTS done. Voice mode: $_isVoiceMode');
    if (_isVoiceMode) {
      // Short pause before re-listening for a natural feel
      _restartListenAfterDelay();
    }
  }

  void _restartListenAfterDelay({Duration delay = const Duration(milliseconds: 600)}) {
    Future.delayed(delay, () {
      if (!_isDisposed && _isVoiceMode && !_isSpeaking) {
        startListening();
      }
    });
  }

  // ─────────────────────────────────────────────
  // Error surface
  // ─────────────────────────────────────────────

  /// Returns and clears the latest error message (if any).
  String? consumeError() {
    final err = _voiceService.errorMessage.value;
    _voiceService.errorMessage.value = null;
    return err;
  }

  // ─────────────────────────────────────────────
  // Private listeners
  // ─────────────────────────────────────────────

  void _onListeningChanged() {
    _isListening = _voiceService.isListening.value;
    notifyListeners();
  }

  void _onSpeakingChanged() {
    _isSpeaking = _ttsService.isSpeaking.value;
    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // Dispose
  // ─────────────────────────────────────────────

  @override
  void dispose() {
    _isDisposed = true;
    _voiceService.isListening.removeListener(_onListeningChanged);
    _ttsService.isSpeaking.removeListener(_onSpeakingChanged);
    _ttsService.onSpeakingComplete = null;
    super.dispose();
    debugPrint('🤖 VoiceModeController: Disposed.');
  }
}
