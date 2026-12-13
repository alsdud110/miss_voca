import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/data/models.dart';
import 'package:miss_voca/data/stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('집계·가장 많이 틀린 유형·저장 후 다시 읽기', () async {
    final s = Stats();
    expect(s.mostConfused, isNull);
    await s.record(Cause.sound, Difficulty.basic, correct: true);
    await s.record(Cause.sound, Difficulty.basic, correct: false);
    await s.record(Cause.spelling, Difficulty.advanced, correct: false);
    await s.record(Cause.spelling, Difficulty.advanced, correct: false);
    expect(s.overall.total, 4);
    expect(s.overall.percent, 25);
    expect(s.mostConfused, Cause.spelling);

    final again = Stats();
    await again.load();
    expect(again.byCause[Cause.sound]!.total, 2);
    expect(again.byDifficulty[Difficulty.advanced]!.wrong, 2);
  });

  test('연속 학습일: 오늘 안 풀었으면 어제까지 센다, 하루 빠지면 끊긴다', () async {
    final s = Stats();
    for (final d in [1, 3, 4, 5]) {
      await s.record(
        Cause.pos,
        Difficulty.basic,
        correct: true,
        at: DateTime(2026, 3, d),
      );
    }
    expect(s.streak(DateTime(2026, 3, 5)), 3);
    expect(s.streak(DateTime(2026, 3, 6)), 3);
    expect(s.streak(DateTime(2026, 3, 7)), 0);
    expect(s.streak(DateTime(2026, 3, 2)), 1); // 2일엔 안 풀어서 1일까지만
  });
}
