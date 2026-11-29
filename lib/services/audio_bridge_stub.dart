/// Stub audio player for non-web / Dart VM test environments.
void warmUpSpeechVoices() {}

void stopAllAudioImpl() {}

void playAudioUrlImpl({
  required String audioUrl,
  required void Function() onEnded,
  required void Function() onError,
}) {
  onError();
}

void speakArabicTextImpl({
  required String cleanText,
  required void Function() onEnded,
  required void Function() onError,
}) {
  onEnded();
}
