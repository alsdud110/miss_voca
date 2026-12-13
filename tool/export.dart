// 콘텐츠 원본(content/)에서 앱 번들(assets/data)을 만든다.
// D26: 구조 검증을 통과한(struct_passed) 문제만 넣는다. 이력·검수 필드는 뺀다.
// 먼저 `dart run tool/validate.dart`가 오류 없이 끝나야 한다.
//
//   dart run tool/export.dart [데이터 버전]   (기본 0.1.0)
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  final version = args.isEmpty ? '0.1.0' : args.first;
  final allWords = {
    for (final w
        in jsonDecode(File('content/words.json').readAsStringSync()) as List)
      (w as Map<String, dynamic>)['id'] as String: w,
  };

  final groups = <Map<String, dynamic>>[];
  final questions = <Map<String, dynamic>>[];
  final used = <String>{};
  final files =
      Directory('content/groups')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final f in files) {
    final g = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final qs = [
      for (final q in g['questions'] as List)
        if ((q as Map<String, dynamic>)['status'] == 'struct_passed') q,
    ];
    if (qs.isEmpty) continue; // 살아 있는 문제가 없는 그룹은 뺀다
    groups.add({
      for (final k in const [
        'id',
        'title',
        'members',
        'primaryCause',
        'secondaryCauses',
        'difficulty',
        'confusionReason',
        'comparison',
      ])
        k: g[k],
    });
    questions.addAll(qs);
    used.addAll((g['members'] as List).cast<String>());
    used.addAll([
      for (final c in g['comparison'] as List) c['member'] as String,
    ]);
    for (final q in qs) {
      used.add(q['target'] as String);
      for (final o in q['options'] as List) {
        if (o['from'] != null) used.add(o['from'] as String);
      }
    }
  }

  final wordIds = {for (final r in used) r.split('#').first};
  final missing = wordIds.where((id) => !allWords.containsKey(id)).toList();
  if (missing.isNotEmpty) {
    stderr.writeln('words.json에 없는 단어: $missing');
    exit(1);
  }
  final words = [
    for (final id in wordIds.toList()..sort())
      {
        for (final k in const ['id', 'lemma', 'senses', 'ipa'])
          k: allWords[id]![k],
      },
  ];

  void write(String name, Object data) =>
      File('assets/data/$name').writeAsStringSync('${jsonEncode(data)}\n');
  write('words.json', words);
  write('groups.json', groups);
  write('questions.json', questions);
  // shortcut: sha256은 비워 둔다(crypto 패키지 없음). 무결성 검사가 필요해지면 채운다.
  File('assets/data/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 1,
      'dataVersion': version,
      'builtAt': DateTime.now().toIso8601String().substring(0, 10),
      'sample': false,
      'counts': {'words': words.length, 'groups': groups.length, 'questions': questions.length},
      'sha256': <String, String>{},
    })}\n',
  );
  stdout.writeln(
    '단어 ${words.length}, 그룹 ${groups.length}, 문제 ${questions.length} → assets/data',
  );
}
