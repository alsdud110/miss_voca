// 콘텐츠 원본(content/) 구조 검증. 규칙은 docs/11_taxonomy_schema.md 7절 V01~V16.
// 의미가 맞는지는 보지 않는다. 통과가 품질을 뜻하지 않는다.
//
//   dart run tool/validate.dart          검사만
//   dart run tool/validate.dart --mark   오류 없는 drafted 문제를 struct_passed로 바꾸고 이력에 남긴다
import 'dart:convert';
import 'dart:io';

const toolVersion = '0.1.0';

/// docs/10_data_sources_license.md 의 출처 코드.
const allowedSources = {
  'own',
  'cmudict',
  'britfone',
  'oewn',
  'wordnet',
  'gngram',
  'wiktionary',
  'wikipedia', //
  'krdict',
  'opendict',
  'stdict',
  'ngsl',
  'wordfreq',
  'languagetool',
  'tatoeba',
  'cefrj',
};
const causes = {
  'spelling',
  'affix',
  'prefix',
  'sound',
  'nuance',
  'polarity',
  'konglish',
  'polysemy',
  'pos',
  'collocation',
};
const difficulties = {'basic', 'intermediate', 'advanced'};
const statuses = {
  'candidate', 'drafted', 'struct_passed', 'cross_reviewed', 'human_review', //
  'needs_revision', 'approved', 'rejected', 'retired',
};
const posCodes = {'n', 'v', 'adj', 'adv', 'prep', 'conj', 'etc'};

final _wordId = RegExp(r'^w_[a-z][a-z0-9_]*$');
final _senseId = RegExp(r'^s\d+$');
final _groupId = RegExp(r'^g_\d{4}$');
final _questionId = RegExp(r'^q_(\d{4})_([mc])\d+$');

class Issue {
  Issue(this.rule, this.where, this.message, {this.warning = false});
  final String rule;
  final String where;
  final String message;
  final bool warning;
  @override
  String toString() => '${warning ? 'WARN' : 'FAIL'} $rule $where: $message';
}

class ContentSet {
  ContentSet(this.words, this.groups);
  final List<Map<String, dynamic>> words;

  /// 파일 경로 → 그룹 JSON
  final Map<String, Map<String, dynamic>> groups;

  static ContentSet load(String root) {
    final words = (jsonDecode(
      File('$root/words.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    // 대량 생성 중에는 배치별 단어를 content/_staging/words_*.json에 따로 둔다.
    // 같은 단어 ID면 뜻만 덧붙인다(뜻 ID가 겹치면 V01로 걸린다). 병합 후 폴더는 지운다.
    final staging = Directory('$root/_staging');
    if (staging.existsSync()) {
      final byId = {for (final w in words) w['id']: w};
      final extra =
          staging
              .listSync()
              .whereType<File>()
              .where((f) => RegExp(r'words_[^\\/]*\.json$').hasMatch(f.path))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final f in extra) {
        for (final w in (jsonDecode(
          f.readAsStringSync(),
        ) as List).cast<Map<String, dynamic>>()) {
          final old = byId[w['id']];
          if (old == null) {
            words.add(w);
            byId[w['id']] = w;
          } else {
            (old['senses'] as List).addAll(w['senses'] as List);
          }
        }
      }
    }
    final dir = Directory('$root/groups');
    final files = dir.existsSync()
        ? (dir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.json'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path)))
        : <File>[];
    return ContentSet(words, {
      for (final f in files)
        f.path: jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    });
  }
}

/// 한국어 선택지 비교용: 공백·문장부호·끝 조사를 걷어낸다.
String _norm(String s) => s
    .replaceAll(RegExp(r'[\s.,!?·()]'), '')
    .replaceAll(RegExp(r'(을|를|이|가|은|는|의)$'), '')
    .toLowerCase();

List<Issue> validate(ContentSet c) {
  final issues = <Issue>[];
  void fail(String rule, String where, String msg) =>
      issues.add(Issue(rule, where, msg));
  void warn(String rule, String where, String msg) =>
      issues.add(Issue(rule, where, msg, warning: true));

  // ── 단어
  final senses = <String, Map<String, dynamic>>{}; // 'w_x#s1' → sense
  final wordIds = <String>{};
  for (final w in c.words) {
    final id = w['id'] as String? ?? '';
    if (!_wordId.hasMatch(id)) fail('V01', id, '단어 ID 형식');
    if (!wordIds.add(id)) fail('V01', id, '단어 ID 중복');
    final ss = (w['senses'] as List? ?? const []).cast<Map<String, dynamic>>();
    if (ss.isEmpty) fail('V02', id, '뜻(senses)이 없다');
    final sIds = <String>{};
    for (final s in ss) {
      final sid = s['id'] as String? ?? '';
      if (!_senseId.hasMatch(sid) || !sIds.add(sid)) {
        fail('V01', '$id#$sid', '뜻 ID 형식 또는 중복');
      }
      if (!posCodes.contains(s['pos'])) {
        fail('V01', '$id#$sid', '품사 코드 ${s['pos']}');
      }
      if ((s['ko'] as String? ?? '').trim().isEmpty) {
        fail('V02', '$id#$sid', '한국어 뜻(ko)이 비었다');
      }
      senses['$id#$sid'] = s;
    }
    for (final r
        in (w['refs'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      if (!allowedSources.contains(r['source'])) {
        fail('V16', id, '허용되지 않은 출처 ${r['source']}');
      }
    }
  }
  final lemmaOf = {
    for (final w in c.words)
      w['id'] as String: (w['lemma'] as String? ?? '').toLowerCase(),
  };

  // ── 그룹·문제
  final groupIds = <String>{};
  final questionIds = <String>{};
  final memberSets = <String, String>{}; // 정렬된 멤버 조합 → 그룹 ID
  for (final entry in c.groups.entries) {
    final g = entry.value;
    final gid = g['id'] as String? ?? '';
    final fileName = entry.key.split(RegExp(r'[\\/]')).last;
    if (!_groupId.hasMatch(gid)) fail('V01', gid, '그룹 ID 형식');
    if (fileName != '$gid.json') {
      fail('V01', gid, '파일 이름($fileName)이 그룹 ID와 다르다');
    }
    if (!groupIds.add(gid)) fail('V01', gid, '그룹 ID 중복');
    if (!causes.contains(g['primaryCause'])) {
      fail('V01', gid, '혼동 원인 코드 ${g['primaryCause']}');
    }
    if (!difficulties.contains(g['difficulty'])) {
      fail('V01', gid, '난이도 코드 ${g['difficulty']}');
    }
    if (!statuses.contains(g['status'])) {
      fail('V15', gid, '상태 코드 ${g['status']}');
    }

    final members = (g['members'] as List? ?? const []).cast<String>();
    if (members.length < 2 || members.length > 4) fail('V02', gid, '멤버는 2~4개');
    for (final m in members) {
      if (!senses.containsKey(m)) fail('V02', gid, '없는 멤버 $m');
    }
    // 탈락(rejected) 그룹은 기록으로만 남으므로 중복 검사에서 뺀다(중복이라 탈락시킨 경우 포함).
    if (g['status'] != 'rejected') {
      final key = ([...members]..sort()).join('|');
      final dup = memberSets[key];
      if (dup != null) fail('V13', gid, '$dup 과 멤버 조합이 같다');
      memberSets[key] = gid;
    }
    final compared = (g['comparison'] as List? ?? const [])
        .map((x) => (x as Map)['member'])
        .toSet();
    if (!compared.containsAll(members)) fail('V02', gid, '비교 포인트가 없는 멤버가 있다');
    if ((g['confusionReason'] as String? ?? '').trim().isEmpty) {
      fail('V02', gid, '혼동 이유가 비었다');
    }

    final history = (g['history'] as Map<String, dynamic>?) ?? const {};
    final seenTargetType = <String>{};
    for (final q
        in (g['questions'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      final qid = q['id'] as String? ?? '';
      final where = '$gid/$qid';
      final m = _questionId.firstMatch(qid);
      final type = q['type'];
      if (m == null) {
        fail('V01', where, '문제 ID 형식');
      } else {
        if ('g_${m.group(1)}' != gid) fail('V01', where, '문제 ID의 그룹 번호가 다르다');
        final expected = m.group(2) == 'm' ? 'meaning_choice' : 'cloze_choice';
        if (type != expected) {
          fail('V01', where, 'ID 접미사(${m.group(2)})와 유형($type)이 맞지 않는다');
        }
      }
      if (!questionIds.add(qid)) fail('V01', where, '문제 ID 중복');
      if (!statuses.contains(q['status'])) {
        fail('V15', where, '상태 코드 ${q['status']}');
      }
      if (!difficulties.contains(q['difficulty'])) {
        fail('V01', where, '난이도 코드 ${q['difficulty']}');
      }

      final target = q['target'] as String? ?? '';
      if (!senses.containsKey(target)) fail('V02', where, '없는 타깃 $target');
      if (!members.contains(target)) fail('V02', where, '타깃이 그룹 멤버가 아니다');
      if (!seenTargetType.add('$target|$type')) {
        fail('V12', where, '같은 타깃·같은 유형의 문제가 이미 있다');
      }

      final options = (q['options'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      if (options.length != 4) fail('V03', where, '선택지가 ${options.length}개');
      if (options.where((o) => o['isAnswer'] == true).length != 1) {
        fail('V03', where, '정답이 1개가 아니다');
      }
      final optIds = options.map((o) => o['id']).toSet();
      if (!optIds.containsAll(const {'a', 'b', 'c', 'd'}) ||
          optIds.length != 4) {
        fail('V01', where, '선택지 ID는 a~d');
      }
      final normed = options
          .map((o) => _norm(o['text'] as String? ?? ''))
          .toSet();
      if (normed.length != options.length) fail('V04', where, '선택지 문구가 겹친다');
      for (final o in options) {
        final from = o['from'];
        if (from != null && !senses.containsKey(from)) {
          fail('V02', where, '선택지 from이 없는 뜻 $from');
        }
        if ((o['rationale'] as String? ?? '').trim().isEmpty) {
          fail('V02', where, '선택지 ${o['id']} 해설이 없다');
        }
      }
      final rivals = members.where((x) => x != target).toSet();
      if (!options.any(
        (o) => o['isAnswer'] != true && rivals.contains(o['from']),
      )) {
        fail('V05', where, '혼동 상대에서 온 오답이 없다');
      }
      final answer = options.where((o) => o['isAnswer'] == true).firstOrNull;

      final sentences = <String>[];
      if (type == 'meaning_choice') {
        if (answer != null && answer['text'] != senses[target]?['ko']) {
          fail(
            'V06',
            where,
            '정답 "${answer['text']}"이 타깃 뜻 "${senses[target]?['ko']}"과 다르다',
          );
        }
        for (final o in options) {
          if ((o['text'] as String).runes.length > 18) {
            fail('V11', where, '한국어 선택지 18자 초과: ${o['text']}');
          }
        }
        final ex = q['example'] as Map<String, dynamic>?;
        if (ex == null) {
          fail('V09', where, '뜻 고르기에 예문이 없다');
        } else {
          final en = ex['en'] as String? ?? '';
          final surface = ex['surface'] as String? ?? '';
          sentences.add(en);
          if (surface.isEmpty ||
              !en.toLowerCase().contains(surface.toLowerCase())) {
            fail('V09', where, '예문에 surface "$surface"가 없다');
          }
          if ((ex['ko'] as String? ?? '').isEmpty) {
            fail('V09', where, '예문 번역이 없다');
          }
        }
        if (g['primaryCause'] == 'polysemy' &&
            (q['context'] as String? ?? '').isEmpty) {
          fail('V10', where, '다의어 뜻 고르기에 문맥 문장이 없다');
        }
        if (q['context'] is String) sentences.add(q['context'] as String);
      } else if (type == 'cloze_choice') {
        final stem = q['stem'] as Map<String, dynamic>?;
        final en = stem?['en'] as String? ?? '';
        sentences.add(en);
        if ('____'.allMatches(en).length != 1) {
          fail('V07', where, '빈칸(____)이 정확히 한 번이 아니다');
        }
        if ((stem?['ko'] as String? ?? '').isEmpty) {
          fail('V07', where, '빈칸 문장 번역이 없다');
        }
        if (!options.every(
          (o) =>
              RegExp(r"^[A-Za-z][A-Za-z' -]*$")
                  .hasMatch(o['text'] as String? ?? ''),
        )) {
          fail('V08', where, '빈칸형 선택지는 영어 단어여야 한다');
        }
        if (options.where((o) => members.contains(o['from'])).length < 2) {
          fail('V08', where, '그룹 멤버 선택지가 2개 미만');
        }
        for (final o in options) {
          final from = o['from'] as String?;
          if (from != null &&
              lemmaOf[from.split('#').first] !=
                  (o['text'] as String).toLowerCase()) {
            warn('V08', where, '선택지 "${o['text']}"와 from 표제어가 다르다(어형 변화면 무시)');
          }
        }
      } else {
        fail('V01', where, '문제 유형 $type');
      }
      for (final s in sentences) {
        if (s.length > 120) fail('V11', where, '영어 문장 120자 초과');
      }
      if ((q['explanation'] as String? ?? '').runes.length > 200) {
        fail('V11', where, '핵심 해설 200자 초과');
      }
      if ((q['explanation'] as String? ?? '').trim().isEmpty) {
        fail('V02', where, '핵심 해설이 없다');
      }

      // V15·V16: 이력
      final h = history[qid] as Map<String, dynamic>?;
      if (h == null) {
        fail('V15', where, '이력(history)이 없다');
        continue;
      }
      final srcs = (h['sources'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      for (final s in srcs) {
        if (!allowedSources.contains(s['source'])) {
          fail('V16', where, '허용되지 않은 출처 ${s['source']}');
        }
      }
      if (q['status'] == 'approved') {
        final rev = q['rev'];
        final sc = h['structCheck'] as Map<String, dynamic>?;
        final reviews = (h['reviews'] as List? ?? const [])
            .cast<Map<String, dynamic>>();
        final ap = h['approval'] as Map<String, dynamic>?;
        // D23: Codex 검수 기록은 요구하지 않는다.
        if (sc?['rev'] != rev || sc?['passed'] != true) {
          fail('V15', where, '같은 rev의 구조 검증 통과 기록이 없다');
        }
        if (!reviews.any(
          (r) =>
              r['by'] == 'human' &&
              r['rev'] == rev &&
              r['verdict'] == 'approve',
        )) {
          fail('V15', where, '같은 rev의 사람 승인 기록이 없다');
        }
        if (ap?['rev'] != rev) fail('V15', where, '승인 기록의 rev가 다르다');
        if (srcs.where((s) => s['source'] != 'own').length < 2) {
          fail('V15', where, '참조 자료가 2개 미만');
        }
      }
    }
  }
  if (c.groups.isNotEmpty) {
    warn('V14', '-', 'OEWN 데이터가 저장소에 없어 표제어 존재 확인을 건너뛰었다. 사람이 확인한다');
  }
  return issues;
}

/// 오류 없는 drafted 문제를 struct_passed로 올리고 structCheck를 남긴다. 바뀐 문제 수를 돌려준다.
int markPassed(ContentSet c, List<Issue> issues, {required String today}) {
  final failed = issues.where((i) => !i.warning).map((i) => i.where).toSet();
  var n = 0;
  for (final entry in c.groups.entries) {
    final g = entry.value;
    final gid = g['id'] as String;
    if (failed.contains(gid)) continue;
    var changed = false;
    final history = (g['history'] as Map<String, dynamic>?) ?? {};
    for (final q in (g['questions'] as List).cast<Map<String, dynamic>>()) {
      final qid = q['id'] as String;
      if (q['status'] != 'drafted' || failed.contains('$gid/$qid')) continue;
      q['status'] = 'struct_passed';
      (history[qid] as Map<String, dynamic>)['structCheck'] = {
        'rev': q['rev'],
        'passed': true,
        'toolVersion': toolVersion,
        'at': today,
      };
      changed = true;
      n++;
    }
    if (changed && g['status'] == 'drafted') g['status'] = 'struct_passed';
    if (changed) {
      File(
        entry.key,
      ).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(g)}\n');
    }
  }
  return n;
}

void main(List<String> args) {
  final c = ContentSet.load('content');
  var issues = validate(c);
  // --only=100-130: 그룹 번호 범위의 문제만 보고한다(배치 작업용). --mark와 같이 쓰면 그 범위만 올린다.
  final only = args
      .where((a) => a.startsWith('--only='))
      .map((a) => a.substring(7).split('-').map(int.parse).toList())
      .firstOrNull;
  if (only != null) {
    bool inRange(String gid) {
      final n = int.tryParse(gid.replaceFirst('g_', ''));
      return n != null && n >= only[0] && n <= only[1];
    }

    c.groups.removeWhere((_, g) => !inRange(g['id'] as String));
    issues = issues.where((i) => inRange(i.where.split('/').first)).toList();
  }
  for (final i in issues) {
    stdout.writeln(i);
  }
  final errors = issues.where((i) => !i.warning).length;
  final qCount = c.groups.values.fold<int>(
    0,
    (n, g) => n + (g['questions'] as List).length,
  );
  stdout.writeln(
    '그룹 ${c.groups.length}개, 문제 $qCount개, 오류 $errors건, 경고 ${issues.length - errors}건',
  );
  if (args.contains('--mark')) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    stdout.writeln(
      'struct_passed로 올림: ${markPassed(c, issues, today: today)}문제',
    );
  }
  exitCode = errors == 0 ? 0 : 1;
}
