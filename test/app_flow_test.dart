import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/app.dart';
import 'package:miss_voca/ui/pen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Future<void> _boot(WidgetTester tester) async {
  final content = loadSample();
  await tester.pumpWidget(MissVocaApp(loader: () async => content));
  await tester.pumpAndSettle();
}

/// 토스트·스낵바·지연 애니메이션 타이머를 모두 흘려보낸다.
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: '미스보카',
      packageName: 'com.missvoca.app',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    );
  });

  testWidgets('답을 고르면 진동: 정답은 가볍게, 오답은 길게', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') haptics.add(c.arguments);
        return null;
      },
    );
    await _boot(tester);
    await tester.tap(find.byKey(const Key('today-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-0')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    final wrong = find.byKey(const Key('trap-note')).evaluate().isNotEmpty;
    expect(haptics, [wrong ? null : 'HapticFeedbackType.lightImpact']);
    await _drain(tester);
  });

  testWidgets('설정에서 진동을 끄면 답을 골라도 진동하지 않고, 다시 열어도 꺼져 있다', (tester) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') haptics.add(c.arguments);
        return null;
      },
    );
    await _boot(tester);
    await tester.tap(find.text('설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('haptics-toggle')));
    await tester.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getBool('haptics'), false);
    await tester.tap(find.text('홈'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('today-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-0')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
    await _drain(tester);
  });

  testWidgets('홈 → 오늘의 5문제 → 채점·해설 → 결과 → 홈', (tester) async {
    final content = loadSample();
    await tester.pumpWidget(MissVocaApp(loader: () async => content));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('예시 데이터로 보고 있어요'), findsOneWidget); // 토스트(1초쯤 뒤 사라진다)
    await tester.pumpAndSettle();
    expect(find.text('헷갈리는 영단어'), findsOneWidget);
    expect(find.text('개발용 예시 데이터 · 검수 전 문제'), findsOneWidget);

    await tester.tap(find.byKey(const Key('today-start')));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      expect(find.text('${i + 1} / 5'), findsOneWidget);
      await tester.tap(find.byKey(const Key('option-0')));
      await tester.pump(const Duration(seconds: 1)); // 빨간펜 채점만, 시트는 안 뜬다
      await tester.pumpAndSettle();
      expect(find.byType(PenMark), findsWidgets);
      // 오답을 고르면(빗금) 그 선택지 해설이 빨간펜으로 함께 적힌다.
      final struck = find.byWidgetPredicate(
        (w) => w is PenMark && w.kind == PenKind.strike,
      );
      expect(
        find.byKey(const Key('trap-note')).evaluate().length,
        struck.evaluate().length,
      );
      expect(find.byKey(const Key('verdict')), findsNothing);
      await tester.tap(find.byKey(const Key('explain')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('verdict')), findsOneWidget);
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('score')), findsOneWidget);
    await tester.tap(find.text('홈으로'));
    await tester.pumpAndSettle();
    expect(find.text('헷갈리는 영단어'), findsOneWidget);
    // 오늘의 5문제를 다 풀면 시작 버튼이 잠긴다. 자유 퀴즈는 열려 있다.
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('today-start')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('free-quiz')))
          .onPressed,
      isNotNull,
    );
    await _drain(tester);
  });

  testWidgets('답을 고르면 하단 바에서 해설 보기·다음', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const Key('free-quiz')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-1')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict')), findsNothing);
    await tester.tap(find.text('해설 보기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('report-error')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('문제 오류 신고'), findsOneWidget);

    // 발음 듣기: 플랫폼 TTS에 영어로 단어를 넘긴다(D21).
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async {
        calls.add(c);
        return 1;
      },
    );
    await tester.tap(find.byTooltip('발음 듣기').last); // 위쪽은 스크롤로 가려져 있다
    await tester.pump();
    expect(calls.where((c) => c.method == 'speak'), hasLength(1));
    expect(
      calls.firstWhere((c) => c.method == 'setLanguage').arguments,
      'en-US',
    );

    // 문제 공유: 미리보기에 문제와 선택지 4개만, 정답 표시는 없다.
    await tester.tap(find.byKey(const Key('share-question')));
    await tester.pumpAndSettle();
    expect(find.text('공유하기'), findsOneWidget);
    expect(find.textContaining(RegExp('^[①②③④]  ')), findsNWidgets(4));
    expect(find.byKey(const Key('verdict')), findsNothing);
    await tester.tap(find.text('정사각형 1:1'));
    await tester.pumpAndSettle();
    expect(find.text('정답은? · 미스보카'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('next-bar')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 6'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('오늘 이미 풀었으면 다시 켜도 시험 시작이 잠겨 있다', (tester) async {
    final n = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'dailyDoneOn': '${n.year}-${n.month}-${n.day}',
    });
    await _boot(tester);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('today-start')))
          .onPressed,
      isNull,
    );
    expect(find.text('오늘 시험 완료'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('풀이 중 나가기는 팝업으로 확인한다', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const Key('today-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('그만두기'));
    await tester.pumpAndSettle();
    expect(find.text('시험을 그만둘까요?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('exit-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('헷갈리는 영단어'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('빈 탭 안내는 화면 정가운데, 설정에 버전·라이선스', (tester) async {
    await _boot(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('오답노트'),
      ),
    );
    await tester.pumpAndSettle();
    final title = tester.getCenter(find.text('오답노트가 비어 있어요'));
    final screen = tester.getSize(find.byType(MaterialApp));
    expect(title.dx, moreOrLessEquals(screen.width / 2, epsilon: 1));
    // 세로는 본문 영역(하단 탭 제외)의 가운데 근처
    expect(
      title.dy,
      inInclusiveRange(screen.height * 0.35, screen.height * 0.5),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('설정'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('개인정보처리방침'), findsOneWidget);
    // 버전은 학습 기록 초기화 아래로 밀려 있다.
    await tester.scrollUntilVisible(find.text('0.0.0-sample'), 200);
    expect(find.text('0.0.0-sample'), findsOneWidget);
    expect(find.text('1.2.3 (4)'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('오픈소스 라이선스'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('설정: 초기화는 팝업에서 확인해야 지운다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'wrongNotes': '{"q_0005_c1":{"w":3,"s":0,"d":false}}',
      'stats': '{"cause":{"spelling":[4,1]},"difficulty":{"basic":[4,1]},"days":["2026-12-16"]}',
    });
    await _boot(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('설정'),
      ),
    );
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();

    // 취소하면 그대로
    await tester.tap(find.byKey(const Key('reset-notes')));
    await tester.pumpAndSettle();
    expect(find.text('오답노트를 초기화할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(prefs.getString('wrongNotes'), isNotNull);

    for (final (key, pref) in const [
      ('reset-notes', 'wrongNotes'),
      ('reset-stats', 'stats'),
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reset-confirm')));
      await tester.pumpAndSettle();
      expect(prefs.getString(pref), isNull);
      await _drain(tester);
    }

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('오답노트'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('오답노트가 비어 있어요'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('오답노트: 틀린 그룹이 보이고 학습 완료하면 빠진다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'wrongNotes':
          '{"q_0005_c1":{"w":3,"s":0,"d":false},'
          '"q_0002_m1":{"w":1,"s":2,"d":false}}',
    });
    await _boot(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('오답노트'),
      ),
    );
    await tester.pumpAndSettle();
    // 많이 틀린 순
    expect(
      tester.getTopLeft(find.text('affect / effect')).dy,
      lessThan(tester.getTopLeft(find.text('considerable / considerate')).dy),
    );
    expect(find.text('3번 틀림'), findsOneWidget);
    expect(find.text('완료 후보'), findsOneWidget); // considerable: 연속 2번 맞힘

    await tester.tap(find.text('affect / effect'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('note-done')));
    await tester.pumpAndSettle();
    expect(find.text('affect / effect'), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getString('wrongNotes'),
      contains('"q_0005_c1":{"w":3,"s":0,"d":true}'),
    );
    await _drain(tester);
  });

  testWidgets('퀴즈를 풀면 오답노트·성적표에 쌓인다', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const Key('free-quiz')));
    await tester.pumpAndSettle();
    var wrong = 0;
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const Key('option-0')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      if (find.byKey(const Key('trap-note')).evaluate().isNotEmpty) wrong++;
      await tester.tap(find.byKey(const Key('next-bar')));
      await tester.pumpAndSettle();
    }
    // 점수 공유: 결과 카드 미리보기(버튼은 하단 고정이라 스크롤 없이 보인다)
    await tester.tap(find.byKey(const Key('share-result')));
    await tester.pumpAndSettle();
    expect(find.text('나도 풀어 보기 · 미스보카'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    if (wrong > 0) {
      // 결과 화면에서 바로 오답노트 탭으로 간다.
      await tester.tap(find.byKey(const Key('to-notes')));
    } else {
      expect(find.byKey(const Key('to-notes')), findsNothing);
      await tester.tap(find.text('홈으로'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('오답노트'),
        ),
      );
    }
    await tester.pumpAndSettle();
    expect(find.text('오답노트'), findsWidgets);
    // 그룹별 틀린 횟수의 합 = 틀린 문제 수
    final total = find
        .textContaining('번 틀림')
        .evaluate()
        .map((e) => int.parse((e.widget as Text).data!.split('번').first))
        .fold(0, (a, b) => a + b);
    expect(total, wrong);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('성적표'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('6문제'), findsOneWidget);
    expect(find.text('${((6 - wrong) * 100 / 6).round()}'), findsOneWidget);
    expect(find.text('1일'), findsOneWidget);
    await _drain(tester);
  });
}
