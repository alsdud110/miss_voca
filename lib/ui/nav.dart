import 'package:flutter/foundation.dart';

/// 하단 탭 번호(0 홈, 1 오답노트, 2 성적표, 3 설정).
/// 결과 화면은 HomeShell 위에 쌓인 별도 화면이라, 탭을 바꾸려면 이 값을 바꾸고 첫 화면까지 닫는다.
final homeTab = ValueNotifier<int>(0);
