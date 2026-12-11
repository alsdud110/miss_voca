import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/data/models.dart';

import 'helpers.dart';

/// 앱이 기대하는 최소 구조 검사. 전체 규칙(V01~)은 tool/ 검증 스크립트의 몫이다.
void main() {
  final c = loadBundled();

  test('every question references existing group, target word and sense', () {
    for (final q in c.questions) {
      expect(c.groups, contains(q.groupId), reason: q.id);
      final parts = q.target.split('#');
      expect(c.words[parts[0]]?.sense(parts[1]), isNotNull, reason: q.id);
    }
  });

  test('exactly 4 options, exactly 1 answer, unique option ids', () {
    for (final q in c.questions) {
      expect(q.options, hasLength(4), reason: q.id);
      expect(q.options.where((o) => o.isAnswer), hasLength(1), reason: q.id);
      expect(q.options.map((o) => o.id).toSet(), hasLength(4), reason: q.id);
    }
  });

  test('cloze stem has exactly one blank; meaning choice has an example', () {
    for (final q in c.questions) {
      if (q.type == QuestionType.clozeChoice) {
        expect('____'.allMatches(q.stem!.en), hasLength(1), reason: q.id);
      } else {
        expect(q.example, isNotNull, reason: q.id);
      }
    }
  });

  test('group members and comparison point at existing words', () {
    for (final g in c.groups.values) {
      expect(g.members.length, inInclusiveRange(2, 4), reason: g.id);
      for (final m in [...g.members, ...g.comparison.map((x) => x.member)]) {
        expect(c.wordOf(m), isNotNull, reason: '${g.id} $m');
      }
    }
  });
}
