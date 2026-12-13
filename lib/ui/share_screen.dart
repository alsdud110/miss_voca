import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../data/content.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'motion.dart';
import 'paper.dart';
import 'quiz_screen.dart';

/// 문제 공유 이미지(문서 02 3.7절): 문제와 선택지 4개, 앱 이름. 정답·해설은 넣지 않는다.
class ShareQuestionScreen extends StatefulWidget {
  const ShareQuestionScreen({
    super.key,
    required this.content,
    required this.dealt,
  });
  final Content content;
  final Dealt dealt;

  @override
  State<ShareQuestionScreen> createState() => _ShareQuestionScreenState();
}

class _ShareQuestionScreenState extends State<ShareQuestionScreen> {
  static const _width = 360.0; // 논리 크기. 3배로 저장해 1080px 폭이 된다.
  final _card = GlobalKey();
  final _button = GlobalKey();
  bool _square = false;
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final box = _button.currentContext?.findRenderObject() as RenderBox?;
      final name = 'missvoca_${widget.dealt.question.id}.png';
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              png!.buffer.asUint8List(),
              mimeType: 'image/png',
              name: name,
            ),
          ],
          fileNameOverrides: [name],
          // iPad는 공유 시트를 띄울 위치가 필요하다.
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (e) {
      debugPrint('share failed: $e');
      if (mounted) showAppSnack(context, '공유하지 못했어요. 다시 시도해 주세요');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('문제 공유')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('스토리 9:16')),
                ButtonSegment(value: true, label: Text('정사각형 1:1')),
              ],
              selected: {_square},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _square = s.first),
            ),
            const SizedBox(height: Gap.m),
            Expanded(
              child: FittedBox(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Palette.ink.withValues(alpha: 0.2),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: RepaintBoundary(
                    key: _card,
                    child: SizedBox(
                      width: _width,
                      height: _square ? _width : _width * 16 / 9,
                      child: _ShareCard(
                        content: widget.content,
                        dealt: widget.dealt,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Gap.m),
            FilledButton(
              key: _button,
              onPressed: _busy ? null : _share,
              child: const Text('이미지로 공유하기'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.content, required this.dealt});
  final Content content;
  final Dealt dealt;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Palette.paper,
    child: Padding(
      padding: const EdgeInsets.all(Gap.l),
      // 문장이 긴 빈칸형도 정사각형 안에 들어가도록 넘치면 통째로 줄인다.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360 - Gap.l * 2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ExamHeader(title: '헷갈리는 영단어', left: '영어 영역'),
              const SizedBox(height: Gap.m),
              Text(instructionOf(dealt.question), style: AppText.body),
              const SizedBox(height: Gap.s),
              PromptBox(content: content, question: dealt.question),
              const SizedBox(height: Gap.m),
              for (final (k, o) in dealt.options.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                  child: Text(
                    '${circled(k)}  ${o.text}',
                    style: AppText.option,
                  ),
                ),
              const SizedBox(height: Gap.m),
              Text(
                '정답은? · 미스보카',
                textAlign: TextAlign.right,
                style: AppText.penNote.copyWith(fontSize: 26),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
