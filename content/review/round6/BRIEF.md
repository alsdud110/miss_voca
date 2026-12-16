# round6 — Codex 검수 반영 + Claude 3차 검수 (2026-12-16, 고급 보충)

흐름: Claude 생성(gen-v2, 1차 자체 점검) → Codex 공개 검수(2차, `<배치>_codex.jsonl`) → **Claude 3차 검수(이 문서)**.
프로젝트 루트: `/Users/myhwang/flutter-workspace/miss_voca`

## 먼저 읽기
- `content/GENERATION_BRIEF.md`, `content/GENERATION_BRIEF_v3.md` (문제 품질 기준), round5 처리표 `content/review/round5/apply_*.md`(같은 기준 예)
- `content/review/round3/apply_0501_0575.md` (이전 반영표 형식·판단 기준 예)
- 배정 배치의 `content/review/round6/<배치>.txt`(Codex에 보낸 문서), `<배치>_codex.jsonl`(Codex 지적)

## 판단 기준 (대표 결정, 이전 라운드와 같음)
- **X3(복수 정답)·X1·X2·X5(사실 오류)·X6·X7**: 근거가 맞으면 반드시 반영. 근거가 틀리면 미반영하고 이유를 적는다.
- **X4(해설 단정)**: 맞으면 해설을 고친다.
- **W(약한 오답)**: 품사·문형·관사·수 일치 같은 **형태 단서만으로** 지워질 때만 반영. 뜻으로 지워지는 오답은 출제 의도(오답 단어의 뜻을 아는지 묻는다)라 미반영.
- 오답을 바꾸면 새 오답에 X3을 다시 적용한다. collocation은 새 오답을 빈칸에 넣어 미국·영국 어느 쪽에서도 자연스러우면 안 된다.
- 고쳐도 정답이 하나로 안 갈리면 탈락(rejected, docs/13 7.4절 사유 코드).

## 3차 검수 (Codex가 지적 안 한 문항 포함, 배치 전체)
Codex 지적 반영과 별개로 배치의 **모든 문항**을 직접 다시 푼다. 특히:
- X3: 정답 외 선택지가 실제 사전 뜻·실제 쓰임으로 맞을 수 있는가
- 혼동 이유·어원 설명이 사실인가(확실하지 않으면 어원 문장을 빼는 쪽으로)
- 한국어 맞춤법(늘이다/늘리다 등)·번역투
생성 담당이 "걱정"이라 남긴 문항도 본다.

## 처리 기록
- 고친 문항: `rev` +1, 문제·그룹 `status`는 `drafted` 유지. 이력 `revisions`에 `{"rev":새rev,"at":"2026-12-16","by":"claude","summary":"round6 반영: 무엇을 왜"}`.
- 탈락: `status: "rejected"`, `revisions`에 `{"rev":현재rev,"at":"2026-12-16","by":"claude","summary":"탈락(R코드): 이유"}`. 지우지 않는다. 그룹의 살아 있는 문제가 0개면 그룹도 rejected.
- 모든 문항의 이력 `reviews`에 추가:
  - Codex 지적이 있던 문항: `{"by":"codex","kind":"external_open","rev":1,"at":"2026-12-16","notes":"지적 요약","response":"반영/일부/미반영: 이유"}`
  - 전 문항: `{"by":"claude","kind":"third_review","rev":검수한rev,"at":"2026-12-16","verdict":"pass|fixed|rejected","notes":"근거 한 줄(통과면 빈 문자열)"}`
- 반영표: `content/review/round6/apply_<배치>.md` (형식: `ID | 처리(반영/일부/미반영/탈락/3차수정) | 요지`). 맨 위에 통과·수정·탈락 수.

## 확인
`dart run tool/validate.dart --only=<시작>-<끝>` 오류 0건. `--mark`는 쓰지 않는다(총괄이 한다). 자기 범위 그룹 파일, 자기 staging 파일, 자기 apply 파일만 쓴다. git 금지.

## 보고 (짧게)
살아 있는 문항 수(난이도별), 반영·일부·미반영·탈락 수, 탈락 ID.
