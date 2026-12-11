# Claude 자체 검수 2회차 — chunk 03 (g_0107 – g_0163)

- 검수일: 2026-12-11 / 검수자: claude (self_review)
- 블라인드 일치: **100 / 100**
- 결과: 통과 **87** · 수정 **13** · 탈락 **0**
- 확인: `dart run tool/validate.dart --only=107-163` → 그룹 50개, 문제 100개, 오류 0건 (경고 12건은 모두 V08 어형 변화)

## 탈락 목록
없음.

## 수정 목록 (rev 1 → 2, status drafted)
| 문제 | 내용 |
|---|---|
| q_0111_m1 | 오답 "가난에서 구하다"와 "풍요롭게 하다"가 같은 방향이라 둘 다 쉽게 지워짐(W) → "즉흥으로 하다"(improvise)로 교체, im- 부정 함정 설명은 enrich 오답으로 옮김 |
| q_0111_c1 | 번역 주어 호응 수정("긴 전쟁으로 나라가 가난해져…") |
| q_0116_m1 | 오답 "반창고" 해설 수정: 반창고는 bandage(붕대)가 아니라 plaster·adhesive bandage |
| q_0124_m1 | q_0123_m2와 같은 문제(pleasant 뜻, 정답 쾌적한, 오답 현재의)라 R09 → 타깃을 pleased로 바꾸고 선택지(만족한/쾌적한/기쁘게 하는/간청하는)·해설·예문 새로 씀 |
| q_0139_m1 | 예문 번역 "소금을 분별 있게 쓰면"이 어색 → 지도자 예문으로 교체 |
| q_0139_m2 | judicial에 "판단력이 드러나는(characterized by judgment)" 뜻이 있어 오답 "분별 있는"과 겹칠 수 있음 → 문맥 문장(judicial system) 추가, 예문 교체 |
| q_0140_m2 | awesome의 본뜻(두려움을 일으킬 만큼 어마어마한)이 오답 "끔찍한"과 겹칠 여지 → 문맥 문장(an awesome time at the beach) 추가 |
| q_0142_m1 | largely에 "대규모로(on a large scale)" 뜻이 있어 오답 "거대하게"가 문맥 없이는 정답 후보 → 문맥 문장 추가, 해설의 "크기와는 관계없다" 단정 완화, 예문 교체 |
| q_0144_c1 | 번역 "불만 접수를 받았다" → "불만이 접수되었다" |
| q_0147_m1 | 오답 "위험을 없애다"와 "보호하다"가 같은 방향(W) → "재촉하다"(impel)로 교체, im- 부정 함정 설명은 safeguard 오답으로 옮김 |
| q_0157_m1 | 예문 "My grandparents live far apart from us"가 부자연스러움 → "The twins have never been apart for a single day." |
| q_0158_m1 | 문맥(huge, twenty rooms, large garden)이 뜻을 그대로 풀어 써서 오답 셋이 바로 지워짐 → "The rich family has lived in that mansion on the hill for five generations."로 교체 (영국식 Mansions=공동주택 이름과 겹치지 않게 단수 일반 명사 문맥은 유지) |
| q_0160_c1 | 오답 paid 해설의 "휴대폰이 주어가 될 수 없다" 단정 수정(The job paid me처럼 사물 주어 pay 가능) |

## 사람이 꼭 볼 애매한 문제
| 문제 | 이유 |
|---|---|
| q_0156_c1 / q_0158_c1 | 둘 다 정답 apartment, 오답 villa·cottage·mansion으로 선택지 네 개가 같고 단서도 "건물의 몇 층"으로 같다. 혼동 대상(빌라/맨션)은 다르지만 사실상 중복(R09 후보). 하나만 남기거나 한쪽 단서·오답을 바꿀지 판단 필요 |
| q_0143_c1 / q_0143_c2 | alive와 living의 차이가 뜻이 아니라 서술·한정 용법 위치라서 문법 문제(Q9, R10)로 볼 여지. pos 그룹이라 통과시켰음 |
| q_0108_m1 | 정답 "추구하다"와 오답 "추구"(pursuit)가 품사만 다르다. pos 그룹의 의도이긴 하지만 선택지 형태가 고르지 않고(5.1) 품사 지식만으로 풀린다 |
| q_0124_c1 | pleased / pleasing / pleasant / pleasurable — -ed와 -ing 구분 성격이 강함(문법 쪽). affix 그룹이라 통과 |
| q_0138 그룹 | 혼동 이유 "둘 다 confide에서 왔다"는 느슨하다(정확히는 라틴어 confidere라는 같은 뿌리). 그룹 문구라 고치지 않음 |
| q_0153_m1 | intransitive count에 "셈에 들어가다(be included)" 뜻도 있다. Every vote counts에서는 "중요하다"가 분명하지만, 오답 "세다"를 고른 사람이 이의를 걸 수 있다 |
| q_0154_m2 | bank on의 뜻이 "기대하다"로 되어 있다. 정확히는 "믿다, 의지하다"에 가깝다(같은 묶음의 count on이 "의지하다"). 지금 선택지 안에서는 하나로 정해져 통과 |
