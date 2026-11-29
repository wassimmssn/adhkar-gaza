import 'package:flutter/foundation.dart';
import 'audio_bridge_stub.dart' if (dart.library.js_interop) 'audio_bridge_web.dart';

class AudioService extends ChangeNotifier {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal() {
    if (kIsWeb) warmUpSpeechVoices();
  }

  bool _isPlaying = false;
  String? _currentlyPlayingId;

  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingId => _currentlyPlayingId;

  bool isCurrentPlaying(String id) => _isPlaying && _currentlyPlayingId == id;

  /// Stops any currently playing audio or speech.
  void stop() {
    try {
      if (kIsWeb) stopAllAudioImpl();
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }
    _isPlaying = false;
    _currentlyPlayingId = null;
    notifyListeners();
  }

  /// Plays authentic recitation audio or falls back to Web Speech Synthesis.
  Future<void> playDhikr({
    required String id,
    required String arabicText,
    String? audioUrl,
  }) async {
    if (isCurrentPlaying(id)) {
      stop();
      return;
    }
    stop();
    _isPlaying = true;
    _currentlyPlayingId = id;
    notifyListeners();

    if (!kIsWeb) {
      _clearPlayingState(id);
      return;
    }

    if (audioUrl != null && audioUrl.isNotEmpty) {
      try {
        playAudioUrlImpl(
          audioUrl: audioUrl,
          onEnded: () => _clearPlayingState(id),
          onError: () => _playSpeechSynthesis(id, arabicText),
        );
        return;
      } catch (e) {
        debugPrint('Audio playback error: $e');
      }
    }
    _playSpeechSynthesis(id, arabicText);
  }

  void _clearPlayingState(String id) {
    if (_currentlyPlayingId != id) return;
    _isPlaying = false;
    _currentlyPlayingId = null;
    notifyListeners();
  }

  String _sanitizeForSpeech(String arabicText) {
    return arabicText
        .replaceAll(RegExp(r'[﴿﴾\(\)\[\]«»\{\}—•]'), ' ')
        .replaceAll('ﷺ', 'صلى الله عليه وسلم')
        .replaceAll('ٱ', 'ا')
        .replaceAll(RegExp(r'[ۖ-ۭ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void _playSpeechSynthesis(String id, String arabicText) {
    try {
      speakArabicTextImpl(
        cleanText: _sanitizeForSpeech(arabicText),
        onEnded: () => _clearPlayingState(id),
        onError: () => _clearPlayingState(id),
      );
    } catch (e) {
      debugPrint('Speech synthesis error: $e');
      _clearPlayingState(id);
    }
  }
}
