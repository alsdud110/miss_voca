# Claude 자체 검수 2회차 — 묶음 05 (g_0215–g_0268)

- 검수일: 2026-12-11 / 범위: 그룹 50개(g_0221·0248·0256·0259 없음), 문제 100개
- 블라인드 일치: **100 / 100**
- 판정: 통과 93 · 수정 7 · 탈락 0
- 검증: `dart run tool/validate.dart --only=215-268` → 오류 0건, 경고 10건(V08 어형 변화, 무시 가능)

## 탈락 목록
없음.

## 수정 목록 (rev 1 → 2, status drafted)
| 문제 | 수정 |
|---|---|
| q_0217_m1 | stranger 사전 뜻에 "an outsider or foreigner"(Wiktionary 무표시, MW 1a)가 있어 오답 "외국인"이 문맥 없이 성립 가능 → 문맥 "Everyone at my new school was a stranger to me." 추가, 해설 보강 |
| q_0217_m2 | foreigner의 비격식·유의어 쓰임 "stranger/outsider" 때문에 오답 "낯선 사람" 위험 → 문맥 "He was the only foreigner in our class; he came from Brazil." 추가 |
| q_0233_m1 | economical에 "경제의"(dated, 폐어 아님) 용법이 사전에 남아 있음 → 문맥 "He is economical and rarely spends money on taxis." 추가 |
| q_0228_m1 | 오답 "방문하다"는 attend의 실제 뜻(의사가 환자를 왕진하다, MW)과 겹치고 "attend의 뜻이 아니다"는 단정 → "이송하다"로 교체 |
| q_0239_c1 | stale 해설 "음식에 쓴다" → "주로 음식이나 공기에 쓰고 환자 상태와 맞지 않는다" |
| q_0252_c1 | neglected 해설 "오래 소홀히 할 때 쓴다"(neglect to ~처럼 일회성도 됨) → 문맥 기준으로 고침 |
| q_0267_m2 | 예문 번역 "다행히 … 안도했다" 중복 → "잃어버린 개가 그날 밤 집에 돌아와서 안도했다." |

## 사람이 꼭 볼 애매한 문제
| 문제 | 이유 |
|---|---|
| q_0231_m1 | 문맥 없는 set의 오답 "앉다": set이 sit의 뜻으로 쓰이는 것은 방언(MW "chiefly dialectal")이고, 암탉이 알을 품는다는 뜻(a hen sets)도 있다. 폐어는 아니어서 D24 기준으로 걸리는지 판단 필요. 걸린다고 보면 문맥 문장을 넣어야 한다 |
| q_0232_c1 | combo는 주로 미국식이고 영국에서는 meal이 일반적이다. 지역 차이 시험에 걸리는지 확인 필요(set은 양쪽 모두 오답) |
| q_0219_m1 | self의 사전 뜻에 "자기 이익(personal interest)"(MW 5, Collins)이 있어 오답 "이기심"과 가깝다. 정답 "자아"가 가장 알맞기는 하지만 엄격히 보면 경계선이다 |
| q_0266_m1 | 오답 "덜어 주다"(relieve)는 relief의 "완화, 덜어 줌"과 품사만 다르다. 의도된 품사 함정이지만 선택지 형태가 고르지 않다(M3) |
| q_0220_m1/m2 | "표시용 펜"은 한국어로 다소 어색하다("마커"라고 쓰면 음역이라 답이 드러남). 예문 번역 "검은색 표시용 펜으로"도 같은 문제 |
| q_0250_c1/c2 | say와 tell은 문형(tell + 사람 + 이야기, say goodbye)으로 가려지는 문제라서 Q9(문법만으로 풀림)에 가깝다는 지적이 나올 수 있다 |
| q_0215_c1/c2 | 품사만 보면 풀리는 문제(pos 그룹이라 허용됨). 난이도 advanced는 deceive에 비해 높을 수 있다 |

## 참고 (통과했으나 약한 오답)
- q_0222_m1 계약서, q_0245_m1 방어할 수 있는(defensible), q_0233_m1 화폐의, q_0261_m1 기록: 철자나 뜻의 연결이 약하지만 바로 지워질 정도는 아니어서 통과로 처리함.
