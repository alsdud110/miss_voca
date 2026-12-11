import 'package:flutter/material.dart';

/// 방향: 수능 시험지. 아이보리 종이 위 명조 인쇄, 손으로 긋는 빨간펜 하나.
/// 색은 종이(주)·먹(글자)·빨간펜(유일한 강조)만 쓴다 (MASTER_PLAN D18).
abstract final class Palette {
  static const paper = Color(0xFFF8F5EB); // Paper Ivory
  static const sheet = Color(0xFFFFFDF7); // 문제 상자 안쪽. 종이보다 한 톤 밝다
  static const ink = Color(0xFF252525); // Ink Black — paper 대비 14.6:1
  static const redPen = Color(0xFFBD4036); // Red Pen — paper 대비 5.0:1 (AA)
  static const faded = Color(0xFF6B6760); // 흐린 인쇄 — paper 대비 5.2:1 (AA)
  static const rule = Color(0xFFCFC8B6); // 괘선(장식선, 글자에는 쓰지 않는다)
}

/// 간격은 4의 배수만 쓴다.
abstract final class Gap {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

/// 글꼴은 둘. 명조 = 인쇄된 모든 것, 펜 = 채점자가 손으로 쓴 것.
/// 굵기는 400·800 두 단계만 쓴다(번들한 굵기가 그 둘뿐이다).
abstract final class AppText {
  static const serif = 'Myeongjo';
  static const pen = 'Pen';

  static const _ink = TextStyle(
    fontFamily: serif,
    color: Palette.ink,
    height: 1.4,
  );

  /// 문제의 영단어. 화면에서 가장 큰 글자.
  static final hero = _ink.copyWith(
    fontSize: 44,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
  );
  static final headline = _ink.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
  );
  static final title = _ink.copyWith(fontSize: 20, fontWeight: FontWeight.w800);
  static final option = _ink.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w800,
  );
  static final body = _ink.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );
  static final label = _ink.copyWith(fontSize: 14, fontWeight: FontWeight.w800);
  static final caption = _ink.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: Palette.faded,
  );

  /// 빨간펜 손글씨. 채점 표시에만 쓴다.
  static const penMark = TextStyle(
    fontFamily: pen,
    color: Palette.redPen,
    fontSize: 34,
    height: 1.1,
  );
  static const penNote = TextStyle(
    fontFamily: pen,
    color: Palette.redPen,
    fontSize: 26,
    height: 1.1,
  );
}

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: Palette.redPen,
        surface: Palette.paper,
      ).copyWith(
        primary: Palette.ink,
        onPrimary: Palette.paper,
        secondary: Palette.redPen,
        onSurface: Palette.ink,
        surfaceContainerHighest: Palette.sheet,
      );
  const square = RoundedRectangleBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.serif,
    scaffoldBackgroundColor: Palette.paper,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x14252525),
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.paper,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.title,
    ),
    dividerTheme: const DividerThemeData(
      color: Palette.rule,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.ink,
        foregroundColor: Palette.paper,
        minimumSize: const Size.fromHeight(52),
        shape: square,
        textStyle: AppText.label.copyWith(fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ink,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: Palette.ink, width: 1.5),
        shape: square,
        textStyle: AppText.label.copyWith(fontSize: 16),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.paper,
      shape: square,
      showDragHandle: false,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.ink,
      contentTextStyle: AppText.body.copyWith(color: Palette.paper),
      shape: square,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
