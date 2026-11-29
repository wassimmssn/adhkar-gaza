import 'dart:js_interop';
import 'package:web/web.dart' as web;

web.HTMLAudioElement? _activeAudio;

const _preferredVoices = [
  'natural',
  'neural',
  'online',
  'google',
  'shakir',
  'hamed',
  'fatima',
  'salma',
];

void warmUpSpeechVoices() {
  try {
    web.window.speechSynthesis.getVoices();
  } catch (_) {}
}

void stopAllAudioImpl() {
  web.window.speechSynthesis.cancel();
  if (_activeAudio == null) return;
  _activeAudio!.pause();
  _activeAudio!.currentTime = 0;
  _activeAudio = null;
}

void playAudioUrlImpl({
  required String audioUrl,
  required void Function() onEnded,
  required void Function() onError,
}) {
  final audio = web.HTMLAudioElement()..src = audioUrl;
  _activeAudio = audio;
  audio.onended = ((web.Event _) {
    _activeAudio = null;
    onEnded();
  }).toJS;
  audio.onerror = ((web.Event _) => onError()).toJS;
  audio.play();
}

web.SpeechSynthesisVoice? _pickArabicVoice(web.SpeechSynthesis synth) {
  final voices = synth.getVoices();
  web.SpeechSynthesisVoice? fallback;
  for (var i = 0; i < voices.length; i++) {
    final v = voices[i];
    if (!v.lang.toLowerCase().startsWith('ar')) continue;
    fallback ??= v;
    final name = v.name.toLowerCase();
    if (_preferredVoices.any(name.contains)) return v;
  }
  return fallback;
}

void speakArabicTextImpl({
  required String cleanText,
  required void Function() onEnded,
  required void Function() onError,
}) {
  final synth = web.window.speechSynthesis;
  synth.cancel();
  final utterance = web.SpeechSynthesisUtterance(cleanText);
  try {
    final voice = _pickArabicVoice(synth);
    utterance.voice = voice;
    utterance.lang = voice?.lang ?? 'ar-SA';
  } catch (_) {
    utterance.lang = 'ar-SA';
  }
  utterance.rate = 0.95;
  utterance.pitch = 1.0;
  utterance.onend = ((web.SpeechSynthesisEvent _) => onEnded()).toJS;
  utterance.onerror = ((web.SpeechSynthesisErrorEvent _) => onError()).toJS;
  synth.speak(utterance);
}
