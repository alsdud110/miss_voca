# 추가 생성 지침 (gen-v2, 2026-12-16) — prefix·collocation

D34로 혼동 원인 `prefix`(앞이 다른 단어)와 `collocation`(함께 쓰는 말이 헷갈리는 단어)을 새로 만들었다.
배치 하나를 맡은 생성 담당이 읽는다. 프로젝트 루트는 `/Users/myhwang/flutter-workspace/miss_voca`.

**`content/GENERATION_BRIEF.md`(gen-v1)를 먼저 전부 읽고 그대로 따른다.** 아래는 다른 점과 추가 규칙만 적는다.

## 먼저 읽기
- `content/GENERATION_BRIEF.md`, `docs/11_taxonomy_schema.md` 2절(새 원인 정의 포함)·5절, `docs/13_content_review_guideline.md` 2~5절
- 예시 그룹: `content/groups/g_0001.json`, `g_0011.json`(빈칸형), `g_0547.json`(precede/proceed, 접두사형 예)
- `content/_existing_groups.tsv` — 이미 있는 그룹 목록. **같은 단어 조합의 그룹을 다시 만들지 않는다.**

## gen-v1과 다른 점
- 이력 `generation.promptVersion`은 `"gen-v2"`, 날짜는 `2026-12-16`, `revisions` summary와 `candidate.note`는 `"추가 생성 배치 P1"`처럼 배치 이름.
- 그룹 `primaryCause`는 배정된 원인(`prefix` 또는 `collocation`), 그룹과 문제의 `difficulty`는 배정된 난이도.
- 배치당 그룹 **18개**(문제 36개)를 만든다. 기준 미달 후보는 건너뛰고 풀에서 다른 후보로 채운다. 그래도 못 채우면 적게 만들고 보고한다.

## prefix (앞이 다른 단어)
- 같은 어근(또는 같은 뒷부분)에 **접두사만 달라** 뜻이 갈리는 단어 2~3개를 한 그룹으로 묶는다. 예: include / exclude, persecute / prosecute.
- 접미사가 다른 것(affix), 어근 자체가 다른 철자 유사(spelling), 뜻을 반대로 짐작하는 것(polarity: invaluable 등)은 대상이 아니다.
- 단순 반의어 짝(increase / decrease)은 "접두사 뜻을 모르면 헷갈린다"는 혼동 이유가 분명할 때만. 혼동 이유(confusionReason)에 접두사 뜻(in-=안, ex-=밖, pro-=앞 등)을 짚어 준다. 접두사 어원은 확실한 것만 쓴다.
- 문제: 뜻 고르기 기본, 빈칸형 그룹당 최대 1개(gen-v1과 같음).

## collocation (함께 쓰는 말이 헷갈리는 단어)
- 한국어로는 같은 말(예: "하다", "강한", "(시간을) 보내다")인데 영어에서 **특정 명사·동사와 짝지어 쓰는 단어가 정해진** 경우. 그룹 멤버는 그 짝을 다투는 단어들(예: make / do, heavy / strong, commit / make).
- 문제: **빈칸형 위주. 그룹당 빈칸형 2개까지 허용**(서로 다른 target, 예: c1 = make a mistake, c2 = do the dishes). 뜻 고르기를 쓸 때는 `context`에 연어가 든 문장을 주고 그 문장에서의 뜻을 묻는다.
- 뜻(sense) `ko`는 짝을 괄호로 밝힌다: `"(실수를) 하다"`, `"(비가) 많이 오는"`처럼. 선택지 18자 제한 안.
- **복수 정답이 가장 큰 위험이다.** 오답을 빈칸에 넣어 읽었을 때 미국·영국 표준 영어 어느 쪽에서도 자연스러우면 안 된다.
  - 예: take a decision(영국), have a shower / take a shower, catch a bus / take a bus, cause havoc / wreak havoc, reach a goal / achieve a goal, do research / conduct research는 둘 다 맞다 → 이런 짝은 같은 문제의 선택지에 함께 넣지 않는다.
  - 확신이 없으면 그 오답을 빼고 분명히 틀린 오답을 쓴다. 그래도 정답이 하나로 안 갈리면 그 후보를 건너뛴다.
- 빈칸형 stem은 연어 짝이 되는 말이 문장에 분명히 들어가게 쓴다(`She ____ a terrible mistake on the test.`).
- 숙어(phrasal verb, idiom) 단순 암기는 대상이 아니다. "한국어로 같은 말이라 영어 짝을 틀리는" 경우만.

## 단어 풀 (배치끼리 단어가 겹치지 않게 나눴다)
- **자기 배치 풀에 있는 단어만 새로 만들거나 새 뜻(sN)을 붙일 수 있다.** 풀 밖 단어는 words.json에 이미 있는 뜻을 그대로 참조할 때만 쓴다(오답의 `from` 등). 풀 밖 단어를 선택지 문구로만 쓰고 `from: null`로 두는 것은 괜찮다.
- 새 단어·새 뜻은 `content/_staging/words_<배치>.json`에만 쓴다. `content/words.json`은 수정하지 않는다.
- 풀은 예시 후보다. 같은 어근·같은 단어 안에서 조합은 자유롭게 고른다. 이미 있는 그룹(`_existing_groups.tsv`)과 같은 조합은 만들지 않는다(precede/proceed, ensure/insure, tall/high, say/tell, avoid/prevent, invent/discover, conform/confirm 등은 이미 있다).

| 배치 | 원인 | 난이도 | 그룹 ID | 단어 풀 |
|---|---|---|---|---|
| P1 | prefix | basic | g_0576 ~ g_0593 | include/exclude, inhale/exhale, interior/exterior, internal/external, income/outcome, invent/prevent/event, produce/reduce/introduce, expect/inspect/respect/suspect, express/impress/depress, import/export/support/report, protect/detect, increase/decrease, pretend/intend/attend/extend, admit/submit/permit, discover/recover/uncover, review/preview/interview, inform/perform/reform/transform |
| P2 | prefix | intermediate | g_0594 ~ g_0611 | succeed/exceed (precede/proceed는 이미 있음), perspective/prospective/retrospective, conceive/perceive/deceive/receive, insist/persist/resist/consist/assist, impose/expose/oppose/propose/compose/suppose, assure (ensure/insure는 이미 있음), inflict/afflict/conflict, emigrate/immigrate, contract/extract/attract/distract/subtract, eject/inject/reject/project, refuse/confuse/diffuse/infuse, involve/evolve/revolve, retain/obtain/contain/attain/sustain/detain, complement/supplement/implement, inspire/aspire/expire/conspire, assume/presume/consume/resume, prefer/refer/infer/confer/defer/transfer |
| P3 | prefix | advanced | g_0612 ~ g_0629 | prescribe/proscribe/ascribe/inscribe/transcribe/subscribe/describe, persecute/prosecute, avert/convert/divert/invert/subvert/revert, appreciate/depreciate, impel/compel/expel/dispel/repel/propel, expound/compound/impound/propound, inhibit/prohibit/exhibit, implicit/explicit, implicate/explicate/complicate, intrude/protrude/extrude, convoke/provoke/revoke/invoke/evoke, dissent/assent/consent, prevail/avail, abjure/adjure/conjure, deduce/induce/seduce, detract/retract |
| C1 | collocation | basic | g_0630 ~ g_0647 | make, do, have, play, go, speak, talk, heavy, strong, catch, miss, wear, see, watch, look, open, turn, ride, drive, fast, quick, big, large, early, cook, wash, brush, get, become, spend, waste |
| C2 | collocation | intermediate | g_0648 ~ g_0665 | take, give, pay, keep, break, set, meet, reach, run, commit, draw, attract, conduct, achieve, deep, hard, hold, gain, win, earn, beat, perform, carry, launch, express, raise, tell, lend, false, close, bitter |
| C3 | collocation | advanced | g_0666 ~ g_0683 | wreak, wage, pose, exert, incur, levy, heed, allay, curb, harbor, shoulder, foot, strike, deliver, render, breach, lodge, file, voice, cast, bear, fulfill, address, wield, sustain, inflict(뜻 참조만, 새 뜻은 P2), trigger, forge, bridge, abide |

## 1차 자체 점검 (생성 담당이 끝내기 전에)
- 만든 문제를 그룹 파일을 보지 않은 셈 치고 다시 풀어 본다. 다른 선택지가 정답일 수 있으면 고치거나 그 후보를 버린다.
- `dart run tool/validate.dart --only=<시작>-<끝>` (예: `--only=576-593`) 오류 0건. V08 경고(어형 변화)는 무시. `--mark`는 쓰지 않는다.
- 자기 그룹 파일과 자기 staging 파일 외에는 건드리지 않는다.

## 보고 (최종 답장, 짧게)
만든 그룹 수·문제 수, 건너뛴 후보와 이유, 복수 정답이 걱정되는 문제 ID(있으면).
