import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/data/models.dart';
import 'package:miss_voca/quiz/deck.dart';

import 'helpers.dart';

void main() {
  final c = loadBundled();
  final day = DateTime(2026, 12, 11);

  group('오늘의 5문제', () {
    test('same day + same data version → same questions and option order', () {
      final a = Deck.daily(c.questions, day, '0.1.0');
      final b = Deck.daily(c.questions.reversed.toList(), day, '0.1.0');
      String sig(List<Dealt> d) => d
          .map((x) => '${x.question.id}:${x.options.map((o) => o.id).join()}')
          .join(',');
      expect(sig(a), sig(b));
    });

    test('golden: stable rng output never changes across platforms', () {
      // 표준 mulberry32 + FNV-1a(JS 참조 구현)와 같은 값이다.
      // 이 값이 바뀌면 앱 버전마다 같은 날 다른 문제가 나온다. 알고리즘을 일부러 바꿀 때만 갱신한다.
      final r = StableRng(stableHash('2026-12-11|0.1.0'));
      expect(
        [for (var i = 0; i < 3; i++) r.nextUint32()],
        [4193656000, 2283725750, 2067660770],
      );
    });

    test('4 meaning + 1 cloze from 5 different groups', () {
      for (var i = 0; i < 30; i++) {
        final d = Deck.daily(c.questions, day.add(Duration(days: i)), '0.1.0');
        expect(d, hasLength(5));
        expect(
          d.where((x) => x.question.type == QuestionType.clozeChoice),
          hasLength(1),
        );
        expect(d.map((x) => x.question.groupId).toSet(), hasLength(5));
      }
    });

    test('different days give different sets at least sometimes', () {
      final sigs = {
        for (var i = 0; i < 10; i++)
          Deck.daily(
            c.questions,
            day.add(Duration(days: i)),
            '0.1.0',
          ).map((x) => x.question.id).join(),
      };
      expect(sigs.length, greaterThan(1));
    });
  });

  test('shuffle puts the answer in each of the 4 positions about equally', () {
    final q = c.questions.first;
    final counts = List.filled(4, 0);
    const n = 8000;
    for (var i = 0; i < n; i++) {
      final d = Deck.deal(q, rng: StableRng(i * 7919));
      counts[d.options.indexWhere((o) => o.isAnswer)]++;
    }
    for (final k in counts) {
      expect(
        k,
        inInclusiveRange(n ~/ 4 - 300, n ~/ 4 + 300),
        reason: '$counts',
      );
    }
  });

  test('random filters by condition and keeps all options', () {
    final d = Deck.random(
      c.questions,
      where: (q) => q.difficulty == Difficulty.basic,
      rnd: Random(1),
    );
    expect(d, isNotEmpty);
    expect(d.every((x) => x.question.difficulty == Difficulty.basic), isTrue);
    expect(d.every((x) => x.options.length == 4), isTrue);
  });
}
