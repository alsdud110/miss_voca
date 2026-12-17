import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/tokens.dart';

/// 단어 중간에서 줄을 바꾸지 않는 글.
/// 한국어는 띄어쓰기에서만 줄을 바꾸고([keepWords]), 가장 긴 단어 하나가
/// 칸보다 넓으면(큰 글자 설정 + 긴 영단어) 그 단어가 들어갈 만큼만 글자를 줄인다.
class FitWordsText extends StatelessWidget {
  const FitWordsText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.minScale = 0.6,
  });
  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  /// 이보다 작게는 줄이지 않는다(그때는 Flutter가 단어를 자른다).
  final double minScale;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      var s = style;
      if (box.maxWidth.isFinite) {
        final scale = wordFitScale(
          text,
          DefaultTextStyle.of(context).style.merge(style),
          MediaQuery.textScalerOf(context),
          box.maxWidth,
        );
        if (scale < 1) {
          s = style.copyWith(
            fontSize:
                (style.fontSize ??
                    DefaultTextStyle.of(context).style.fontSize!) *
                math.max(minScale, scale),
          );
        }
      }
      return Text(keepWords(text), style: s, textAlign: textAlign);
    },
  );
}

/// 가장 긴 단어가 [maxWidth]에 들어가려면 글자를 몇 배로 줄여야 하는지(1이면 그대로).
double wordFitScale(
  String text,
  TextStyle style,
  TextScaler scaler,
  double maxWidth,
) {
  var widest = 0.0;
  for (final w in text.split(RegExp(r'[\s/]+'))) {
    if (w.isEmpty) continue;
    final p = TextPainter(
      text: TextSpan(text: w, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    widest = math.max(widest, p.width);
    p.dispose();
  }
  // 반올림 오차로 마지막 글자가 넘어가지 않게 조금 여유를 둔다.
  return widest <= maxWidth ? 1 : maxWidth / widest * 0.98;
}

/// "이름 ········ 값" 한 줄. 둘이 한 줄에 들어가지 않으면
/// 이름 아래 줄에 값을 오른쪽 정렬로 내린다(이름·값 모두 단어 중간에서 끊지 않는다).
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
  });
  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final base = DefaultTextStyle.of(context).style;
      double width(String s, TextStyle st) {
        final p = TextPainter(
          text: TextSpan(text: s, style: base.merge(st)),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final w = p.width;
        p.dispose();
        return w;
      }

      final fits =
          width(label, labelStyle) + Gap.s + width(value, valueStyle) <=
          box.maxWidth;
      if (fits) {
        return Row(
          children: [
            Expanded(child: Text(label, style: labelStyle)),
            const SizedBox(width: Gap.s),
            Text(value, style: valueStyle),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FitWordsText(label, style: labelStyle),
          FitWordsText(value, style: valueStyle, textAlign: TextAlign.right),
        ],
      );
    },
  );
}
