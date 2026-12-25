import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ads.dart';
import '../data/prefs.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../data/stats.dart';
import '../data/wrong_notes.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'error_report.dart';
import 'motion.dart';
import 'fit_text.dart';
import 'paper.dart';
import 'pen.dart';
import 'result_screen.dart';
import 'share_screen.dart';
import 'speech.dart';
import 'text_anim.dart';

/// 한 문제의 풀이 결과. 기록에는 화면 번호가 아니라 선택지 ID를 남긴다.
class Answered {
  const Answered(this.dealt, this.chosenId);
  final Dealt dealt;
  final String chosenId;
  bool get correct => dealt.question.answer.id == chosenId;
  int get chosenIndex => dealt.options.indexWhere((o) => o.id == chosenId);
}

String instructionOf(Question q) => q.type == QuestionType.meaningChoice
    ? '다음 단어의 뜻으로 가장 알맞은 것은?'
    : '빈칸에 들어갈 가장 알맞은 단어는?';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.content,
    required this.title,
    required this.deck,
    this.onFinished,
    this.notes,
    this.stats,
  });
  final Content content;
  final WrongNotes? notes;
  final Stats? stats;
  final String title;

  /// 마지막 문제까지 풀었을 때(결과 화면으로 가기 직전) 한 번 부른다.
  final VoidCallback? onFinished;
  final List<Dealt> deck;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _i = 0;
  final _answers = <Answered>[];

  Dealt get _cur => widget.deck[_i];
  Answered? get _graded => _answers.length > _i ? _answers[_i] : null;

  void _choose(Option o) {
    if (_graded != null) return;
    final a = Answered(_cur, o.id);
    setState(() => _answers.add(a));
    // 정답은 가볍게, 오답은 길게. heavyImpact는 Android에서 lightImpact보다 약해서(TICK) vibrate를 쓴다.
    if (hapticsOn.value) {
      a.correct ? HapticFeedback.lightImpact() : HapticFeedback.vibrate();
    }
    final q = _cur.question;
    widget.notes?.record(q.id, correct: a.correct);
    widget.stats?.record(
      widget.content.groupOf(q).primaryCause,
      q.difficulty,
      correct: a.correct,
    );
    // 해설은 자동으로 띄우지 않는다. 하단 바의 "해설 보기"로 연다.
  }

  Future<void> _openSheet() async {
    final next = await showAppSheet<bool>(
      context,
      (_) => _Explanation(content: widget.content, answered: _answers[_i]),
    );
    if (next == true && mounted) _next();
  }

  Future<void> _next() async {
    if (_i + 1 >= widget.deck.length) {
      widget.onFinished?.call();
      await Ads.onQuizFinished(); // 2번에 1번 결과 직전 전면 광고(D33·D37)
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(
            content: widget.content,
            title: widget.title,
            answers: _answers,
          ),
        ),
      );
      return;
    }
    setState(() => _i++);
  }

  Future<void> _confirmExit() async {
    final leave = await showAppPopup<bool>(
      context,
      (c) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.l, Gap.l, Gap.l, Gap.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('시험을 그만둘까요?', style: AppText.title),
            const SizedBox(height: Gap.s),
            Text('지금까지 푼 문제는 채점하지 않아요.', style: AppText.body),
            const SizedBox(height: Gap.l),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(c).pop(false),
                    child: const Text('계속 풀기'),
                  ),
                ),
                const SizedBox(width: Gap.s),
                Expanded(
                  child: FilledButton(
                    key: const Key('exit-confirm'),
                    onPressed: () => Navigator.of(c).pop(true),
                    child: const Text('그만두기'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final q = _cur.question;
    final graded = _graded;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: '그만두기',
            onPressed: _confirmExit,
          ),
          title: Text(widget.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: Gap.m),
              child: Center(
                child: RollText(
                  '${_i + 1} / ${widget.deck.length}',
                  style: AppText.label,
                ),
              ),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 배너는 선택지·하단 버튼과 먼 맨 위에 둔다(실수 클릭은 AdMob 정책 위반, D36).
            const Center(child: AdBanner()),
            AnswerStrip(
              count: widget.deck.length,
              current: _i,
              marks: {for (final (k, a) in _answers.indexed) k: a.chosenIndex},
            ),
            Expanded(
              // 위에서부터 쌓는다. 채점 뒤 하단 바가 생겨도 문제와 선택지가 움직이지 않는다.
              // 작은 화면에서는 스크롤된다.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Gap.m, Gap.l, Gap.m, Gap.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TypewriterText(
                      keepWords('${_i + 1}. ${instructionOf(q)}'),
                      key: ValueKey('prompt-${q.id}'),
                      style: AppText.body.copyWith(fontSize: 17),
                      perChar: const Duration(milliseconds: 28),
                    ),
                    const SizedBox(height: Gap.m),
                    PromptBox(
                      key: ValueKey('box-${q.id}'),
                      content: widget.content,
                      question: q,
                    ),
                    const SizedBox(height: Gap.xl),
                    for (var k = 0; k < _cur.options.length; k++)
                      _OptionRow(
                        key: Key('option-$k'),
                        index: k,
                        option: _cur.options[k],
                        chosenId: graded?.chosenId,
                        onTap: () => _choose(_cur.options[k]),
                      ),
                    const SizedBox(height: Gap.m),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: graded == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.m, 0, Gap.m, Gap.m),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('explain'),
                          onPressed: _openSheet,
                          child: const Text('해설 보기'),
                        ),
                      ),
                      const SizedBox(width: Gap.s),
                      Expanded(
                        child: FilledButton(
                          key: const Key('next-bar'),
                          onPressed: _next,
                          child: const Text('다음'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// 문제 상자: 뜻 고르기는 단어(+문맥), 빈칸형은 빈칸 문장. 퀴즈와 공유 이미지에서 쓴다.
class PromptBox extends StatelessWidget {
  const PromptBox({super.key, required this.content, required this.question});
  final Content content;
  final Question question;

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (question.type == QuestionType.meaningChoice) {
      final lemma =
          content.words[question.targetWordId]?.lemma ?? question.targetWordId;
      body = Column(
        children: [
          // 초점이 맞듯 또렷해진다.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: BlurInText(lemma, style: AppText.hero),
          ),
          if (question.context != null) ...[
            const SizedBox(height: Gap.s),
            Text(
              question.context!,
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
          ],
        ],
      );
    } else {
      body = Text(
        question.stem!.en.replaceAll('____', '_______'),
        textAlign: TextAlign.center,
        style: AppText.title.copyWith(fontWeight: FontWeight.w400, height: 1.6),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.xxl),
      decoration: BoxDecoration(
        color: Palette.sheet,
        border: Border.all(color: Palette.ink, width: 1.5),
      ),
      child: body,
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    super.key,
    required this.index,
    required this.option,
    required this.chosenId,
    required this.onTap,
  });
  final int index;
  final Option option;
  final String? chosenId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final graded = chosenId != null;
    final isAnswer = graded && option.isAnswer;
    final wrongPick = graded && option.id == chosenId && !option.isAnswer;
    final quiet = graded && !isAnswer && !wrongPick;

    Widget line = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          circled(index),
          style: AppText.option.copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(width: Gap.m),
        Flexible(child: FitWordsText(option.text, style: AppText.option)),
      ],
    );
    if (isAnswer) {
      line = PenMark(
        kind: PenKind.circle,
        delay: const Duration(milliseconds: 120),
        child: line,
      );
    }
    if (wrongPick) line = PenMark(kind: PenKind.strike, child: line);

    return InkWell(
      onTap: graded ? null : onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: quiet ? 0.4 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Gap.m - Gap.xs,
            horizontal: Gap.m, // 빨간 동그라미(내용보다 16px 넓다)가 화면 안에 남는 최소 여백
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 글자가 커서 "← 함정!"이 옆에 안 들어가면 다음 줄로 내린다
              // (같은 줄에 억지로 두면 선택지 단어가 좁아져 글자 단위로 끊긴다).
              Wrap(
                spacing: Gap.m,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  line,
                  if (wrongPick)
                    const PopText(
                      delay: Duration(milliseconds: 260),
                      child: Text('← 함정!', style: AppText.penNote),
                    ),
                ],
              ),
              // 왜 함정인지: 고른 선택지의 해설을 빨간펜으로 적는다.
              if (wrongPick) _TrapNote(option.rationale),
            ],
          ),
        ),
      ),
    );
  }
}

/// 빗금 아래 빨간펜 메모. 자리가 서서히 벌어진 뒤 글씨가 나타나
/// 아래 선택지가 한 번에 밀려 보이지 않게 한다.
class _TrapNote extends StatefulWidget {
  const _TrapNote(this.text);
  final String text;

  @override
  State<_TrapNote> createState() => _TrapNoteState();
}

class _TrapNoteState extends State<_TrapNote>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void initState() {
    super.initState();
    // 빗금(420ms)이 다 그어진 뒤 시작한다.
    Future<void>.delayed(const Duration(milliseconds: 420), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
    sizeFactor: CurvedAnimation(
      parent: _c,
      curve: const Interval(0, 0.6, curve: Curves.easeOutCubic),
    ),
    alignment: Alignment.topLeft,
    child: FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: const Interval(0.35, 1)),
      child: Padding(
        padding: const EdgeInsets.only(left: Gap.xl, top: Gap.xs),
        child: Text(
          widget.text,
          key: const Key('trap-note'),
          style: AppText.penNote.copyWith(fontSize: 20, height: 1.3),
        ),
      ),
    ),
  );
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.content, required this.answered});
  final Content content;
  final Answered answered;

  @override
  Widget build(BuildContext context) {
    final q = answered.dealt.question;
    final group = content.groupOf(q);
    final ans = answered.dealt.options.indexWhere((o) => o.isAnswer);
    final sentence = q.example ?? q.stem;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(Gap.m, Gap.m, Gap.m, Gap.s),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PopText(
                    child: Text(
                      answered.correct ? '정답!' : '함정!',
                      key: const Key('verdict'),
                      style: AppText.penMark,
                    ),
                  ),
                  const SizedBox(width: Gap.m),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: Gap.xs),
                      child: FitWordsText(
                        '정답 ${circled(ans)} ${q.answer.text}',
                        style: AppText.label,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.s),
              Text(q.explanation, style: AppText.body),
              const SizedBox(height: Gap.l),
              MaskReveal(
                '왜 헷갈릴까',
                style: AppText.label.copyWith(color: Palette.redPen),
              ),
              const SizedBox(height: Gap.xs),
              Text(group.confusionReason, style: AppText.body),
              const SizedBox(height: Gap.m),
              const Divider(),
              ComparisonRows(content: content, group: group),
              const SizedBox(height: Gap.l),
              Text(
                '선택지 해설',
                style: AppText.label.copyWith(color: Palette.redPen),
              ),
              for (var k = 0; k < answered.dealt.options.length; k++)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text:
                              '${circled(k)} ${answered.dealt.options[k].text}  ',
                          style: AppText.label,
                        ),
                        TextSpan(text: answered.dealt.options[k].rationale),
                      ],
                    ),
                    style: AppText.body,
                  ),
                ),
              if (sentence != null) ...[
                const SizedBox(height: Gap.l),
                Text(
                  '예문',
                  style: AppText.label.copyWith(color: Palette.redPen),
                ),
                const SizedBox(height: Gap.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sentence.en.replaceAll('____', q.answer.text),
                        style: AppText.body.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SpeakButton(sentence.en.replaceAll('____', q.answer.text)),
                  ],
                ),
                Text(
                  sentence.ko,
                  style: AppText.caption.copyWith(fontSize: 14),
                ),
              ],
              const SizedBox(height: Gap.l),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: const Key('share-question'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ShareQuestionScreen(
                          content: content,
                          dealt: answered.dealt,
                        ),
                      ),
                    ),
                    child: Text(
                      '문제 공유',
                      style: AppText.caption.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('report-error'),
                    onPressed: () => reportError(context, content, q),
                    child: Text(
                      '문제 오류 신고',
                      style: AppText.caption.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.m, Gap.s, Gap.m, Gap.m),
          child: FilledButton(
            key: const Key('next'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('다음'),
          ),
        ),
      ],
    );
  }
}

/// 혼동 단어 비교표: 단어 | 구분 포인트. 해설 시트와 오답노트에서 쓴다.
class ComparisonRows extends StatelessWidget {
  const ComparisonRows({super.key, required this.content, required this.group});
  final Content content;
  final Group group;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final c in group.comparison)
        Container(
          padding: const EdgeInsets.symmetric(vertical: Gap.s),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Palette.rule)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: FitWordsText(
                  content.wordOf(c.member)?.lemma ?? c.member,
                  style: AppText.label.copyWith(fontSize: 16),
                ),
              ),
              if (content.wordOf(c.member) case final w?) SpeakButton(w.lemma),
              Expanded(child: FitWordsText(c.point, style: AppText.body)),
            ],
          ),
        ),
    ],
  );
}
