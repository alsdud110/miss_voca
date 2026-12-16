# 고급 보충 생성 지침 (gen-v3, 2026-12-16)

고급(advanced) 문제가 207개뿐이라 약 400개로 늘린다(대표 지시). 유형별로 부족한 만큼 배치를 나눴다.
프로젝트 루트: `/Users/myhwang/flutter-workspace/miss_voca`

**`content/GENERATION_BRIEF.md`(gen-v1)를 먼저 전부 읽고 따른다.** 배정 원인이 prefix·collocation이면 `content/GENERATION_BRIEF_v2.md`의 해당 절도 따른다. 아래는 다른 점과 추가 규칙이다.

## 먼저 읽기
- `docs/11_taxonomy_schema.md` 2절(원인 정의·1차 원인 결정 규칙), `docs/13_content_review_guideline.md` 2~5절
- 배정 원인의 기존 advanced 그룹 2~3개(`content/_existing_groups.tsv`에서 원인·난이도로 찾는다)를 열어 형식과 수준을 본다.
- `content/review/round5/apply_*.md` 중 2개 이상 — **지난 배치에서 Codex·3차 검수가 잡은 실수**를 미리 피한다:
  - 복수 정답(X3): 오답 뜻이 타깃 단어의 실제(드문) 뜻이거나, 빈칸에 오답을 넣어도 말이 된다.
  - 해설 단정(X4): "목적어로 받을 수 없다", "절대 ~하지 않는다"처럼 예외 있는 단정. "이 문맥에서는 ~와 맞지 않는다"로 쓴다.
  - 어원·철자 설명 오류(X5): "한 글자 차이"인데 실제로는 아님, 어근 범위 틀림. 확실하지 않은 어원은 쓰지 않는다.
  - 형태 단서만으로 지워지는 문제(R10): 관사·전치사·목적어 유무 하나로 오답 셋이 지워진다.
  - 안 헷갈리는 짝(R01): 외래어로 굳은 말, 단순 반의어.
  - 맞춤법: 늘이다/늘리다, 번역투.

## gen-v1과 다른 점
- 그룹·문제 `difficulty`는 모두 **`advanced`**(수능 고난도·토익 고득점·편입 수준). 쉬운 단어라도 고급 뜻·고급 혼동이면 된다(예: 다의어의 덜 알려진 뜻).
- 이력 `generation.promptVersion`은 `"gen-v3"`, 날짜 `2026-12-16`, `revisions` summary와 `candidate.note`는 `"고급 보충 배치 A1"`처럼 배치 이름.
- 배정된 그룹 수만큼 만든다(그룹당 2문제). 기준 미달 후보는 건너뛰고 다른 후보로 채우되, 못 채우면 적게 만들고 보고한다. **억지로 만들지 않는다.**
- **이미 있는 그룹(`content/_existing_groups.tsv`)과 같은 단어 조합은 만들지 않는다.** 같은 단어라도 다른 짝·다른 뜻이면 된다.

## 단어(words) — 여러 배치가 동시에 작업한다
- `content/words.json`은 수정하지 않는다. 새 단어·새 뜻은 `content/_staging/words_<배치>.json`에만 쓴다.
- 기존 단어에 새 뜻이 필요하면 staging에 같은 `id`로 넣고 `senses`에 새 뜻만(기존 최대 번호 다음 sN).
- 다른 배치와 같은 단어에 새 뜻을 붙여 sN 번호가 겹칠 수 있다. **총괄이 병합 때 번호를 다시 매기므로**, validate에서 내 범위 밖의 V01(뜻 ID 중복) 오류가 보이면 무시한다. 내 범위 그룹의 오류는 0건이어야 한다.

## 배치 배정
| 배치 | 원인 | 그룹 ID | 그룹 수(문제) | 메모 |
|---|---|---|---|---|
| A1 | nuance | g_0696 ~ g_0713 | 18 (36) | 고급 어휘의 뜻 겹침: 예 deny/refute, ambivalent/indifferent, reticent/reluctant 류(이미 있는 조합 제외). 안다고 착각하는 단어만 |
| A2 | pos | g_0714 ~ g_0725 | 12 (24) | 형태 비슷·품사 다름: 예 loath/loathe, averse(형)/aversion(명)처럼 품사 차이가 핵심인 고급 짝(envelop/envelope·breath/breathe·prophecy/prophesy는 이미 있음). 빈칸형 1 + 뜻 고르기 1 권장 |
| A3 | konglish | g_0726 ~ g_0735 | 10 (20) | 한국식 뜻과 실제 영어 뜻이 다르고 고급 수준인 것. 후보가 부족하면 적게 |
| A4 | polarity | g_0736 ~ g_0747 | 12 (24) | 뜻을 반대로 짐작하는 고급 단어: 예 nonplussed, fulsome, noisome, bemused 류(enervate·restive·disinterested는 이미 있음) |
| A5 | spelling | g_0748 ~ g_0762 | 15 (30) | 어근 다른 철자 유사 고급 짝: 예 prostate/prostrate, flounder/founder, mitigate/militate 류 |
| A6 | sound | g_0763 ~ g_0775 | 13 (26) | 발음 같거나 비슷한 고급 짝: 예 discreet/discrete, allude/elude, venal/venial 류(elicit/illicit은 이미 있음) |
| A7 | polysemy | g_0776 ~ g_0790 | 15 (30) | 아는 단어의 고급 뜻: 예 sanction(승인/제재), table(상정하다), qualify(단서를 달다) 류. context 필수 |
| A8 | affix 8 + prefix 5 | affix g_0791 ~ g_0798, prefix g_0799 ~ g_0803 | 13 (26) | affix: 끝이 다른 고급 짝(예 continual/continuous 류(있는지 tsv 확인). sensible/sensitive·judicial/judicious·incredible/incredulous는 이미 있음). prefix: 앞이 다른 고급 짝(v2 지침) |

예시는 예시일 뿐이다. 이미 있는 그룹인지 반드시 tsv에서 확인한다.

## 1차 자체 점검
- 만든 문제를 정답을 모르는 셈 치고 다시 풀어 본다. 다른 선택지가 정답일 수 있으면 고치거나 버린다.
- `dart run tool/validate.dart --only=<시작>-<끝>` 내 범위 오류 0건. V08 경고는 무시. `--mark`는 쓰지 않는다.
- 자기 그룹 파일과 자기 staging 파일 외에는 쓰지 않는다. git 금지.

## 보고 (짧게)
만든 그룹·문제 수, 건너뛴 후보와 이유, 복수 정답이 걱정되는 문제 ID.
