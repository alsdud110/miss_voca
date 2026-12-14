import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/app.dart';
import 'package:miss_voca/data/models.dart';
import 'package:miss_voca/quiz/deck.dart';
import 'package:miss_voca/theme/tokens.dart';
import 'package:miss_voca/ui/quiz_screen.dart';
import 'package:miss_voca/ui/share_screen.dart';
import 'package:miss_voca/ui/wrong_notes_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// 좁은 화면(320pt)·큰 글씨(1.3배)에서 글자가 잘리거나 넘치는 곳이 없는지 본다.
/// 실제 문제 중 글이 가장 긴 것들로 퀴즈·해설·결과·공유 화면을 돈다.
void main() {
  final content = loadBundled();
  int len(Question q) => [
    q.context ?? '',
    q.stem?.en ?? '',
    q.explanation,
    q.example?.en ?? '',
    q.example?.ko ?? '',
    for (final o in q.options) '${o.text}${o.rationale}',
    content.groupOf(q).confusionReason,
    for (final c in content.groupOf(q).comparison) c.point,
  ].join().length;
  int optLen(Question q) =>
      q.options.map((o) => o.text.length).reduce((a, b) => a > b ? a : b);
  final longest = [...content.questions]
    ..sort((a, b) => len(b).compareTo(len(a)));
  final longOptions = [...content.questions]
    ..sort((a, b) => optLen(b).compareTo(optLen(a)));
  final picked = {...longest.take(12), ...longOptions.take(8)}.toList();

  late List<String> errors;
  late void Function(FlutterErrorDetails)? original;
  void collect() {
    errors = [];
    original = FlutterError.onError;
    FlutterError.onError = (d) {
      final where =
          RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch(d.toString())?.group(0) ??
          '?';
      errors.add('${d.exceptionAsString().split('\n').first} @ $where');
    };
  }

  void report() {
    FlutterError.onError = original;
    expect(errors.toSet(), isEmpty);
  }

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: '미스보카',
      packageName: 'com.missvoca.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  for (final (w, scale) in const [(320.0, 1.0), (320.0, 1.3), (390.0, 1.3)]) {
    void setScreen(WidgetTester t) {
      collect();
      t.view.physicalSize = Size(w, w * 2);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    }

    testWidgets('탭 화면 ${w.toInt()}pt ×$scale', (t) async {
      setScreen(t);
      try {
        SharedPreferences.setMockInitialValues({
          'wrongNotes': jsonEncode({
            for (final q in longest.take(6))
              q.id: {'w': 12, 's': 2, 'd': false},
          }),
          'stats': jsonEncode({
            'cause': {
              for (final c in Cause.values) c.name: [1234, 987],
            },
            'difficulty': {
              for (final d in Difficulty.values) d.name: [3291, 2632],
            },
            'days': [dayKey(DateTime.now())],
          }),
        });
        await t.pumpWidget(MissVocaApp(loader: () async => content));
        await t.pumpAndSettle(const Duration(milliseconds: 100));
        await t.drag(find.byType(ListView).first, const Offset(0, -3000));
        await t.pumpAndSettle();
        for (final tab in ['오답노트', '성적표', '설정']) {
          await t.tap(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.text(tab),
            ),
          );
          await t.pumpAndSettle();
          if (tab == '오답노트') {
            await t.tap(
              find
                  .descendant(
                    of: find.byType(WrongNotesScreen),
                    matching: find.byType(InkWell),
                  )
                  .first,
            );
            await t.pumpAndSettle();
            await t.tapAt(const Offset(10, 10));
            await t.pumpAndSettle();
          }
          if (tab == '성적표') {
            await t.drag(find.byType(ListView).last, const Offset(0, -3000));
            await t.pumpAndSettle();
          }
        }
        await t.pump(const Duration(seconds: 3));
      } finally {
        FlutterError.onError = original;
        for (final e in errors.toSet()) {
          // ignore: avoid_print
          print('OVERFLOW $e');
        }
      }
      report();
    });

    testWidgets('퀴즈·해설·결과·공유 ${w.toInt()}pt ×$scale', (t) async {
      setScreen(t);
      try {
        SharedPreferences.setMockInitialValues({});
        final deck = [for (final q in picked) Deck.deal(q)];
        await t.pumpWidget(
          MaterialApp(
            theme: buildTheme(),
            home: QuizScreen(content: content, title: '오늘의 5문제', deck: deck),
          ),
        );
        await t.pumpAndSettle();
        for (final d in deck) {
          final wrong = d.options.indexWhere((o) => !o.isAnswer);
          await t.ensureVisible(find.byKey(Key('option-$wrong')));
          await t.pumpAndSettle();
          await t.tap(find.byKey(Key('option-$wrong')));
          await t.pumpAndSettle();
          await t.tap(find.byKey(const Key('explain')));
          await t.pumpAndSettle();
          await t.drag(find.byType(Scrollable).last, const Offset(0, -3000));
          await t.pumpAndSettle();
          await t.tapAt(const Offset(10, 10));
          await t.pumpAndSettle();
          await t.tap(find.byKey(const Key('next-bar')));
          await t.pumpAndSettle();
        }
        await t.drag(find.byType(ListView).first, const Offset(0, -6000));
        await t.pumpAndSettle();
        for (final d in deck.take(6)) {
          await t.pumpWidget(
            MaterialApp(
              key: UniqueKey(), // 앞 화면의 내비게이터를 버리고 새로 띄운다
              theme: buildTheme(),
              home: ShareQuestionScreen(content: content, dealt: d),
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.text('정사각형 1:1'));
          await t.pumpAndSettle();
        }
        await t.pump(const Duration(seconds: 3));
      } finally {
        FlutterError.onError = original;
        for (final e in errors.toSet()) {
          // ignore: avoid_print
          print('OVERFLOW $e');
        }
      }
      report();
    });
  }
}
