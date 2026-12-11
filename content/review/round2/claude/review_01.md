# Claude 자체 검수 2회차 — 묶음 01 (g_0001–g_0055)

- 검수일: 2026-12-11 / 검수자: claude (self_review)
- 범위: 그룹 50개(g_0021·0032·0040·0041·0042 파일 없음), 문제 101개 중 검수 대상 100개
  (q_0004_c2는 이미 rejected 상태이며 블라인드 묶음에도 없어 검수에서 뺐다)
- 검증: `dart run tool/validate.dart --only=1-55` 오류 0건, 경고 4건(V08 어형 변화, 무시 가능)

## 숫자
- 블라인드 일치: **100 / 100**
- 통과 94 · 수정 6 · 탈락 0

## 탈락 목록
없음.

## 수정 목록
| 문제 | 수정 내용 |
|---|---|
| q_0006_m1 | 오답 "보고하다"(report)는 claim과 철자·소리 연관이 없어 바로 지워짐 → exclaim의 "외치다"로 교체 (rev 2→3) |
| q_0008_m1 | 오답 "어렵게": hardly에 "with difficulty or effort" 뜻이 사전(Collins 등)에 남아 있어 복수 정답 위험. 해설의 "현대 영어에서 쓰지 않는다"도 단정 → lately의 "최근에"로 교체 (rev 2→3) |
| q_0013_m1 | 해설 "같은 뜻의 동사 lose" → "뿌리가 같은 동사 lose" (rev 1→2) |
| q_0017_c1 | miss 해설 "영어에서 a careless miss라고 하지 않는다"는 단정(경기의 빗나간 슛에는 쓴다) → 시험 실수에는 mistake라고 한정 (rev 1→2) |
| q_0031_m1 | 오답 "최종적인": definite에 "unlikely to change"(Oxford Learner's) 뜻이 있어 "확정된≒최종적인"과 겹침 → definitive의 "권위 있는"으로 교체 (rev 1→2) |
| q_0053_m1 | 문맥 없이 benefit(사전: "advantage or profit gained")과 "수익"이 한국어로 갈리지 않음(한국어 겹침 시험) → 문맥 문장 "Free parking is one benefit of working here." 추가, 해설 맞춤 (rev 1→2) |

## 사람이 꼭 볼 애매한 문제
| 문제 | 이유 |
|---|---|
| q_0008_m1 | 남은 오답 "딱딱하게": Collins에 hardly의 드문 뜻 "harshly or cruelly"(rare)가 있다. 한국어 "딱딱하게"(질감·태도)와는 다르다고 봤지만 확인 필요 |
| q_0016_c1 | "lose the last train": 옛 사전에 lose=miss(a train) 용례가 있다. 현대 표준에서는 비문에 가깝다고 보고 통과 |
| q_0013_m1 | 명사 loss의 뜻을 묻는데 오답 "느슨한"(형용사)·"잃어버리다"(동사)가 품사 형태만으로 지워진다(M3). pos 그룹 함정이라 통과시켰으나 실질 경쟁 선택지는 "비용" 하나 |
| q_0039_m1 | overlook에 "to watch over: supervise" 뜻이 사전(Merriam-Webster)에 있다. 문맥(오류를 못 보고 넘김)으로 갈려 통과했지만, 감독하다 해설은 "oversee의 뜻"이라고만 적었다 |
| q_0053_m1 | 문맥을 넣어 고쳤다. nuance 그룹은 빈칸형이 기본(docs/11)이라 뜻 고르기 자체를 유지할지 판단 필요 |
| q_0038_m1 | 관중(spectator) / 청중(audience)의 한국어 구분에 기댄다. 공연 관객은 양쪽 다 가능해 경계가 얇다 |
| q_0051_m1 | receive에도 "받아들이다(accept as true, well received)" 뜻이 있다. 문맥(이메일)으로 갈려 통과 |

## 약한 오답(통과했지만 더 나은 오답이 있으면 좋은 것)
adorn(q_0001_c1), 우선순위·사적인(q_0003), 개선하다(q_0004_m1), 재빠른(q_0009_m2), charging(q_0010_c1), vault(q_0015_c1), afford·invade(q_0037_c1), 철학자(q_0052_m1), 항상(q_0054_m1)
