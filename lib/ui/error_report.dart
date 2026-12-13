import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../data/models.dart';
import 'motion.dart';

// 다른 앱(하루살이·World Mystery) 개인정보처리방침과 같은 문의처.
const supportEmail = 'alsdudlove010@gmail.com';

/// 문제 오류 신고 메일(문서 02 3.8절). 본문에 문제 ID·데이터 버전·앱 버전을 채운다.
Uri errorReportUri(Question q, Group g, String dataVersion, String appVersion) {
  // queryParameters는 공백을 +로 바꿔 메일 앱에 +가 그대로 보이므로 직접 인코딩한다.
  String enc(String s) => Uri.encodeComponent(s);
  final body =
      '어떤 점이 틀렸는지 적어 주세요.\n\n\n\n'
      '---\n'
      '문제 ID: ${q.id}\n'
      '단어: ${g.title}\n'
      '데이터 버전: $dataVersion\n'
      '앱 버전: $appVersion';
  return Uri.parse(
    'mailto:$supportEmail?subject=${enc('[미스보카 오류 신고] ${q.id}')}&body=${enc(body)}',
  );
}

Future<void> reportError(
  BuildContext context,
  Content content,
  Question q,
) async {
  final info = await PackageInfo.fromPlatform();
  final uri = errorReportUri(
    q,
    content.groupOf(q),
    content.manifest.dataVersion,
    '${info.version} (${info.buildNumber})',
  );
  final opened = await launchUrl(uri).catchError((_) => false);
  if (!opened && context.mounted) {
    showAppSnack(context, '메일 앱을 열 수 없어요. $supportEmail 로 보내 주세요');
  }
}
