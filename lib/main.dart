import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ads/ads.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 광고 초기화가 실패해도 앱은 뜬다.
  Ads.init().catchError((Object e) => debugPrint('ads init failed: $e'));
  // 번들 글꼴의 OFL 원문을 설정 > 오픈소스 라이선스에 함께 보여 준다(D22).
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in const [
      ('나눔명조', 'OFL-NanumMyeongjo.txt'),
      ('나눔손글씨 펜', 'OFL-NanumPenScript.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$file'));
    }
  });
  runApp(const MissVocaApp());
}
