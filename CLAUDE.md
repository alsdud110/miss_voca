# MissVoca (미스보카) — 헷갈리는 영단어

사용자가 이미 안다고 착각하는 영단어를 찾아내는 4지선다 퀴즈 앱. Flutter(iOS/Android), 서버·가입 없음, 오프라인.

## 먼저 읽을 것
- `docs/MASTER_PLAN.md` — **모든 결정의 기준.** 다른 문서·코드와 충돌하면 이 문서가 이긴다. 결정이 바뀌면 5절(의사결정)을 먼저 고친다.
- `docs/02_mvp_scope.md` — 화면 구조, 기능 정의, 출제 규칙, 기술 선택
- `docs/11_taxonomy_schema.md` — 데이터 스키마(단어·그룹·문제), ID 규칙, 상태, 구조 검증 규칙
- 콘텐츠 작업 전에는 `docs/12_content_pipeline.md`, `docs/13_content_review_guideline.md`

## 명령
```
flutter analyze        # 0 issues 유지
flutter test           # 전부 통과 유지
dart format lib test
```

## 구조
```
lib/
  main.dart, app.dart        앱 진입, 콘텐츠 로딩(_Boot), 하단 탭 4개(HomeShell)
  theme/tokens.dart          Palette(종이·먹·빨간펜, D18), Gap(4의 배수), buildTheme()
  data/models.dart           Word/Sense/Group/Question/Option/Manifest + enum(Cause 8종, QuestionType, Difficulty)
  data/content.dart          assets/data/*.json 로딩
  quiz/deck.dart             출제: 선택지 섞기, 오늘의 5문제(StableRng+stableHash), 조건별 무작위
  ui/paper.dart              시험지 머리말(ExamHeader), 이중 괘선, ①②③④
  ui/home_screen.dart        홈: 오늘의 5문제, 자유 퀴즈, 난이도별, 헷갈리는 이유별
  ui/quiz_screen.dart        문제 화면 + 해설 시트(다음 버튼은 시트 하단 고정)
  ui/result_screen.dart      점수, 틀린 문제
assets/data/                 앱 번들 데이터 (manifest/words/groups/questions.json)
test/                        content(번들 구조), deck(출제 규칙·골든·분포), app_flow(위젯 흐름)
```

## 지켜야 할 규칙
- **선택지 순서는 데이터에 저장하지 않는다.** 출제 때 섞는다(D12). 풀이 기록에는 화면 번호가 아니라 선택지 ID(a~d)를 저장한다.
- **오늘의 5문제는 모든 기기에서 같아야 한다.** `dart:math Random(seed)`나 `String.hashCode`를 쓰지 않는다. `StableRng`(mulberry32)·`stableHash`(FNV-1a)만 쓴다. `deck_test`의 골든 값이 깨지면 알고리즘이 바뀐 것이다.
- 문제의 그룹 ID는 별도 필드 없이 문제 ID에서 얻는다(`q_0012_m1` → `g_0012`).
- **문제·그룹·단어 ID는 한 번 배포되면 바꾸거나 재사용하지 않는다.**
- 앱 번들에는 사람이 승인한(`approved`) 문제만 들어간다. 이력·검수 필드는 번들에 넣지 않는다.
- 한국어 뜻·해설·예문은 직접 쓴다. 상용 사전 문구를 옮기지 않는다(D13, D15).
- 광고는 결과 화면에서만. 풀이·해설 도중 금지.
- 패키지를 추가하면 이유를 MASTER_PLAN 의사결정 표에 남긴다.

## 현재 상태 (2026-12-11, 뼈대)
- 동작: 홈 → 오늘의 5문제/자유 퀴즈/난이도별/이유별 → 문제 → 해설 시트 → 결과 → 홈. 오답노트·성적표·설정 탭은 자리만 있다.
- **`assets/data`는 개발용 예시 데이터다**(5그룹·6문제, `manifest.sample: true`, 홈에 빨간 안내 표시). 검수를 거치지 않았다. PART 1의 내보내기 스크립트가 만든 승인본으로 교체해야 하며, 출시 번들에서 `sample`은 반드시 false다.
- 상태 관리는 아직 setState. Riverpod 도입은 PART 3 착수 때 확정(문서 02 7절).
- 앱 ID: `com.missvoca.app` (Android applicationId·namespace, iOS bundle id). 표시 이름 "미스보카".
- 디자인(1차): 수능 시험지 방향. 글꼴 나눔명조·나눔손글씨 펜(D22). 빨간펜 채점(`ui/pen.dart`), OMR 답안 줄(`ui/paper.dart`).
- 모션은 `ui/motion.dart`만 쓴다: 스낵바 showAppSnack, 토스트 showAppToast, 팝업 showAppPopup, 바텀시트 showAppSheet, SpringPop, LinearSpinner. 기본 SnackBar·showDialog·showModalBottomSheet·CircularProgressIndicator를 직접 쓰지 않는다.
- 텍스트 애니메이션은 `ui/text_anim.dart`(10종). 한 화면에 2개 안팎. 빈 화면은 `EmptyState`(정가운데).
- 아이콘·다크 모드 없음(PART 2).

## 다음에 할 일 (코드의 TODO(PART n) 참조)
- PART 1: `tool/`에 Dart 검증 스크립트(V01~)·내보내기 스크립트, HTML 검수 도구
- PART 2: 색 대비 측정, 다크 모드, 빨간펜 채점 애니메이션, 아이콘
- PART 3: TTS(flutter_tts), 문제 공유·오류 신고, Riverpod 여부
- PART 4: SQLite 풀이 기록, 오답노트, 성적표
- PART 6: AdMob, 광고 제거 인앱결제, 출처 고지, 개인정보처리방침

## 작업 방식
- git commit/push는 조직 정책으로 막혀 있다. 사용자에게 `!` 명령을 안내한다.
- 비밀정보(광고 ID 키, 서명 키 등)는 코드·저장소에 넣지 않는다.

## 콘텐츠 작업 (PART 1)
- 원본: `content/words.json`, `content/groups/g_XXXX.json`(그룹+문제+이력), `content/candidates.jsonl`(후보 75개). 앱 번들(`assets/data`)과 분리돼 있다.
- 구조 검증: `dart run tool/validate.dart` (V01~V16). `--mark`는 오류 없는 drafted 문제를 struct_passed로 올리고 이력에 남긴다. 규칙별 검출 테스트는 `test/validate_test.dart`.
- **D23: Codex 교차 검수는 보류.** 흐름은 Claude 생성 → 구조 검증 → 사람 전수 검수 → 승인 → 내보내기.
- 현재(2026-12-11): 527그룹·1054문제 struct_passed(시범 22문제 + 대량 생성 16배치, gen-v1, 지침 content/GENERATION_BRIEF.md). Claude 자체 검수(round2) 반영 → 1048문제 struct_passed(105 수정, 6 탈락). 사람 검수 전. 결과 content/review/round2/claude/SUMMARY.md. 복수 정답 기준은 D24. 출처 확인(2단계, `history.sources`)과 사람 검수가 남았다. 다음 할 일은 HTML 검수 도구(D19)와 내보내기 스크립트.
- Claude는 자기 문제를 승인하지 않는다. 사람이 수정을 지시할 때만 고치고 `rev`를 올린다.

## 다음 세션 인계 (2026-12-11)
- 사용자가 `content/review/round3_gpt_2차검수.txt`(1048문제, 지시문 포함)를 GPT에 맡겼다. 결과(문제 있는 문항만 한 줄 JSON: `{"id","fail","notes","fix"}` + 마지막 줄 `{"checked","reported"}`)를 새 세션에 붙여 준다.
- 처리 방법: `checked`가 1048보다 적으면 빠진 범위를 알린다. 지적을 문제별로 정리하고, 근거가 맞으면 고친다(rev+1, status drafted, `revisions`에 "GPT 2차 검수 반영", `reviews`에 `{"by":"gpt","kind":"external_open","rev":검수 rev,"at":날짜,"notes":...}`). 정답이 하나로 안 갈리면 탈락(rejected, 지우지 않음). 근거 없는 지적은 반영하지 않고 이유를 남긴다. 끝나면 `dart run tool/validate.dart --mark`, `flutter test`.
- 자체 검수 보고서: `content/review/round2/claude/` (SUMMARY.md, review_01~11.md). 생성·검수 지침: `content/GENERATION_BRIEF.md`, `content/REVIEW_BRIEF.md`.
- 그 뒤 할 일: 사람 승인 방식 결정(샘플 검수 후 일괄 승인 등) → 내보내기 스크립트(승인 문제만 `assets/data`로).
