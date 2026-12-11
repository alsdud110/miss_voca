# Claude 자체 검수 — 묶음 04 (g_0164 ~ g_0214, 2026-12-11)

g_0182 파일은 없다(50그룹, 100문제).

## 숫자
- 블라인드 일치: 100 / 100
- 통과 85 · 수정 13 · 탈락 2
- `dart run tool/validate.dart --only=164-214`: 오류 0건, 경고 0건

## 탈락
| 문제 | 코드 | 이유 |
|---|---|---|
| q_0184_m1 | R01 | "The game is over"의 over(끝난)는 "게임 오버"로 누구나 아는 뜻이라 "오버하다(과장)" 함정이 작동하지 않는다. 한국식 "오버하다" 혼동은 q_0184_c1이 이미 다룬다 |
| q_0188_m2 | R01 | 대표 뜻 "문화"를 묻는다. "배양"을 아는 사람은 "문화"도 알아 혼동 요소가 없고, 난이도 advanced도 맞지 않는다 |

## 수정
| 문제 | 내용 |
|---|---|
| q_0167_c1 | appraise 오답 해설이 "사람을 목적어로 한다"처럼 읽혀 사실과 어긋나서 문장 뜻 기준으로 고침 |
| q_0175_c1 | "two distinctive species, even though they look alike"도 "특징이 뚜렷한 두 종"으로 읽힌다(복수 정답). "two ____ species, not one"으로 단서를 바꾸고 오답 해설 정리 |
| q_0181_c2 | 해설 "between은 둘 사이다" 단정 → "둘이나 하나하나 짚는 대상 사이" |
| q_0184_c1 | overcome·overlook 해설의 "목적어가 필요하다" 단정 제거(overcome은 자동사로도 쓴다) |
| q_0185_c1 | front 해설 단정 완화, front desk 안내 |
| q_0190_m2 | "빨리" 오답 해설 논리 보강, 예문 surface "Hold fast" → "fast" |
| q_0193_m1 | "드러내 놓고" 해설 → "현대 영어의 barely에는"(사전에 고어 plainly 뜻이 있음) |
| q_0198_m1 | 사전(MW 등)에 sensible = "receptive: SENSITIVE" 뜻이 있어 문맥 없이 "민감한"도 정답 후보. 문맥 문장을 넣고 예문을 바꿈 |
| q_0201_m1 | "대략적인" 오답 출처를 casual의 "대충 하는"(a casual glance)으로 구체화 |
| q_0202_c1 | flatter 해설 "사람을 목적어로 받는다" 단정 제거 |
| q_0205_m2 | 오답 "뽐내다"와 "자랑하다"가 유의어라 소거법으로 둘 다 지워짐 → "걷어차다"(boot)로 교체 |
| q_0211_c1 | "The instructions were so confused"도 "설명서가 뒤죽박죽이었다"로 성립(복수 정답). "The last question on the test was ____ to many students, so most of them got it wrong."으로 바꿈 |
| q_0212_m1 | 일부 사전에 temporal = "일시적인, 덧없는" 뜻이 있어 문맥 없이 "일시적인"도 후보. 문맥 문장(before/after의 temporal order)을 넣고 예문을 바꿈 |

## 사람이 꼭 볼 애매한 문제
| 문제 | 이유 |
|---|---|
| q_0165_m1 | 영국 cider(사과술)는 대개 탄산이 있다. 오답 "탄산음료"가 사실과 겹친다는 지적이 나올 수 있다(가장 알맞은 것은 "사과로 만든 음료"로 판단해 통과) |
| q_0183_m1 | Cobuild 등은 unexceptionable을 "흠잡을 데 없지만 새롭거나 흥미롭지는 않은"으로 풀어 "평범한"과 일부 겹친다. 사전 2개 이상으로 확인 필요 |
| q_0210_m1 | MW의 efficient 1번 뜻이 "productive of desired effects"라 "효과적인"과 겹친다는 지적이 가능하다. 대표 뜻 기준으로 통과 |
| q_0174_c1 | "classic music"을 비격식으로 쓰는 예가 있다. 사전상 음악 갈래는 classical이라 통과 |
| q_0192_m2 | bare의 정답 "헐벗은"은 나무·산에는 자연스럽지만 bare feet(맨발) 같은 대표 쓰임을 다 담지 못한다. "벌거벗은"이 나을 수 있음 |
| q_0197_c1 | 오답 rely·count는 전치사(on)가 없어 문법만으로 지워진다. believe와 trust의 혼동은 살아 있어 통과 |
| q_0177_m1, q_0209_m2 | 약한 오답: "탁월한"(eminent), "선별적인"(selective)은 연결이 느슨하다 |
| q_0179·0180·0196·0214 | pos 그룹이라 품사만으로 풀린다. 범위 안이지만 X9 관점에서 사람 판단 필요 |
