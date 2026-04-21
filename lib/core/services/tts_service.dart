import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Encapsulates all Text-To-Speech logic for Mitra AI.
/// Strips markdown before speaking and exposes a speaking state notifier.
class TTSService {
  final FlutterTts _tts = FlutterTts();

  /// Notifier for active speaking state — observe this in UI.
  final ValueNotifier<bool> isSpeaking = ValueNotifier(false);

  /// Called when TTS finishes speaking (use for auto-listen loop).
  VoidCallback? onSpeakingComplete;

  // ─────────────────────────────────────────────
  // Init
  // ─────────────────────────────────────────────

  /// Must be called once before use.
  Future<void> init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.52); // Natural, slightly slower than default
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    // iOS: allow TTS to play over other audio
    await _tts.setSharedInstance(true);

    _tts.setStartHandler(() {
      isSpeaking.value = true;
      debugPrint('🔊 TTS: Started speaking.');
    });

    _tts.setCompletionHandler(() {
      isSpeaking.value = false;
      debugPrint('🔊 TTS: Finished speaking.');
      onSpeakingComplete?.call();
    });

    _tts.setErrorHandler((msg) {
      isSpeaking.value = false;
      debugPrint('🔊 TTS Error: $msg');
    });

    _tts.setCancelHandler(() {
      isSpeaking.value = false;
      debugPrint('🔊 TTS: Cancelled.');
    });

    debugPrint('🔊 TTSService: Initialized.');
  }

  // ─────────────────────────────────────────────
  // Speak
  // ─────────────────────────────────────────────

  /// Speaks the given [text].
  /// Automatically strips markdown symbols for a clean spoken output.
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    // Stop any ongoing speech before starting new
    await stop();

    final cleanText = _stripMarkdown(text);
    debugPrint('🔊 TTS speaking: "${cleanText.substring(0, cleanText.length.clamp(0, 80))}…"');
    await _tts.speak(cleanText);
  }

  // ─────────────────────────────────────────────
  // Stop
  // ─────────────────────────────────────────────

  /// Immediately stop speaking.
  Future<void> stop() async {
    if (isSpeaking.value) {
      await _tts.stop();
      isSpeaking.value = false;
    }
  }

  // ─────────────────────────────────────────────
  // Configuration
  // ─────────────────────────────────────────────

  Future<void> setRate(double rate) => _tts.setSpeechRate(rate);
  Future<void> setPitch(double pitch) => _tts.setPitch(pitch);
  Future<void> setLanguage(String lang) => _tts.setLanguage(lang);

  // ─────────────────────────────────────────────
  // Markdown Stripper
  // ─────────────────────────────────────────────

  /// Strips common markdown so TTS doesn't read "asterisk asterisk bold".
  String _stripMarkdown(String text) {
    return text
        // Remove code blocks
        .replaceAll(RegExp(r'```[\s\S]*?```'), 'code block')
        // Remove inline code
        .replaceAll(RegExp(r'`[^`]*`'), '')
        // Remove bold/italic markers
        .replaceAll(RegExp(r'\*{1,3}(.*?)\*{1,3}'), r'$1')
        .replaceAll(RegExp(r'_{1,3}(.*?)_{1,3}'), r'$1')
        // Remove headings (#, ##, ###)
        .replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '')
        // Remove blockquotes
        .replaceAll(RegExp(r'^>\s+', multiLine: true), '')
        // Remove bullet points
        .replaceAll(RegExp(r'^[\*\-\+]\s+', multiLine: true), '')
        // Remove numbered lists (1. text)
        .replaceAll(RegExp(r'^\d+\.\s+', multiLine: true), '')
        // Remove links [text](url) → text
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^\)]+\)'), r'$1')
        // Remove HTML tags
        .replaceAll(RegExp(r'<[^>]+>'), '')
        // Replace multiple newlines with a pause-friendly single newline
        .replaceAll(RegExp(r'\n{2,}'), '. ')
        .replaceAll('\n', '. ')
        // Trim extra whitespace
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  // ─────────────────────────────────────────────
  // Dispose
  // ─────────────────────────────────────────────

  Future<void> dispose() async {
    await _tts.stop();
    isSpeaking.dispose();
    debugPrint('🔊 TTSService: Disposed.');
  }
}
