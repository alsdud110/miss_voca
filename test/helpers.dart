import 'dart:convert';
import 'dart:io';

import 'package:miss_voca/data/content.dart';

/// 실제 번들 파일(assets/data)을 그대로 읽는다.
Content loadBundled() => _load('assets/data');

/// 화면 흐름 테스트용 고정 예시 데이터(6문제, sample: true).
Content loadSample() => _load('test/fixtures/sample');

Content _load(String dir) {
  dynamic read(String name) =>
      jsonDecode(File('$dir/$name').readAsStringSync());
  return Content.fromJson(
    manifest: read('manifest.json') as Map<String, dynamic>,
    words: read('words.json') as List,
    groups: read('groups.json') as List,
    questions: read('questions.json') as List,
  );
}
