import 'package:flutter/material.dart';

import '../ads/ads.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../theme/tokens.dart';
import 'fit_text.dart';
import 'paper.dart';
import 'nav.dart';
import 'quiz_screen.dart';
import 'share_screen.dart';
import 'text_anim.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.content,
    required this.title,
    required this.answers,
  });
  final Content content;
  final String title;
  final List<Answered> answers;

  String _comment(int wrong) => switch (wrong) {
    0 => '헷갈리는 단어를 모두 가려냈어요',
    1 => '알고 있는 줄 알았던 단어를 하나 찾았어요',
    _ => '알고 있는 줄 알았던 단어를 $wrong개 찾았어요',
  };

  /// 틀린 단어의 한국어 뜻. 빈칸형은 정답이 영단어라 정답 대신 목표 뜻을 쓴다.
  String _meaning(Question q) {
    final [wordId, senseId] = q.target.split('#');
    final senses = content.words[wordId]?.senses ?? const [];
    return senses.where((s) => s.id == senseId).firstOrNull?.ko ??
        q.answer.text;
  }

  @override
  Widget build(BuildContext context) {
    final right = answers.where((a) => a.correct).length;
    final wrong = answers.where((a) => !a.correct).toList();
    final score = answers.isEmpty ? 0 : (right * 100 / answers.length).round();
    return Scaffold(
      appBar: AppBar(title: Text(title), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.xl),
        children: [
          const DoubleRule(),
          const SizedBox(height: Gap.l),
          // 채점자가 쓴 점수: 손글씨 숫자가 0부터 올라간다.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              CountUpText(
                key: const Key('score'),
                value: score,
                style: AppText.penMark.copyWith(fontSize: 96),
              ),
              Text('점', style: AppText.penMark.copyWith(fontSize: 48)),
            ],
          ),
          Text(
            '${answers.length}문제 중 $right문제',
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
          const SizedBox(height: Gap.m),
          WordRise(_comment(wrong.length), style: AppText.title),
          const SizedBox(height: Gap.l),
          const DoubleRule(),
          if (wrong.isNotEmpty) ...[
            const SizedBox(height: Gap.l),
            Text('틀린 문제', style: AppText.label.copyWith(color: Palette.redPen)),
            for (final a in wrong)
              Container(
                padding: const EdgeInsets.symmetric(vertical: Gap.m - Gap.xs),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Palette.rule)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FitWordsText(
                        content.words[a.dealt.question.targetWordId]?.lemma ??
                            a.dealt.question.id,
                        style: AppText.label.copyWith(fontSize: 17),
                      ),
                    ),
                    const SizedBox(width: Gap.s),
                    Expanded(
                      child: FitWordsText(
                        _meaning(a.dealt.question),
                        textAlign: TextAlign.right,
                        style: AppText.body,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 오답노트·공유는 스크롤 없이 보이도록 홈으로 위에 고정한다.
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, 0),
              child: Row(
                children: [
                  if (wrong.isNotEmpty) ...[
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('to-notes'),
                        onPressed: () {
                          homeTab.value = 1; // 오답노트 탭
                          Navigator.of(context).popUntil((r) => r.isFirst);
                        },
                        child: const Text('오답노트'),
                      ),
                    ),
                    const SizedBox(width: Gap.s),
                  ],
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('share-result'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ShareImageScreen(
                            title: '점수 공유',
                            fileName: 'missvoca_score_$score.png',
                            text:
                                '미스보카 영어 영역 $score점! 헷갈리는 영단어, 너는 몇 점? 같이 풀어 보자\n$installLink',
                            card: ResultShareCard(
                              title: title,
                              score: score,
                              right: right,
                              total: answers.length,
                              comment: _comment(wrong.length),
                              date: DateTime.now(),
                            ),
                          ),
                        ),
                      ),
                      child: const Text('점수 공유'),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Gap.m),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('홈으로'),
                ),
              ),
            ),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}
