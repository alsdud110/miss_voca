import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../theme/tokens.dart';

// D21: 플랫폼 TTS를 그때그때 부른다. 음성 파일은 번들하지 않는다.
FlutterTts? _tts;

Future<void> speak(String text) async {
  try {
    final tts = _tts ??= FlutterTts();
    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.45);
    // 무음 스위치가 켜져 있어도 버튼을 누르면 들리게 한다.
    await tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
      IosTextToSpeechAudioCategoryOptions.duckOthers,
    ]);
    await tts.stop();
    await tts.speak(text);
  } catch (e) {
    debugPrint('tts failed: $e');
  }
}

/// 영어 단어·문장 옆의 발음 듣기 버튼.
class SpeakButton extends StatelessWidget {
  const SpeakButton(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: '발음 듣기',
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 44, minHeight: 32),
    icon: const Icon(Icons.volume_up_outlined, size: 20, color: Palette.faded),
    onPressed: () => speak(text),
  );
}
