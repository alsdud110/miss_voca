import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../data/content.dart';
import '../data/models.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'motion.dart';
import 'paper.dart';
import 'quiz_screen.dart';

/// 받는 사람 기기(iOS/Android)에 맞는 스토어로 보내는 설치 링크(docs/get/, GitHub Pages).
const installLink = 'https://alsdud110.github.io/miss_voca/get/';

/// 문제 공유 이미지(문서 02 3.7절): 문제와 선택지 4개, 앱 이름. 정답·해설은 넣지 않는다.
class ShareQuestionScreen extends StatelessWidget {
  const ShareQuestionScreen({
    super.key,
    required this.content,
    required this.dealt,
  });
  final Content content;
  final Dealt dealt;

  @override
  Widget build(BuildContext context) => ShareImageScreen(
    title: '문제 공유',
    fileName: 'missvoca_${dealt.question.id}.png',
    text: '이 영단어 문제, 맞힐 수 있어? 미스보카에서 풀어 봐\n$installLink',
    card: _ShareCard(content: content, dealt: dealt),
  );
}

/// 카드 하나를 9:16·1:1로 미리 보여 주고 PNG(1080px 폭)로 OS 공유 시트에 넘긴다.
class ShareImageScreen extends StatefulWidget {
  const ShareImageScreen({
    super.key,
    required this.title,
    required this.fileName,
    required this.card,
    required this.text,
  });
  final String title;
  final String fileName;
  final Widget card;

  /// 이미지와 함께 보내는 글. 설치 링크를 넣어 받은 사람도 풀어 보게 한다.
  final String text;

  @override
  State<ShareImageScreen> createState() => _ShareImageScreenState();
}

class _ShareImageScreenState extends State<ShareImageScreen> {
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
      final name = widget.fileName;
      await SharePlus.instance.share(
        ShareParams(
          text: widget.text,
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
    appBar: AppBar(title: Text(widget.title)),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Gap.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 붙은 토글 대신 떨어진 버튼 두 개. 고른 쪽은 채운 버튼으로 보인다.
            Row(
              children: [
                for (final (square, label) in const [
                  (false, '스토리 9:16'),
                  (true, '정사각형 1:1'),
                ]) ...[
                  if (square) const SizedBox(width: Gap.s),
                  Expanded(
                    child: _square == square
                        ? FilledButton(onPressed: () {}, child: Text(label))
                        : OutlinedButton(
                            onPressed: () => setState(() => _square = square),
                            child: Text(label),
                          ),
                  ),
                ],
              ],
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
                      child: widget.card,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Gap.m),
            FilledButton(
              key: _button,
              onPressed: _busy ? null : _share,
              child: const Text('공유하기'),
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
              Text(
                keepWords(instructionOf(dealt.question)),
                style: AppText.body,
              ),
              const SizedBox(height: Gap.s),
              PromptBox(content: content, question: dealt.question),
              const SizedBox(height: Gap.m),
              for (final (k, o) in dealt.options.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                  child: Text(
                    keepWords('${circled(k)}  ${o.text}'),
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

/// 결과 공유 이미지(문서 02 3.7절): 점수, 날짜, 앱 이름.
class ResultShareCard extends StatelessWidget {
  const ResultShareCard({
    super.key,
    required this.title,
    required this.score,
    required this.right,
    required this.total,
    required this.comment,
    required this.date,
  });
  final String title;
  final int score;
  final int right;
  final int total;
  final String comment;
  final DateTime date;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Palette.paper,
    child: Padding(
      padding: const EdgeInsets.all(Gap.l),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360 - Gap.l * 2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExamHeader(
                title: '헷갈리는 영단어',
                left: '${date.month}월 ${date.day}일',
              ),
              const SizedBox(height: Gap.s),
              Text(title, textAlign: TextAlign.center, style: AppText.label),
              const SizedBox(height: Gap.l),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('$score', style: AppText.penMark.copyWith(fontSize: 96)),
                  Text('점', style: AppText.penMark.copyWith(fontSize: 48)),
                ],
              ),
              Text(
                '$total문제 중 $right문제',
                textAlign: TextAlign.center,
                style: AppText.caption,
              ),
              const SizedBox(height: Gap.m),
              Text(
                keepWords(comment),
                textAlign: TextAlign.center,
                style: AppText.title,
              ),
              const SizedBox(height: Gap.l),
              const DoubleRule(),
              const SizedBox(height: Gap.m),
              Text(
                '나도 풀어 보기 · 미스보카',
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
