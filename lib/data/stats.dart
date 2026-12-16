import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../quiz/deck.dart';
import 'models.dart';

/// 맞힌 수 / 푼 수.
class Tally {
  Tally([this.total = 0, this.correct = 0]);
  int total;
  int correct;
  int get wrong => total - correct;
  int get percent => total == 0 ? 0 : (correct * 100 / total).round();
}

/// 성적표 집계(문서 02 3.6절). 풀이 하나하나가 아니라 합계만 남긴다(D29).
class Stats extends ChangeNotifier {
  static const _key = 'stats';
  final byCause = {for (final c in Cause.values) c: Tally()};
  final byDifficulty = {for (final d in Difficulty.values) d: Tally()};
  final days = <String>{}; // 한 문제라도 푼 날(dayKey)

  Tally get overall => byDifficulty.values.fold(
    Tally(),
    (s, t) => s
      ..total += t.total
      ..correct += t.correct,
  );

  /// 가장 많이 틀린 이유. 아직 틀린 적이 없으면 null.
  Cause? get mostConfused {
    final worst = byCause.entries.reduce(
      (a, b) => b.value.wrong > a.value.wrong ? b : a,
    );
    return worst.value.wrong == 0 ? null : worst.key;
  }

  /// 오늘(또는 오늘 아직 안 풀었으면 어제)까지 이어진 연속 학습일.
  int streak(DateTime today) {
    var d = DateTime(today.year, today.month, today.day);
    if (!days.contains(dayKey(d))) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (days.contains(dayKey(d))) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    void fill<T extends Enum>(Map<T, Tally> into, Map<String, dynamic> src) {
      for (final e in into.entries) {
        final v = src[e.key.name] as List?;
        if (v != null) {
          e.value
            ..total += v[0] as int
            ..correct += v[1] as int;
        }
      }
    }

    fill(byCause, j['cause'] as Map<String, dynamic>);
    fill(byDifficulty, j['difficulty'] as Map<String, dynamic>);
    days.addAll((j['days'] as List).cast<String>());
    notifyListeners();
  }

  /// 설정 > 성적표 초기화.
  Future<void> clear() async {
    for (final t in [...byCause.values, ...byDifficulty.values]) {
      t
        ..total = 0
        ..correct = 0;
    }
    days.clear();
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
  }

  Future<void> record(
    Cause cause,
    Difficulty difficulty, {
    required bool correct,
    DateTime? at,
  }) async {
    for (final t in [byCause[cause]!, byDifficulty[difficulty]!]) {
      t.total++;
      if (correct) t.correct++;
    }
    days.add(dayKey(at ?? DateTime.now()));
    notifyListeners();
    Map<String, List<int>> dump<T extends Enum>(Map<T, Tally> m) => {
      for (final e in m.entries) e.key.name: [e.value.total, e.value.correct],
    };
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode({
        'cause': dump(byCause),
        'difficulty': dump(byDifficulty),
        'days': days.toList(),
      }),
    );
  }
}
