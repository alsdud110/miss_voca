import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/app.dart';
import 'package:miss_voca/ui/pen.dart';

import 'helpers.dart';

Future<void> _boot(WidgetTester tester) async {
  final content = loadBundled();
  await tester.pumpWidget(MissVocaApp(loader: () async => content));
  await tester.pumpAndSettle();
}

/// 토스트·스낵바·지연 애니메이션 타이머를 모두 흘려보낸다.
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('홈 → 오늘의 5문제 → 채점·해설 → 결과 → 홈', (tester) async {
    final content = loadBundled();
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
      await tester.pump(const Duration(seconds: 1)); // 빨간펜 → 해설 시트
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('verdict')), findsOneWidget);
      expect(find.byType(PenMark), findsWidgets);
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('score')), findsOneWidget);
    await tester.tap(find.text('홈으로'));
    await tester.pumpAndSettle();
    expect(find.text('헷갈리는 영단어'), findsOneWidget);
    await _drain(tester);
  });

  testWidgets('시트를 닫으면 하단 바에서 해설 다시 보기·다음', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const Key('free-quiz')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-1')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 40)); // 시트 바깥(어두운 배경)
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict')), findsNothing);
    await tester.tap(find.text('해설 다시 보기'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('verdict')), findsOneWidget);
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('next-bar')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 6'), findsOneWidget);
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

  testWidgets('빈 탭 안내는 화면 정가운데', (tester) async {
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
    expect(find.textContaining('데이터 버전 0.0.0-sample'), findsOneWidget);
    await _drain(tester);
  });
}
