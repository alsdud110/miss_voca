import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/stats.dart';
import '../theme/tokens.dart';
import 'fit_text.dart';
import 'paper.dart';
import 'pen.dart';

/// 성적표 탭(문서 02 3.6절).
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.stats, this.today});
  final Stats stats;

  /// 테스트에서 날짜를 고정할 때 쓴다.
  final DateTime Function()? today;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: stats,
    builder: (context, _) {
      final all = stats.overall;
      if (all.total == 0) {
        return const EmptyState(
          title: '아직 성적이 없어요',
          note: '문제를 풀면 정답률과\n연속 학습일을 보여 드릴게요.',
        );
      }
      final worst = stats.mostConfused;
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, Gap.xxl),
          children: [
            Text('성적표', style: AppText.title),
            const SizedBox(height: Gap.s),
            const DoubleRule(),
            const SizedBox(height: Gap.m),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${all.percent}',
                  key: const Key('overall'),
                  style: AppText.penMark.copyWith(fontSize: 80),
                ),
                Text('%', style: AppText.penMark.copyWith(fontSize: 40)),
              ],
            ),
            Text('전체 정답률', textAlign: TextAlign.center, style: AppText.caption),
            const SizedBox(height: Gap.m),
            _Line('푼 문제', '${all.total}문제'),
            _Line('연속 학습일', '${stats.streak((today ?? DateTime.now)())}일'),
            if (worst != null)
              _Line(
                '가장 많이 헷갈린 유형',
                '${worst.label} (${stats.byCause[worst]!.wrong}번 틀림)',
              ),
            const SizedBox(height: Gap.xl),
            Text('헷갈리는 이유별', style: AppText.title),
            for (final c in Cause.values)
              _Line(c.label, _rate(stats.byCause[c]!)),
            const SizedBox(height: Gap.xl),
            Text('난이도별', style: AppText.title),
            for (final d in Difficulty.values)
              _Line(d.label, _rate(stats.byDifficulty[d]!)),
          ],
        ),
      );
    },
  );

  static String _rate(Tally t) =>
      t.total == 0 ? '-' : '${t.percent}% (${t.correct}/${t.total})';
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 44),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Palette.rule)),
    ),
    padding: const EdgeInsets.symmetric(vertical: Gap.xs),
    alignment: Alignment.centerLeft,
    child: LabelValueRow(
      label: label,
      value: value,
      labelStyle: AppText.body,
      valueStyle: AppText.label,
    ),
  );
}
