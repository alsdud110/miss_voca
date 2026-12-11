import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'models.dart';

/// 앱 번들(assets/data)에서 읽은 읽기 전용 콘텐츠.
class Content {
  Content({
    required this.manifest,
    required List<Word> words,
    required List<Group> groups,
    required this.questions,
  }) : words = {for (final w in words) w.id: w},
       groups = {for (final g in groups) g.id: g};

  final Manifest manifest;
  final Map<String, Word> words;
  final Map<String, Group> groups;
  final List<Question> questions;

  Word? wordOf(String memberRef) => words[memberRef.split('#').first];
  Group groupOf(Question q) => groups[q.groupId]!;

  static Future<Content> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<dynamic> read(String name) async =>
        jsonDecode(await b.loadString('assets/data/$name'));
    final results = await Future.wait([
      read('manifest.json'),
      read('words.json'),
      read('groups.json'),
      read('questions.json'),
    ]);
    return Content.fromJson(
      manifest: results[0] as Map<String, dynamic>,
      words: results[1] as List,
      groups: results[2] as List,
      questions: results[3] as List,
    );
  }

  factory Content.fromJson({
    required Map<String, dynamic> manifest,
    required List words,
    required List groups,
    required List questions,
  }) => Content(
    manifest: Manifest.fromJson(manifest),
    words: [for (final w in words) Word.fromJson(w as Map<String, dynamic>)],
    groups: [for (final g in groups) Group.fromJson(g as Map<String, dynamic>)],
    questions: [
      for (final q in questions) Question.fromJson(q as Map<String, dynamic>),
    ],
  );
}
