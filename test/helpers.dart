import 'dart:convert';
import 'dart:io';

import 'package:miss_voca/data/content.dart';

/// 테스트는 실제 번들 파일(assets/data)을 그대로 읽는다.
Content loadBundled() {
  dynamic read(String name) =>
      jsonDecode(File('assets/data/$name').readAsStringSync());
  return Content.fromJson(
    manifest: read('manifest.json') as Map<String, dynamic>,
    words: read('words.json') as List,
    groups: read('groups.json') as List,
    questions: read('questions.json') as List,
  );
}
