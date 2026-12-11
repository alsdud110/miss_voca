import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../tool/validate.dart';

/// 원본을 깊은 복사해 한 군데만 망가뜨린 뒤, 그 규칙이 실제로 걸리는지 본다.
void main() {
  final base = ContentSet.load('content');
  ContentSet copy() => ContentSet(
    (jsonDecode(jsonEncode(base.words)) as List).cast<Map<String, dynamic>>(),
    {
      for (final e in base.groups.entries)
        e.key: jsonDecode(jsonEncode(e.value)) as Map<String, dynamic>,
    },
  );
  Map<String, dynamic> firstGroup(ContentSet c) => c.groups.values.first;
  Map<String, dynamic> q(ContentSet c, String type) => c.groups.values
      .expand((g) => (g['questions'] as List).cast<Map<String, dynamic>>())
      .firstWhere((x) => x['type'] == type);
  Set<String> rules(ContentSet c) =>
      validate(c).where((i) => !i.warning).map((i) => i.rule).toSet();

  test('현재 원본은 오류가 없다', () {
    expect(rules(base), isEmpty, reason: validate(base).join('\n'));
  });

  test('V03 정답이 둘', () {
    final c = copy();
    final opts = (q(c, 'meaning_choice')['options'] as List)
        .cast<Map<String, dynamic>>();
    opts[1]['isAnswer'] = true;
    expect(rules(c), contains('V03'));
  });

  test('V04 선택지 문구 겹침(조사·공백 차이)', () {
    final c = copy();
    final opts = (q(c, 'meaning_choice')['options'] as List)
        .cast<Map<String, dynamic>>();
    opts[3]['text'] = '${opts[2]['text']} ';
    expect(rules(c), contains('V04'));
  });

  test('V05 혼동 상대에서 온 오답 없음', () {
    final c = copy();
    for (final o
        in (q(c, 'meaning_choice')['options'] as List)
            .cast<Map<String, dynamic>>()) {
      if (o['isAnswer'] != true) o['from'] = null;
    }
    expect(rules(c), contains('V05'));
  });

  test('V06 정답 문구가 타깃 뜻과 다름', () {
    final c = copy();
    final opts = (q(c, 'meaning_choice')['options'] as List)
        .cast<Map<String, dynamic>>();
    opts.firstWhere((o) => o['isAnswer'] == true)['text'] = '다른 뜻';
    expect(rules(c), contains('V06'));
  });

  test('V07 빈칸 두 개', () {
    final c = copy();
    final stem = q(c, 'cloze_choice')['stem'] as Map<String, dynamic>;
    stem['en'] = '${stem['en']} ____';
    expect(rules(c), contains('V07'));
  });

  test('V09 예문에 타깃 단어 없음', () {
    final c = copy();
    (q(c, 'meaning_choice')['example'] as Map<String, dynamic>)['en'] =
        'Nothing here.';
    expect(rules(c), contains('V09'));
  });

  test('V11 한국어 선택지 18자 초과', () {
    final c = copy();
    (q(c, 'meaning_choice')['options'] as List)
            .cast<Map<String, dynamic>>()[1]['text'] =
        '아주아주아주아주아주 긴 한국어 선택지입니다';
    expect(rules(c), contains('V11'));
  });

  test('V13 다른 그룹과 멤버 조합이 같음', () {
    final c = copy();
    final gs = c.groups.values.toList();
    gs[1]['members'] = [...(gs[0]['members'] as List)];
    expect(rules(c), contains('V13'));
  });

  test('V15 승인 상태인데 사람 승인 기록이 없음', () {
    final c = copy();
    final g = firstGroup(c);
    (g['questions'] as List).cast<Map<String, dynamic>>().first['status'] =
        'approved';
    expect(rules(c), contains('V15'));
  });

  test('V16 허용되지 않은 출처', () {
    final c = copy();
    final g = firstGroup(c);
    final qid = (g['questions'] as List)
        .cast<Map<String, dynamic>>()
        .first['id'];
    ((g['history'] as Map)[qid] as Map)['sources'] = [
      {'source': 'naver', 'checked': '뜻'},
    ];
    expect(rules(c), contains('V16'));
  });
}
