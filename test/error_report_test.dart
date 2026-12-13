import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/ui/error_report.dart';

import 'helpers.dart';

void main() {
  test('오류 신고 메일에 문제 ID·데이터 버전·앱 버전이 들어간다', () {
    final c = loadSample();
    final q = c.questions.first;
    final uri = errorReportUri(q, c.groupOf(q), '0.1.0', '1.0.0 (1)');
    expect(uri.scheme, 'mailto');
    expect(uri.path, supportEmail);
    final params = uri.queryParameters;
    expect(params['subject'], '[미스보카 오류 신고] ${q.id}');
    expect(params['body'], contains('문제 ID: ${q.id}'));
    expect(params['body'], contains('데이터 버전: 0.1.0'));
    expect(params['body'], contains('앱 버전: 1.0.0 (1)'));
    expect(uri.toString(), isNot(contains('+'))); // 공백이 +로 보이면 안 된다
  });
}
