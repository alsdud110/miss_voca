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
  ui/fit_text.dart           FitWordsText(단어 중간 줄바꿈 금지, 긴 단어는 글자 축소)·LabelValueRow(이름·값 한 줄, 안 들어가면 값을 아래 줄로)
  ui/home_screen.dart        홈: 오늘의 5문제, 자유 퀴즈, 난이도별, 헷갈리는 이유별
  ui/quiz_screen.dart        문제 화면(답 고르면 채점 + 하단 바 해설 보기·다음, D25) + 해설 시트
  ui/result_screen.dart      점수, 틀린 문제
  ui/wrong_notes_screen.dart 오답노트 탭(그룹별·많이 틀린 순, 학습 완료·다시 풀기)
  data/wrong_notes.dart      오답 기록(shared_preferences JSON, D28)
  data/stats.dart            성적 합계·연속 학습일(shared_preferences, D29)
  ui/report_screen.dart      성적표 탭
  ui/error_report.dart       문제 오류 신고 메일(D30)
  ads/ads.dart               광고(D33·D36): 배너 AdBanner(결과 화면 아래·문제 화면 맨 위), 2번에 1번 전면 광고(D37). release만 실제 ID
  ui/share_screen.dart       공유 이미지(문제 카드·점수 카드, 9:16·1:1, share_plus, D32) + 설치 링크 글(installLink → docs/get/, D38)
  ui/nav.dart                하단 탭 번호 homeTab(결과 화면 → 오답노트로 이동)
  ui/speech.dart             발음 듣기(flutter_tts, D31) SpeakButton
  ui/settings_screen.dart    설정 탭: 문의, 개인정보처리방침, 오픈소스 라이선스, 오답노트·성적표 초기화(팝업 확인), 출처, 버전
assets/data/                 앱 번들 데이터 (manifest/words/groups/questions.json). `dart run tool/export.dart`로 생성
test/                        content(번들 구조), deck(출제 규칙·골든·분포), app_flow(위젯 흐름, test/fixtures/sample 예시 6문제로 돈다)
```

## 지켜야 할 규칙
- 화면에 보이는 긴 한국어 설명(해설·혼동 이유·선택지 해설·비교 포인트·예문 번역)은 `keepWords()`(models.dart)로 단어 단위 줄바꿈을 한다. 모델 파싱 때 적용돼 있다.
- 기기 글자 크기는 1.3배까지만 따른다(app.dart). 좁은 칸의 짧은 글(선택지·단어·이름표)은 `FitWordsText`, 이름+값 줄은 `LabelValueRow`를 쓴다. `test/wrap_test.dart`가 320~390pt·큰 글자에서 단어 중간 줄바꿈을 잡는다(앱 글꼴을 실제로 올려 잰다).
- **선택지 순서는 데이터에 저장하지 않는다.** 출제 때 섞는다(D12). 풀이 기록에는 화면 번호가 아니라 선택지 ID(a~d)를 저장한다.
- **오늘의 5문제는 모든 기기에서 같아야 한다.** `dart:math Random(seed)`나 `String.hashCode`를 쓰지 않는다. `StableRng`(mulberry32)·`stableHash`(FNV-1a)만 쓴다. `deck_test`의 골든 값이 깨지면 알고리즘이 바뀐 것이다.
- 문제의 그룹 ID는 별도 필드 없이 문제 ID에서 얻는다(`q_0012_m1` → `g_0012`).
- **문제·그룹·단어 ID는 한 번 배포되면 바꾸거나 재사용하지 않는다.**
- 앱 번들에는 구조 검증을 통과한(`struct_passed`) 문제만 들어간다(D26, 사람 승인 단계 없음). `drafted`·`rejected`는 넣지 않는다. 이력·검수 필드는 번들에 넣지 않는다.
- 한국어 뜻·해설·예문은 직접 쓴다. 상용 사전 문구를 옮기지 않는다(D13, D15).
- 광고는 결과 화면과 문제 화면 맨 위 배너만(D36). 전면 광고는 풀이·해설 도중 금지. 선택지·버튼 근처에 광고를 두지 않는다.
- 패키지를 추가하면 이유를 MASTER_PLAN 의사결정 표에 남긴다.

## 현재 상태 (2026-12-11, 뼈대)
- 동작: 홈 → 오늘의 5문제/자유 퀴즈/난이도별/이유별 → 문제 → 채점(해설 보기는 선택) → 결과 → 홈. 오답노트(D28)·성적표(D29)·설정 동작. 설정의 화면 모드(PART 2)·광고 제거(PART 6)는 아직 없다. 문의 메일 alsdudlove010@gmail.com, 개인정보처리방침 https://alsdud110.github.io/miss_voca/privacy/ (Pages 켜야 열림).
- `assets/data`는 실제 콘텐츠다(2026-12-11 내보내기: 단어 909·그룹 521·문제 1013, dataVersion 0.1.0, `sample: false`). 콘텐츠를 고치면 `dart run tool/validate.dart --mark` → `dart run tool/export.dart` 순서로 다시 만든다. 예전 예시 6문제는 `test/fixtures/sample`로 옮겼다.
- 상태 관리는 아직 setState. Riverpod 도입은 PART 3 착수 때 확정(문서 02 7절).
- 앱 ID: `com.missvoca.app` (Android applicationId·namespace, iOS bundle id). 표시 이름 "미스보카".
- 디자인(1차): 수능 시험지 방향. 글꼴 나눔명조·나눔손글씨 펜(D22). 빨간펜 채점(`ui/pen.dart`), OMR 답안 줄(`ui/paper.dart`).
- 모션은 `ui/motion.dart`만 쓴다: 스낵바 showAppSnack, 토스트 showAppToast, 팝업 showAppPopup, 바텀시트 showAppSheet, SpringPop, LinearSpinner. 기본 SnackBar·showDialog·showModalBottomSheet·CircularProgressIndicator를 직접 쓰지 않는다.
- 텍스트 애니메이션은 `ui/text_anim.dart`(10종). 한 화면에 2개 안팎. 빈 화면은 `EmptyState`(정가운데).
- 아이콘·다크 모드 없음(PART 2).

## 스토어 자료
- Google Play: 앱 ID 4973908097173442696, 비공개 테스트(Alpha) 1.0.3 (5) 검토 제출(2026-12-22, 1.0.2 (4)는 심사 완료). 업로드 키는 android/key.properties·upload-keystore.jks(git 제외, 백업 필요). 기록은 docs/store/listing.md 7절
- App Store Connect: 앱 ID 6846686943, 1.0.1 (3) 출시됨(READY_FOR_SALE), 1.0.2 (4) 심사 제출(2026-12-22). 기록은 docs/store/listing.md 6절
- 개인정보처리방침: `docs/privacy/index.html`(한·영). GitHub Pages(main, /docs)로 `https://alsdud110.github.io/miss_voca/privacy/`에 게시. 다른 앱과 같은 방식
- app-ads.txt는 계정 공용 `https://alsdud110.github.io/app-ads.txt`에 이미 있다
- `docs/store/`: listing.md(스토어 문구·개인정보 항목 작성 안), screenshots/ios·android

## 다음에 할 일 (코드의 TODO(PART n) 참조)
- PART 1: 검증·내보내기 완료. HTML 검수 도구는 D26으로 선택 사항
- PART 2: 색 대비 측정, 다크 모드, 빨간펜 채점 애니메이션, 아이콘
- PART 3: Riverpod 여부. 결과 점수 공유·오답노트로 버튼 완료(1.0.1 예정). 문제 공유(D32)·발음 듣기(D31)·오류 신고 완료(D30, 받는 주소 확정 필요)
- PART 4: 오답노트·성적표 완료(shared_preferences, D28·D29). SQLite는 보류
- PART 6: AdMob 완료(D33). 남은 것: 광고 제거 인앱결제·구매 복원, GitHub Pages 켜기

## 작업 방식
- git commit/push는 조직 정책으로 막혀 있다. 사용자에게 `!` 명령을 안내한다.
- 비밀정보(광고 ID 키, 서명 키 등)는 코드·저장소에 넣지 않는다.

## 콘텐츠 작업 (PART 1)
- 원본: `content/words.json`, `content/groups/g_XXXX.json`(그룹+문제+이력), `content/candidates.jsonl`(후보 75개). 앱 번들(`assets/data`)과 분리돼 있다.
- 구조 검증: `dart run tool/validate.dart` (V01~V16). `--mark`는 오류 없는 drafted 문제를 struct_passed로 올리고 이력에 남긴다. 규칙별 검출 테스트는 `test/validate_test.dart`.
- **D23: Codex 교차 검수는 보류.** 흐름은 Claude 생성 → 구조 검증 → (외부 검수) → 내보내기. 사람 승인 단계는 D26으로 뺐다.
- 현재(2026-12-11): 527그룹·1054문제 struct_passed(시범 22문제 + 대량 생성 16배치, gen-v1, 지침 content/GENERATION_BRIEF.md). Claude 자체 검수(round2) 반영 → 1048문제 struct_passed(105 수정, 6 탈락). 사람 검수 전. 결과 content/review/round2/claude/SUMMARY.md. 복수 정답 기준은 D24. 출처 확인(2단계, `history.sources`)과 사람 검수가 남았다. 다음 할 일은 HTML 검수 도구(D19)와 내보내기 스크립트.
- GPT 2차 공개 검수(round3, 2026-12-11) 반영: 1048문제 점검, 418건 지적 → 반영 251·일부 59·미반영 106·탈락 2(q_0069_c1, q_0372_c1). 현재 1046 struct_passed, 9 rejected. W는 품사·대명사·숫자 단서로만 지워질 때만 반영. 처리표 content/review/round3/apply_*.md.
- GPT 3차 재검수(round4, 수정본 336문항): 60건 지적 → 반영 20·일부 5·미반영 27·탈락 8(q_0078_c1, q_0269_c1, q_0444_c1, q_0464_c1, q_0472_c1, q_0476_c1, q_0510_c1, q_0524_c1). 처리표 content/review/round4/apply_*.md. 이후 대표 지시로 round4에서 고친 25문항은 파일에서 삭제(미배포라 가능, 이 ID들은 재사용 금지: q_0008_c1 q_0014_c1 q_0018_c1 q_0053_c1 q_0068_c1 q_0078_m1 q_0103_c1 q_0156_m1 q_0177_c1 q_0188_m1 q_0197_c1 q_0301_c1 q_0304_m1 q_0371_c1 q_0386_m1 q_0403_m1 q_0403_m2 q_0404_c1 q_0444_m1 q_0458_m1 q_0479_m1 q_0479_c1 q_0489_c1 q_0515_m1 q_0565_c1). 현재 1013 struct_passed, 17 rejected. 살아 있는 문항이 없는 그룹 6개(g_0078, g_0188, g_0304, g_0403, g_0444, g_0479)는 내보내기에서 빼야 한다.

- **round5 (2026-12-16, D34)**: 혼동 원인 `prefix`(앞이 다른 단어)·`collocation`(함께 쓰는 말이 헷갈리는 단어) 추가(10종). g_0576~g_0695 생성(gen-v2, 지침 content/GENERATION_BRIEF_v2.md) → Codex 공개 검수(`codex exec`, 문서·지적 content/review/round5/<배치>.txt·_codex.jsonl) → Claude 3차 검수(content/review/round5/BRIEF.md, 반영표 apply_*.md). 225문제 struct_passed, 15 탈락. prefix 초34·중36·고36, collocation 초35·중38·고46. 내보내기 dataVersion 0.2.0(단어 1095·그룹 635·문제 1238). 사람 검수 전.
- **round6 (2026-12-16, 고급 보충)**: 대표 지시로 고급 약 400개 목표. g_0696~g_0821 생성(gen-v3, 지침 content/GENERATION_BRIEF_v3.md, 배치 A1~A8·B1) → Codex 공개 검수 → Claude 3차 검수(content/review/round6/BRIEF.md, apply_*.md). 247문제 struct_passed. 고급은 207 → 424. 내보내기 dataVersion 0.3.0(단어 1307·그룹 760·문제 1485). V13(멤버 조합 중복)은 rejected 그룹을 빼고 본다. 사람 검수 전.

## 다음 세션 인계 (2026-12-11)
- GPT 2차 검수 반영 완료. 새로 쓴 문장·교체 오답(약 310문항, round3 이력에 rev 증가)은 사람 검수 때 우선 확인.
- 자체 검수 보고서: `content/review/round2/claude/` (SUMMARY.md, review_01~11.md). 생성·검수 지침: `content/GENERATION_BRIEF.md`, `content/REVIEW_BRIEF.md`.
- 내보내기 완료(tool/export.dart). 다음은 PART 2~4.
