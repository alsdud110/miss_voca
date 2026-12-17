import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'motion.dart';

/// 시험지 머리말: 위아래 이중 괘선 사이에 [왼쪽 상자] 제목 [오른쪽 상자].
class ExamHeader extends StatelessWidget {
  const ExamHeader({super.key, required this.title, this.left, this.right});
  final String title;
  final String? left;
  final String? right;

  @override
  Widget build(BuildContext context) {
    Widget box(String s) => Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s, vertical: Gap.xs),
      decoration: BoxDecoration(
        border: Border.all(color: Palette.ink, width: 1.5),
      ),
      child: Text(s, style: AppText.label),
    );
    return Column(
      children: [
        const DoubleRule(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.m),
          child: Row(
            children: [
              if (left != null) box(left!),
              // 기기 글자 크기가 커도 제목은 한 줄로 두고, 넘치면 글자를 줄인다.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: AppText.headline,
                    ),
                  ),
                ),
              ),
              if (right != null) box(right!),
            ],
          ),
        ),
        const DoubleRule(),
      ],
    );
  }
}

class DoubleRule extends StatelessWidget {
  const DoubleRule({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(height: 3, color: Palette.ink),
      const SizedBox(height: 2),
      Container(height: 1, color: Palette.ink),
    ],
  );
}

/// ① ② ③ ④
String circled(int i) => String.fromCharCode(0x2460 + i);

/// OMR 답안 줄: "답안 1 ●②③④  2 ①②③④ …". 마킹한 칸은 먹으로 채우고 톡 튄다.
class AnswerStrip extends StatelessWidget {
  const AnswerStrip({
    super.key,
    required this.count,
    required this.marks,
    required this.current,
  });
  final int count;

  /// 문항별로 마킹한 화면 위치(0~3). 아직 안 푼 문항은 없다.
  final Map<int, int> marks;
  final int current;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border.symmetric(
        horizontal: BorderSide(color: Palette.redPen, width: 1),
      ),
    ),
    padding: const EdgeInsets.symmetric(vertical: Gap.s),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.m),
      child: Row(
        children: [
          Text('답안', style: AppText.label.copyWith(color: Palette.redPen)),
          for (var q = 0; q < count; q++) ...[
            const SizedBox(width: Gap.m),
            Text(
              '${q + 1}',
              style: AppText.label.copyWith(
                color: q == current ? Palette.ink : Palette.faded,
              ),
            ),
            const SizedBox(width: Gap.xs),
            for (var k = 0; k < 4; k++)
              Padding(
                padding: const EdgeInsets.only(right: 2),
                child: SpringPop(
                  active: marks[q] == k,
                  child: _Bubble(index: k, filled: marks[q] == k),
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.index, required this.filled});
  final int index;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 20,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: filled ? Palette.ink : null,
      border: Border.all(color: filled ? Palette.ink : Palette.faded, width: 1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: filled
        ? null
        : Text(
            '${index + 1}',
            style: AppText.caption.copyWith(fontSize: 9, height: 1),
          ),
  );
}
