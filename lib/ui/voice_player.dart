import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Browser voice narration adapter (with a clean boundary for future audio assets).
final class VoicePlayer {
  bool _enabled = false;

  bool get enabled => _enabled;

  bool get isSupported {
    try {
      final syn = web.window.speechSynthesis;
      return (syn as JSAny?) != null;
    } catch (_) {
      return false;
    }
  }

  bool toggle() {
    _enabled = !_enabled;
    if (!_enabled) cancel();
    return _enabled;
  }

  void cancel() {
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {}
  }

  void speak(String text, String speaker) {
    if (!_enabled || text.trim().isEmpty) return;
    try {
      final syn = web.window.speechSynthesis;
      syn.cancel();
      final utterance = web.SpeechSynthesisUtterance(text)
        ..lang = 'en-GB'
        ..rate = 0.95
        ..pitch = switch (speaker) {
          'eve' => 1.15,
          'rosa' => 0.95,
          'idris' => 0.6,
          _ => 1.0,
        };
      final voices = syn.getVoices().toDart.where((v) => v.lang.startsWith('en')).toList();
      if (voices.isNotEmpty) {
        final index = switch (speaker) {
          'eve' => 0,
          'rosa' => 1,
          'idris' => 2,
          _ => 0,
        };
        utterance.voice = voices[index % voices.length];
      }
      syn.speak(utterance);
    } catch (_) {}
  }
}
