import 'package:flutter/material.dart';

import '../data/content.dart';
import '../data/models.dart';
import '../data/stats.dart';
import '../data/wrong_notes.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'motion.dart';
import 'fit_text.dart';
import 'pen.dart';
import 'quiz_screen.dart';

/// 오답노트 탭: 틀린 문제를 그룹별로 묶어 많이 틀린 순으로 보여 준다(문서 02 3.5절).
class WrongNotesScreen extends StatelessWidget {
  const WrongNotesScreen({
    super.key,
    required this.content,
    required this.notes,
    this.stats,
  });
  final Content content;
  final WrongNotes notes;
  final Stats? stats;

  /// 같은 문제를 연속 2번 맞히면 완료 후보.
  static const _candidateStreak = 2;

  void _open(BuildContext context, Group g, List<Question> qs) =>
      showAppSheet<void>(
        context,
        (sheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, Gap.s),
                children: [
                  FitWordsText(g.title, style: AppText.headline),
                  const SizedBox(height: Gap.s),
                  Text(g.confusionReason, style: AppText.body),
                  const SizedBox(height: Gap.m),
                  const Divider(),
                  ComparisonRows(content: content, group: g),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.m),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('note-done'),
                      onPressed: () {
                        notes.markDone(qs.map((q) => q.id));
                        Navigator.of(sheet).pop();
                        showAppSnack(context, '${g.title} 학습 완료');
                      },
                      child: const Text('학습 완료'),
                    ),
                  ),
                  const SizedBox(width: Gap.s),
                  Expanded(
                    child: FilledButton(
                      key: const Key('note-retry'),
                      onPressed: () {
                        Navigator.of(sheet).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(
                              content: content,
                              title: '다시 풀기',
                              deck: [for (final q in qs) Deck.deal(q)],
                              notes: notes,
                              stats: stats,
                            ),
                          ),
                        );
                      },
                      child: const Text('다시 풀기'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: notes,
    builder: (context, _) {
      final byGroup = <String, List<Question>>{};
      for (final q in content.questions) {
        final e = notes.entries[q.id];
        if (e != null && !e.done) {
          byGroup.putIfAbsent(q.groupId, () => []).add(q);
        }
      }
      if (byGroup.isEmpty) {
        return const EmptyState(
          title: '오답노트가 비어 있어요',
          note: '틀린 문제가 생기면\n헷갈린 단어끼리 묶어서 모아 둘게요.',
        );
      }
      int wrongs(String gid) =>
          byGroup[gid]!.fold(0, (n, q) => n + notes.entries[q.id]!.wrong);
      final ids = byGroup.keys.toList()
        ..sort((a, b) => wrongs(b).compareTo(wrongs(a)));
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, Gap.xxl),
          children: [
            Text('오답노트', style: AppText.title),
            const SizedBox(height: Gap.s),
            for (final gid in ids)
              _NoteRow(
                title: content.groups[gid]!.title,
                wrong: wrongs(gid),
                candidate: byGroup[gid]!.every(
                  (q) => notes.entries[q.id]!.streak >= _candidateStreak,
                ),
                onTap: () =>
                    _open(context, content.groups[gid]!, byGroup[gid]!),
              ),
          ],
        ),
      );
    },
  );
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({
    required this.title,
    required this.wrong,
    required this.candidate,
    required this.onTap,
  });
  final String title;
  final int wrong;
  final bool candidate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Palette.rule)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              keepWords(title),
              style: AppText.body.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (candidate)
            Padding(
              padding: const EdgeInsets.only(right: Gap.s),
              child: Text(
                '완료 후보',
                style: AppText.penNote.copyWith(fontSize: 18),
              ),
            ),
          Text('$wrong번 틀림', style: AppText.caption),
        ],
      ),
    ),
  );
}
