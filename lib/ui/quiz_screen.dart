import 'package:flutter/material.dart';

import '../data/content.dart';
import '../data/models.dart';
import '../quiz/deck.dart';
import '../theme/tokens.dart';
import 'motion.dart';
import 'paper.dart';
import 'pen.dart';
import 'result_screen.dart';
import 'text_anim.dart';

/// 한 문제의 풀이 결과. 기록에는 화면 번호가 아니라 선택지 ID를 남긴다.
class Answered {
  const Answered(this.dealt, this.chosenId);
  final Dealt dealt;
  final String chosenId;
  bool get correct => dealt.question.answer.id == chosenId;
  int get chosenIndex => dealt.options.indexWhere((o) => o.id == chosenId);
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.content,
    required this.title,
    required this.deck,
  });
  final Content content;
  final String title;
  final List<Dealt> deck;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  /// 빨간펜이 다 그어진 뒤 해설이 올라온다.
  static const _sheetDelay = Duration(milliseconds: 650);

  int _i = 0;
  final _answers = <Answered>[];

  Dealt get _cur => widget.deck[_i];
  Answered? get _graded => _answers.length > _i ? _answers[_i] : null;

  Future<void> _choose(Option o) async {
    if (_graded != null) return;
    setState(() => _answers.add(Answered(_cur, o.id)));
    // TODO(PART 4): 풀이 기록을 SQLite에 저장한다.
    await Future<void>.delayed(_sheetDelay);
    if (mounted) await _openSheet();
  }

  Future<void> _openSheet() async {
    final next = await showAppSheet<bool>(
      context,
      (_) => _Explanation(content: widget.content, answered: _answers[_i]),
    );
    if (next == true && mounted) _next();
  }

  void _next() {
    if (_i + 1 >= widget.deck.length) {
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
                      '${_i + 1}. ${q.type == QuestionType.meaningChoice ? '다음 단어의 뜻으로 가장 알맞은 것은?' : '빈칸에 들어갈 가장 알맞은 단어는?'}',
                      key: ValueKey('prompt-${q.id}'),
                      style: AppText.body.copyWith(fontSize: 17),
                      perChar: const Duration(milliseconds: 28),
                    ),
                    const SizedBox(height: Gap.m),
                    _Prompt(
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
                          onPressed: _openSheet,
                          child: const Text('해설 다시 보기'),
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

class _Prompt extends StatelessWidget {
  const _Prompt({super.key, required this.content, required this.question});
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
        Flexible(child: Text(option.text, style: AppText.option)),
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
          child: Row(
            children: [
              Flexible(child: line),
              if (wrongPick) ...[
                const SizedBox(width: Gap.m),
                const PopText(
                  delay: Duration(milliseconds: 260),
                  child: Text('← 함정!', style: AppText.penNote),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.xs),
                    child: Text(
                      '정답 ${circled(ans)} ${q.answer.text}',
                      style: AppText.label,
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
              for (final c in group.comparison)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: Gap.s),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Palette.rule)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text(
                          content.wordOf(c.member)?.lemma ?? c.member,
                          style: AppText.label.copyWith(fontSize: 16),
                        ),
                      ),
                      Expanded(child: Text(c.point, style: AppText.body)),
                    ],
                  ),
                ),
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
                Text(
                  sentence.en.replaceAll('____', q.answer.text),
                  style: AppText.body.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  sentence.ko,
                  style: AppText.caption.copyWith(fontSize: 14),
                ),
              ],
              // TODO(PART 3): 발음 듣기(TTS), 문제 공유, 오류 신고.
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
