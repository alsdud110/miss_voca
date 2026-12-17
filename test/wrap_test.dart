import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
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

/// 줄바꿈 점검: 작은 화면·큰 글자에서 한국어가 단어 중간("영/단어")에서
/// 끊기거나, 짧은 이름표·버튼 글자가 두 줄로 넘어가는 곳이 없는지 본다.
/// (overflow_test는 넘침만 본다. 이 테스트는 넘치지 않아도 보기 흉한 줄바꿈을 잡는다.)
final _space = RegExp(r'[\s\u2060]');
final _word = RegExp(r'[가-힣A-Za-z0-9]');
final _closing = RegExp(r'''[.,?!)%"'’”]''');

/// 화면에 그려진 모든 문단에서 나쁜 줄바꿈을 찾는다.
List<String> findBadWraps(WidgetTester t, String where) {
  final bad = <String>[];
  for (final r in t.allRenderObjects) {
    if (r is! RenderParagraph || !r.hasSize) continue;
    final text = r.text.toPlainText();
    // RenderParagraph와 같은 조건으로 다시 배치해 줄 정보를 얻는다.
    final p = TextPainter(
      text: r.text,
      textAlign: r.textAlign,
      textDirection: r.textDirection,
      textScaler: r.textScaler,
      maxLines: r.maxLines,
      ellipsis: r.overflow == TextOverflow.ellipsis ? '…' : null,
      locale: r.locale,
      strutStyle: r.strutStyle,
      textWidthBasis: r.textWidthBasis,
      textHeightBehavior: r.textHeightBehavior,
    )..layout(maxWidth: r.constraints.maxWidth);
    final lines = p.computeLineMetrics().length;
    if (lines < 2) continue;
    if (const bool.fromEnvironment('WRAP_DEBUG')) {
      final c = r.debugCreator;
      final chain = c is DebugCreator ? c.element.debugGetCreatorChain(8) : '?';
      final s = text.replaceAll('\u2060', '');
      // ignore: avoid_print
      print(
        'WRAP ${r.constraints.maxWidth} "${s.length > 30 ? s.substring(0, 30) : s}" <= $chain',
      );
    }
    // 단어(한글·영문·숫자) 중간에서, 또는 닫는 문장부호 앞에서 끊긴 줄.
    // 띄어쓰기나 "/"·"-" 뒤에서 바뀌는 줄은 정상이다.
    var offset = 0;
    while (offset < text.length) {
      final end = p.getLineBoundary(TextPosition(offset: offset)).end;
      if (end <= offset) break;
      if (end < text.length) {
        final a = text[end - 1], b = text[end];
        if (_word.hasMatch(a) && (_word.hasMatch(b) || _closing.hasMatch(b))) {
          final from = (end - 8).clamp(0, text.length);
          final to = (end + 8).clamp(0, text.length);
          final cut = '${text.substring(from, end)}/${text.substring(end, to)}'
              .replaceAll('\u2060', '')
              .replaceAll('\n', ' ');
          bad.add('[$where] 단어 중간 줄바꿈: "…$cut…"');
        }
      }
      offset = end;
      while (offset < text.length && _space.hasMatch(text[offset])) {
        offset++;
      }
    }
  }
  return bad;
}

void main() {
  final content = loadBundled();
  int len(Question q) => [
    q.context ?? '',
    q.stem?.en ?? '',
    q.explanation,
    for (final o in q.options) '${o.text}${o.rationale}',
    content.groupOf(q).confusionReason,
  ].join().length;
  int optLen(Question q) =>
      q.options.map((o) => o.text.length).reduce((a, b) => a > b ? a : b);
  final longest = [...content.questions]
    ..sort((a, b) => len(b).compareTo(len(a)));
  final longOptions = [...content.questions]
    ..sort((a, b) => optLen(b).compareTo(optLen(a)));
  final picked = {...longest.take(6), ...longOptions.take(6)}.toList();

  // 테스트 기본 글꼴은 모든 글자가 같은 폭의 사각형이라 실제보다 넓게 잡힌다.
  // 앱 글꼴을 실제로 올려 기기와 같은 폭으로 잰다.
  setUpAll(() async {
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = File(f).readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }

    await load('Myeongjo', [
      'assets/fonts/NanumMyeongjo-Regular.ttf',
      'assets/fonts/NanumMyeongjo-ExtraBold.ttf',
    ]);
    await load('Pen', ['assets/fonts/NanumPenScript-Regular.ttf']);
  });

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: '미스보카',
      packageName: 'com.missvoca.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  // 앱 전체 흐름은 기기 글자 크기 2배(앱이 1.3배로 줄인다), 화면 단독은 1.3배로 본다.
  for (final w in const [320.0, 360.0, 390.0]) {
    void setScreen(WidgetTester t, double scale) {
      // 세로를 길게 잡아 목록 끝까지 한 번에 그린다.
      t.view.physicalSize = Size(w, 4000);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    }

    testWidgets('탭 화면 줄바꿈 ${w.toInt()}pt', (t) async {
      setScreen(t, 2.0);
      final bad = <String>[];
      SharedPreferences.setMockInitialValues({
        'wrongNotes': jsonEncode({
          for (final q in longest.take(6)) q.id: {'w': 12, 's': 2, 'd': false},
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
      await t.pump(const Duration(seconds: 3));
      bad.addAll(findBadWraps(t, '홈'));
      for (final tab in ['오답노트', '성적표', '설정']) {
        await t.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await t.pumpAndSettle();
        await t.pump(const Duration(seconds: 3));
        bad.addAll(findBadWraps(t, tab));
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
          bad.addAll(findBadWraps(t, '오답노트 시트'));
          await t.tapAt(const Offset(10, 10));
          await t.pumpAndSettle();
        }
      }
      expect(bad.toSet().toList(), isEmpty);
    });

    testWidgets('퀴즈·해설·결과·공유 줄바꿈 ${w.toInt()}pt', (t) async {
      setScreen(t, 1.3);
      final bad = <String>[];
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
        bad.addAll(findBadWraps(t, '문제 ${d.question.id}'));
        final wrong = d.options.indexWhere((o) => !o.isAnswer);
        await t.ensureVisible(find.byKey(Key('option-$wrong')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(Key('option-$wrong')));
        await t.pumpAndSettle();
        bad.addAll(findBadWraps(t, '채점 ${d.question.id}'));
        await t.tap(find.byKey(const Key('explain')));
        await t.pumpAndSettle();
        bad.addAll(findBadWraps(t, '해설 ${d.question.id}'));
        await t.tapAt(const Offset(10, 10));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('next-bar')));
        await t.pumpAndSettle();
      }
      await t.pump(const Duration(seconds: 3));
      bad.addAll(findBadWraps(t, '결과'));
      for (final d in deck.take(3)) {
        await t.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            theme: buildTheme(),
            home: ShareQuestionScreen(content: content, dealt: d),
          ),
        );
        await t.pumpAndSettle();
        bad.addAll(findBadWraps(t, '공유 9:16'));
        await t.tap(find.text('정사각형 1:1'));
        await t.pumpAndSettle();
        bad.addAll(findBadWraps(t, '공유 1:1'));
      }
      expect(bad.toSet().toList(), isEmpty);
    });
  }
}
