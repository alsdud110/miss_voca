# Claude 자체 검수 — 묶음 09 (g_0439–g_0491, 2026-12-11)

- 블라인드 일치: 100 / 100
- 통과 91 · 수정 9 · 탈락 0
- 검증: `dart run tool/validate.dart --only=439-491` 오류 0건, 경고 5건(V08 어형 변화 — 무시 대상)
- 참조 확인: Dictionary.com/Collins(terrific, uninterested). MW·Cambridge는 접근 거부(403)로 확인 못 함.

## 탈락
없음.

## 수정 (rev 1 → 2, status drafted)
| 문제 | 내용 |
|---|---|
| q_0444_m1 | X3: uninterested에 "not personally concerned"(Dictionary.com 2번 뜻, 무표시)가 있어 문맥 없이는 오답 "공정한"이 정답 후보가 될 수 있다. 문맥 문장(박물관 관람에 관심 없는 아이들)을 넣고 해설을 고쳤다 |
| q_0459_c1 | X7: 번역 "희생자들을 위해 몹시 슬퍼한다"가 번역투 → "희생자들을 생각하며 깊이 슬퍼한다" |
| q_0464_m1 | W: 문맥(albums on vinyl)에서 "바이올린"은 보자마자 지워진다 → "카세트테이프"(같은 음반 형식)로 교체 |
| q_0473_m1 | X2: 정답 "구성하다"는 논란 용법(constitute) 쪽이고, 해설("구성되다")과도 어긋난다 → "구성되다"(words.json w_comprise#s1도 고침, g_0473에서만 쓰는 단어). W: "놀라게 하다"(surprise) → "압축하다"(compress) |
| q_0476_c1 | X4: funny 오답 해설 "no jokes와 맞지 않는다"는 단정이다(농담이 없어도 웃길 수 있다). 실제 단서인 took many notes 중심으로 고쳤다 |
| q_0477_c1 | W: dozen은 desert와 철자·소리 연관이 없다 → desk(철자 des-) |
| q_0479_m1 | X3: terrific에 "causing terror; terrifying"(Dictionary.com), "very frightening"(Collins)이 무표시로 실려 있어 "끔찍한"이 정답 후보가 될 수 있다. 문맥 문장(새 선생님 반이 되어 기뻤다)을 넣었다 |
| q_0482_m1 | X6: 예문 "a flagrant breaking of the rules"가 어색하다 → "a flagrant violation of the rules" |
| q_0483_m1 | X4: 오답 "성숙"을 mature(성숙한)의 뜻이라고 쓴 해설이 부정확하다 → 명사 "성숙"은 maturity라고 바로잡았다 |

## 사람이 꼭 볼 애매한 문제
| 문제 | 이유 |
|---|---|
| q_0444_c1 | "A judge must be ____"에서 uninterested의 사전 뜻 "not personally concerned"(Dictionary.com, 무표시)는 disinterested와 거의 같다. 문맥으로는 가를 수 없다. usage 지침에서는 대체로 "공정한" 뜻의 uninterested를 폐어로 본다고 알고 있어 통과시켰지만(직접 확인 못 함), D24를 엄격히 적용하면 R02로 탈락될 수 있다 |
| q_0455_m1 | 오답 "비교의"(comparative)와 comparable의 실제 뜻 "비교할 수 있는"이 한국어로 가깝다. 정답 "비슷한"은 분명하지만 한국어 겹침 시험에서 경계선이다 |
| q_0472_c1 | "an old Korean habit to bow..."에서 habit은 어색하지만, national habits처럼 집단에 쓰는 예가 없지는 않다. 단서(old Korean, 설날)는 custom 쪽이지만 반례가 완전히 막히지는 않는다 |
| q_0465_c1 | 명사 print에 "a copy made by printing"이라는 뜻이 있어, "gave each student a print"가 완전히 틀렸다고 단정하기는 어렵다(다만 실제로는 printout/handout을 쓴다) |
| q_0479_m1 (수정본) | terrific의 "무시무시한" 뜻을 문맥으로 막았다. 다만 c1과 단서 방식(좋아서 다시 간다/기뻤다)이 겹친다 |

## 참고 (통과, 경미)
- q_0446_m1 오답 "사실"은 fiction의 반의어다. fact와 철자가 닮아 고른 것이어서 남겨 두었다.
- q_0471_c1과 q_0472_c1은 둘 다 custom 빈칸이고 오답 costume과 customer가 겹친다. 혼동 상대(costume, habit)가 달라 중복(R09)으로 보지는 않았다.
