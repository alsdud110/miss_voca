import 'dart:math';

import '../data/models.dart';

/// 화면에 낼 한 문제. 선택지는 이미 섞인 순서다.
class Dealt {
  const Dealt(this.question, this.options);
  final Question question;
  final List<Option> options;
}

/// 플랫폼과 무관하게 같은 수열을 내는 작은 난수 생성기(mulberry32).
/// dart:math Random(seed)는 구현이 바뀔 수 있어 "모든 기기에서 같은 오늘의 5문제"에 쓰지 않는다.
class StableRng {
  StableRng(int seed) : _s = seed & 0xFFFFFFFF;
  int _s;

  int nextUint32() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _s;
    t = _imul(t ^ (t >> 15), t | 1);
    t ^= (t + _imul(t ^ (t >> 7), t | 61)) & 0xFFFFFFFF;
    return (t ^ (t >> 14)) & 0xFFFFFFFF;
  }

  int nextInt(int max) => nextUint32() % max;

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;
}

/// 문자열의 고정 해시(FNV-1a 32bit). String.hashCode는 실행마다 같다는 보장이 없다.
int stableHash(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

List<T> _shuffled<T>(List<T> xs, int Function(int max) nextInt) {
  final out = [...xs];
  for (var i = out.length - 1; i > 0; i--) {
    final j = nextInt(i + 1);
    final tmp = out[i];
    out[i] = out[j];
    out[j] = tmp;
  }
  return out;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// 출제 규칙. docs/02_mvp_scope.md 4절, docs/11_taxonomy_schema.md 6절.
abstract final class Deck {
  /// 선택지를 섞는다(D12). rng가 없으면 매번 다르게 섞는다.
  static Dealt deal(Question q, {StableRng? rng}) {
    final next = rng?.nextInt ?? Random().nextInt;
    return Dealt(q, _shuffled(q.options, next));
  }

  /// 오늘의 5문제: 뜻 고르기 4 + 빈칸형 1, 서로 다른 그룹에서.
  /// 같은 날짜·같은 데이터 버전이면 모든 기기에서 문제와 선택지 순서가 같다.
  static List<Dealt> daily(
    List<Question> all,
    DateTime localDay,
    String dataVersion, {
    int size = 5,
  }) {
    final seed = stableHash('${dayKey(localDay)}|$dataVersion');
    final rng = StableRng(seed);
    // 입력 순서에 흔들리지 않도록 ID로 정렬한 뒤 섞는다.
    final pool = _shuffled(
      [...all]..sort((a, b) => a.id.compareTo(b.id)),
      rng.nextInt,
    );

    final picked = <Question>[];
    final usedGroups = <String>{};
    void take(QuestionType type, int n) {
      for (final q in pool) {
        if (n == 0) return;
        if (q.type != type || usedGroups.contains(q.groupId)) continue;
        picked.add(q);
        usedGroups.add(q.groupId);
        n--;
      }
    }

    // 빈칸형은 "그 그룹을 빼고도 뜻 고르기 그룹이 4개 남는" 것 중 첫 번째를 고른다.
    final meaningGroups = {
      for (final q in pool)
        if (q.type == QuestionType.meaningChoice) q.groupId,
    };
    final cloze = pool
        .where((q) => q.type == QuestionType.clozeChoice)
        .toList();
    final pick =
        cloze
            .where(
              (q) => meaningGroups.difference({q.groupId}).length >= size - 1,
            )
            .firstOrNull ??
        cloze.firstOrNull;
    if (pick != null) {
      picked.add(pick);
      usedGroups.add(pick.groupId);
    }
    take(QuestionType.meaningChoice, size - picked.length);
    // 빈칸형이나 그룹이 모자라면 남은 문제로 채운다.
    for (final q in pool) {
      if (picked.length >= size) break;
      if (!picked.contains(q)) picked.add(q);
    }
    final ordered = _shuffled(picked, rng.nextInt);
    return [
      for (final q in ordered)
        deal(q, rng: StableRng(stableHash('$seed|${q.id}'))),
    ];
  }

  /// 자유 퀴즈·카테고리·난이도: 조건에 맞는 문제에서 무작위로.
  static List<Dealt> random(
    List<Question> all, {
    int size = 10,
    bool Function(Question)? where,
    Random? rnd,
  }) {
    final r = rnd ?? Random();
    final pool = _shuffled(all.where(where ?? (_) => true).toList(), r.nextInt);
    return [for (final q in pool.take(size)) deal(q)];
  }
}
