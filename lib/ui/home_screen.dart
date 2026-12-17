import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/content.dart';
import '../data/models.dart';
import '../data/stats.dart';
import '../data/wrong_notes.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'motion.dart';
import 'paper.dart';
import 'pen.dart';
import 'quiz_screen.dart';
import 'text_anim.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.content,
    this.today,
    this.notes,
    this.stats,
  });
  final Content content;
  final WrongNotes? notes;
  final Stats? stats;

  /// 테스트에서 날짜를 고정할 때 쓴다.
  final DateTime Function()? today;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 오늘의 5문제를 끝까지 푼 날(기기 현지 날짜). 하루 한 번만 풀 수 있다.
  // TODO(PART 4): 풀이 기록을 SQLite로 옮기면 거기서 읽는다.
  static const _doneKey = 'dailyDoneOn';
  String? _doneOn;

  Content get content => widget.content;

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() => _doneOn = p.getString(_doneKey));
      }
    });
  }

  Future<void> _markDone(DateTime day) async {
    setState(() => _doneOn = _day(day));
    await (await SharedPreferences.getInstance()).setString(
      _doneKey,
      _day(day),
    );
  }

  void _start(
    BuildContext context,
    String title,
    List<Dealt> deck, {
    VoidCallback? onFinished,
  }) {
    if (deck.isEmpty) {
      showAppSnack(context, '아직 이 조건의 문제가 없어요');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          content: content,
          title: title,
          deck: deck,
          onFinished: onFinished,
          notes: widget.notes,
          stats: widget.stats,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final qs = content.questions;
    if (qs.isEmpty) {
      return const EmptyState(
        title: '아직 문제가 없어요',
        note: '문제 데이터가 들어오면 여기서 바로 풀 수 있어요.',
      );
    }
    final now = (widget.today ?? DateTime.now)();
    final doneToday = _doneOn == _day(now);
    int countFor(Cause c) =>
        qs.where((q) => content.groupOf(q).primaryCause == c).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, Gap.xxl),
        children: [
          // 시험지 머리말이 한 줄씩 인쇄되듯 나온다.
          LineStagger(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('영어 영역', style: AppText.title),
              const SizedBox(height: Gap.s),
              ExamHeader(
                title: '헷갈리는 영단어',
                left: '${now.month}월 ${now.day}일',
                right: '5문항',
              ),
              Padding(
                padding: const EdgeInsets.only(top: Gap.s),
                child: Text(
                  content.manifest.sample
                      ? '개발용 예시 데이터 · 검수 전 문제'
                      : '출제·채점: 미스보카',
                  textAlign: TextAlign.right,
                  style: AppText.caption.copyWith(
                    color: content.manifest.sample
                        ? Palette.redPen
                        : Palette.faded,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          _TodayBlock(
            done: doneToday,
            onStart: () => _start(
              context,
              '오늘의 5문제',
              Deck.daily(qs, now, content.manifest.dataVersion),
              onFinished: () => _markDone(now),
            ),
          ),
          const SizedBox(height: Gap.m),
          OutlinedButton(
            key: const Key('free-quiz'),
            onPressed: () => _start(context, '자유 퀴즈', Deck.random(qs)),
            child: const Text('자유 퀴즈 10문제'),
          ),
          const SizedBox(height: Gap.xxl),
          const _SectionTitle('난이도별'),
          Row(
            children: [
              for (final d in Difficulty.values) ...[
                if (d != Difficulty.values.first) const SizedBox(width: Gap.s),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                    onPressed: () => _start(
                      context,
                      d.label,
                      Deck.random(qs, where: (q) => q.difficulty == d),
                    ),
                    child: Text(d.label),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: Gap.xxl),
          const _SectionTitle('헷갈리는 이유별'),
          for (final (i, c) in Cause.values.indexed)
            _CauseRow(
              number: i + 1,
              label: c.label,
              count: countFor(c),
              onTap: () => _start(
                context,
                c.label,
                Deck.random(
                  qs,
                  where: (q) => content.groupOf(q).primaryCause == c,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TodayBlock extends StatelessWidget {
  const _TodayBlock({required this.done, required this.onStart});
  final bool done;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Gap.m),
    decoration: BoxDecoration(
      color: Palette.sheet,
      border: Border.all(color: Palette.ink, width: 1.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('오늘의 5문제', style: AppText.headline),
        const SizedBox(height: Gap.xs),
        // 브랜드 문구는 처음 한 번만 물결친다.
        WaveText(
          '알고 있는 줄 알았던 영단어',
          style: AppText.body.copyWith(color: Palette.faded),
        ),
        const SizedBox(height: Gap.m),
        FilledButton(
          key: const Key('today-start'),
          style: FilledButton.styleFrom(backgroundColor: Palette.redPen),
          onPressed: done ? null : onStart,
          child: Text(done ? '오늘 시험 완료' : '시험 시작'),
        ),
      ],
    ),
  );
}

/// "3. 소리가 닮은 단어 ··········· 2문제"
class _CauseRow extends StatelessWidget {
  const _CauseRow({
    required this.number,
    required this.label,
    required this.count,
    required this.onTap,
  });
  final int number;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = count == 0;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Palette.rule)),
        ),
        // 이름은 제 폭만 쓰고, 점선이 남은 칸을 채워 문제 수를 오른쪽 끝에 붙인다.
        // 이름이 길면(큰 글자) 번호·문제 수·최소 점선 자리를 뺀 폭에서 띄어쓰기 단위로 줄을 바꾼다.
        child: LayoutBuilder(
          builder: (context, box) {
            final countText = '$count문제';
            final countPainter = TextPainter(
              text: TextSpan(text: countText, style: AppText.caption),
              textDirection: TextDirection.ltr,
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 1,
            )..layout();
            final countWidth = countPainter.width;
            countPainter.dispose();
            const numberWidth = Gap.xl;
            const minDots = Gap.l + Gap.s * 2; // 점선 최소 길이 + 양옆 여백
            return Row(
              children: [
                SizedBox(
                  width: numberWidth,
                  child: Text(
                    '$number.',
                    style: AppText.label,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        (box.maxWidth - numberWidth - countWidth - minDots)
                            .clamp(0, box.maxWidth),
                  ),
                  child: Text(
                    keepWords(label),
                    style: AppText.body.copyWith(
                      color: muted ? Palette.faded : Palette.ink,
                    ),
                  ),
                ),
                const Expanded(child: _DotLeader()),
                Text(countText, style: AppText.caption),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DotLeader extends StatelessWidget {
  const _DotLeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.s),
    child: Text(
      '·' * 60,
      maxLines: 1,
      overflow: TextOverflow.clip,
      softWrap: false,
      style: AppText.caption.copyWith(color: Palette.rule, letterSpacing: 2),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.s),
    child: Text(text, style: AppText.title),
  );
}
