// 앱 번들 데이터 모델. 구조의 기준은 docs/11_taxonomy_schema.md 5절이다.
// 번들에는 approved 문제만 들어가므로 이력(history)·검수 필드는 모델에 없다.

/// 한국어를 단어(띄어쓰기) 단위로만 줄바꿈하게 한다.
/// Flutter는 한글 음절 사이 어디서나 줄을 바꿔 "부정행/위"처럼 끊기므로,
/// 한글이 낀 글자 사이에 보이지 않는 단어 결합자(U+2060)를 넣는다.
/// 화면 표시용 긴 설명에만 쓴다. 단어 하나가 한 줄보다 길면 Flutter가 알아서 자른다.
String keepWords(String s) => s.replaceAllMapped(
  RegExp(r'(?<=[가-힣])(?=[^\s\u2060])|(?<=[^\s\u2060])(?=[가-힣])'),
  (_) => '\u2060',
);

enum QuestionType {
  meaningChoice('meaning_choice'),
  clozeChoice('cloze_choice');

  const QuestionType(this.code);
  final String code;
  static QuestionType parse(String c) => values.firstWhere(
    (t) => t.code == c,
    orElse: () => throw FormatException('unknown type $c'),
  );
}

enum Difficulty {
  basic('basic', '초급'),
  intermediate('intermediate', '중급'),
  advanced('advanced', '고급');

  const Difficulty(this.code, this.label);
  final String code;
  final String label;
  static Difficulty parse(String c) => values.firstWhere(
    (d) => d.code == c,
    orElse: () => throw FormatException('unknown difficulty $c'),
  );
}

/// 혼동 원인 10종(D34로 prefix·collocation 추가). 앱의 "카테고리"다.
enum Cause {
  spelling('spelling', '철자가 닮은 단어'),
  affix('affix', '끝이 다른 단어'),
  prefix('prefix', '앞이 다른 단어'),
  sound('sound', '소리가 닮은 단어'),
  nuance('nuance', '뜻이 닮은 단어'),
  polarity('polarity', '반대로 아는 단어'),
  konglish('konglish', '콩글리시'),
  polysemy('polysemy', '뜻이 여러 개인 단어'),
  pos('pos', '품사가 헷갈리는 단어'),
  collocation('collocation', '함께 쓰는 말이 헷갈리는 단어');

  const Cause(this.code, this.label);
  final String code;
  final String label;
  static Cause parse(String c) => values.firstWhere(
    (x) => x.code == c,
    orElse: () => throw FormatException('unknown cause $c'),
  );
}

class Sense {
  const Sense({
    required this.id,
    required this.pos,
    required this.ko,
    this.note,
  });
  final String id;
  final String pos;
  final String ko;
  final String? note;

  factory Sense.fromJson(Map<String, dynamic> j) => Sense(
    id: j['id'] as String,
    pos: j['pos'] as String,
    ko: j['ko'] as String,
    note: j['note'] as String?,
  );
}

class Word {
  const Word({
    required this.id,
    required this.lemma,
    required this.senses,
    this.ipaUs,
  });
  final String id;
  final String lemma;
  final List<Sense> senses;
  final String? ipaUs;

  Sense? sense(String senseId) {
    for (final s in senses) {
      if (s.id == senseId) return s;
    }
    return null;
  }

  factory Word.fromJson(Map<String, dynamic> j) => Word(
    id: j['id'] as String,
    lemma: j['lemma'] as String,
    senses: [
      for (final s in j['senses'] as List)
        Sense.fromJson(s as Map<String, dynamic>),
    ],
    ipaUs: (j['ipa'] as Map<String, dynamic>?)?['us'] as String?,
  );
}

class Comparison {
  const Comparison({required this.member, required this.point});
  final String member; // 단어ID#뜻ID
  final String point;

  factory Comparison.fromJson(Map<String, dynamic> j) => Comparison(
    member: j['member'] as String,
    point: keepWords(j['point'] as String),
  );
}

class Group {
  const Group({
    required this.id,
    required this.title,
    required this.members,
    required this.primaryCause,
    required this.difficulty,
    required this.confusionReason,
    required this.comparison,
  });
  final String id;
  final String title;
  final List<String> members;
  final Cause primaryCause;
  final Difficulty difficulty;
  final String confusionReason;
  final List<Comparison> comparison;

  factory Group.fromJson(Map<String, dynamic> j) => Group(
    id: j['id'] as String,
    title: j['title'] as String,
    members: [for (final m in j['members'] as List) m as String],
    primaryCause: Cause.parse(j['primaryCause'] as String),
    difficulty: Difficulty.parse(j['difficulty'] as String),
    confusionReason: keepWords(j['confusionReason'] as String),
    comparison: [
      for (final c in j['comparison'] as List)
        Comparison.fromJson(c as Map<String, dynamic>),
    ],
  );
}

class Option {
  const Option({
    required this.id,
    required this.text,
    required this.isAnswer,
    required this.rationale,
  });
  final String id; // a~d. 풀이 기록에는 화면 번호가 아니라 이 ID를 저장한다.
  final String text;
  final bool isAnswer;
  final String rationale;

  factory Option.fromJson(Map<String, dynamic> j) => Option(
    id: j['id'] as String,
    text: j['text'] as String,
    isAnswer: j['isAnswer'] as bool,
    rationale: keepWords(j['rationale'] as String),
  );
}

class Sentence {
  const Sentence({required this.en, required this.ko});
  final String en;
  final String ko;

  static Sentence? maybe(Object? j) {
    if (j is! Map<String, dynamic>) return null;
    return Sentence(en: j['en'] as String, ko: keepWords(j['ko'] as String));
  }
}

class Question {
  const Question({
    required this.id,
    required this.groupId,
    required this.type,
    required this.target,
    required this.options,
    required this.explanation,
    required this.difficulty,
    this.context,
    this.stem,
    this.example,
  });
  final String id;
  final String groupId;
  final QuestionType type;
  final String target; // 단어ID#뜻ID
  final String? context; // 뜻 고르기의 문맥 문장
  final Sentence? stem; // 빈칸형 문장. en에 ____가 한 번 나온다
  final List<Option> options; // 데이터 순서 그대로. 화면 순서는 출제 때 섞는다(D12)
  final String explanation;
  final Sentence? example;
  final Difficulty difficulty;

  String get targetWordId => target.split('#').first;
  Option get answer => options.firstWhere((o) => o.isAnswer);

  factory Question.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    return Question(
      id: id,
      // 스키마에 groupId 필드는 없다. ID 규칙(q_0012_m1 → g_0012)에서 얻는다.
      groupId: 'g_${id.split('_')[1]}',
      type: QuestionType.parse(j['type'] as String),
      target: j['target'] as String,
      context: j['context'] as String?,
      stem: Sentence.maybe(j['stem']),
      options: [
        for (final o in j['options'] as List)
          Option.fromJson(o as Map<String, dynamic>),
      ],
      explanation: keepWords(j['explanation'] as String),
      example: Sentence.maybe(j['example']),
      difficulty: Difficulty.parse(j['difficulty'] as String),
    );
  }
}

class Manifest {
  const Manifest({
    required this.schemaVersion,
    required this.dataVersion,
    this.sample = false,
  });
  final int schemaVersion;
  final String dataVersion;

  /// 개발용 예시 데이터. 출시 번들에서는 반드시 false다.
  final bool sample;

  factory Manifest.fromJson(Map<String, dynamic> j) => Manifest(
    schemaVersion: j['schemaVersion'] as int,
    dataVersion: j['dataVersion'] as String,
    sample: j['sample'] as bool? ?? false,
  );
}
