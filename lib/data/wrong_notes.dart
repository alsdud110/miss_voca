import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 한 번이라도 틀린 문제의 기록.
class NoteEntry {
  NoteEntry({this.wrong = 0, this.streak = 0, this.done = false});
  int wrong; // 틀린 횟수
  int streak; // 마지막으로 틀린 뒤 연속으로 맞힌 횟수
  bool done; // 사용자가 학습 완료로 표시함

  Map<String, Object> toJson() => {'w': wrong, 's': streak, 'd': done};
  factory NoteEntry.fromJson(Map<String, dynamic> j) => NoteEntry(
    wrong: j['w'] as int,
    streak: j['s'] as int,
    done: j['d'] as bool,
  );
}

/// 오답노트(문서 02 3.5절). 틀린 문제만 문제 ID별로 남긴다.
// shortcut: shared_preferences에 JSON 한 덩어리로 저장한다(문제 1013개면 수십 KB). 성적표용 전체 풀이 기록이 필요해지면 SQLite로 옮긴다(PART 4).
class WrongNotes extends ChangeNotifier {
  static const _key = 'wrongNotes';
  final entries = <String, NoteEntry>{};

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    (jsonDecode(raw) as Map<String, dynamic>).forEach((id, j) {
      entries.putIfAbsent(id, () => NoteEntry.fromJson(j));
    });
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString(
      _key,
      jsonEncode(entries.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  /// 틀리면 저장하고, 이미 있는 문제를 맞히면 연속 정답을 센다.
  Future<void> record(String questionId, {required bool correct}) {
    final e = entries[questionId];
    if (correct) {
      if (e == null) return Future.value();
      e.streak++;
    } else {
      entries[questionId] = (e ?? NoteEntry())
        ..wrong += 1
        ..streak = 0
        ..done = false;
    }
    return _save();
  }

  Future<void> markDone(Iterable<String> questionIds) {
    for (final id in questionIds) {
      entries[id]?.done = true;
    }
    return _save();
  }

  /// 설정 > 오답노트 초기화.
  Future<void> clear() async {
    entries.clear();
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
  }
}
