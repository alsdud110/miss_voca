# 11. 혼동 분류 체계와 데이터 스키마

> 기준 문서는 [MASTER_PLAN.md](MASTER_PLAN.md)다.
> 작성일: 2026-12-11. 이 문서가 데이터 구조의 기준이다. 절차는 [12_content_pipeline.md](12_content_pipeline.md), 판정 기준은 [13_content_review_guideline.md](13_content_review_guideline.md)를 따른다.
> 이 문서의 JSON은 구조 설명용 예시이며 검수를 거친 콘텐츠가 아니다.

## 1. 분류의 두 축

기존 기획의 10개 카테고리는 서로 겹쳤다(철자 유사, 접미사 혼동, 형태 유사). 분류를 두 축으로 나눈다.

- **혼동 원인**: 왜 헷갈리는가. 그룹의 속성이다. 앱의 "카테고리"가 된다.
- **문제 유형**: 어떻게 묻는가. 문제의 속성이다.

## 2. 혼동 원인 (10종)

| 코드 | 앱 표시명 | 정의 | 예 |
|---|---|---|---|
| `spelling` | 철자가 닮은 단어 | 어원이 다르거나 무관한데 철자가 비슷하다 | adapt / adopt / adept, quite / quiet |
| `affix` | 끝이 다른 단어 | 같은 어근에 접사가 달라 뜻이 갈린다 | considerable / considerate, industrial / industrious, momentary / momentous |
| `prefix` | 앞이 다른 단어 | 같은 어근에 접두사가 달라 뜻이 갈린다(D34) | prescribe / proscribe, precede / proceed, perspective / prospective |
| `sound` | 소리가 닮은 단어 | 발음이 같거나 매우 비슷하다 | access / excess, principal / principle |
| `nuance` | 뜻이 닮은 단어 | 한국어 뜻이 겹치지만 쓰임이 다르다 | imply / infer, rob / steal |
| `polarity` | 반대로 아는 단어 | 접두사나 형태 때문에 뜻을 반대로 짐작한다 | invaluable, inflammable, priceless |
| `konglish` | 콩글리시 | 한국에서 쓰는 뜻과 영어의 뜻이 다르다 | cunning, claim, talent |
| `polysemy` | 뜻이 여러 개인 단어 | 아는 뜻 말고 다른 뜻으로 쓰인다 | address(다루다), fine(벌금), novel(참신한) |
| `pos` | 품사가 헷갈리는 단어 | 형태가 비슷한데 품사나 뜻이 다르다 | hard / hardly, late / lately, advice / advise |
| `collocation` | 함께 쓰는 말이 헷갈리는 단어 | 한국어로는 같은 말인데 영어에서 짝지어 쓰는 단어가 정해져 있다(D34). 빈칸형 위주 | make / do (a mistake), heavy / strong (rain), say / tell (the truth) |

### 2.1 기존 카테고리와의 대응

| 기존 | 새 코드 | 비고 |
|---|---|---|
| 철자 유사 | `spelling` | |
| 접미사 혼동, 형태 유사 | `affix` | 하나로 합쳤다 |
| 발음 유사 | `sound` | |
| 의미 및 뉘앙스 혼동 | `nuance` | economic / economical처럼 어근이 같으면 `affix`가 1차 원인이다 |
| 반대 의미 혼동 | `polarity` | increase / decrease 같은 단순 반의어는 대상이 아니다. 뜻을 반대로 착각하는 단어만 다룬다 |
| 콩글리시 및 한국식 의미 착각 | `konglish` | |
| 다의어 혼동, 문맥에 따른 의미 혼동 | `polysemy` | 하나로 합쳤다. 문맥 제시가 필수다 |
| 품사 혼동 | `pos` | |

### 2.2 1차 원인 결정 규칙

그룹마다 1차 원인을 하나만 정한다. 2차 원인은 0~2개 붙일 수 있다. 여러 원인이 해당하면 위에서부터 먼저 맞는 것을 고른다.

1. 한국에서 쓰는 뜻과 다른 것이 핵심이면 `konglish`
2. 뜻을 반대로 짐작하는 것이 핵심이면 `polarity`
3. 한 단어의 여러 뜻 사이의 혼동이면 `polysemy`
4. 품사 차이가 핵심이면 `pos`
5. 같은 어근에 접두사만 다르면 `prefix`, 접미사(끝)가 다르면 `affix`
6. 발음이 같거나 거의 같으면 `sound`
7. 어근이 다른데 철자가 비슷하면 `spelling`
8. 형태는 다른데 한국어 뜻이 겹치면 `nuance`. 단, 뜻은 같은데 어느 단어와 짝지어 쓰는지가 핵심이면 `collocation`

`nuance`는 범위가 넓어지기 쉽다. "안다고 착각하는 단어"인지가 불분명하면 싣지 않는다.

## 3. 문제 유형 (2종)

| 코드 | 이름 | 묻는 방식 | 쓰는 경우 |
|---|---|---|---|
| `meaning_choice` | 뜻 고르기 | 영단어(필요하면 문맥 문장)를 보고 한국어 뜻 4개 중 하나를 고른다 | 기본. 한국어 뜻으로 구분이 명확할 때 |
| `cloze_choice` | 빈칸형 | 빈칸이 있는 영어 문장에 맞는 영단어 4개 중 하나를 고른다 | 한국어 뜻이 겹쳐 뜻 고르기로 정답이 하나로 갈리지 않을 때 |

- 뜻 고르기가 중심이다. 전체 문제의 70% 이상을 뜻 고르기로 유지한다.
- `nuance` 그룹은 빈칸형을 기본으로 한다.
- `polysemy` 그룹의 뜻 고르기는 문맥 문장이 필수다.

## 4. 난이도

난이도는 문제의 속성이다. 기본값은 그룹에서 물려받는다.

| 코드 | 이름 | 기준 |
|---|---|---|
| `basic` | 초급 | 중학교~고1 수준 단어. 대부분의 성인이 본 적 있다 |
| `intermediate` | 중급 | 수능, 토익 수준 단어 |
| `advanced` | 고급 | 그 이상. 공무원, 편입, 원서 독해 수준 |

- 판정 대상은 타깃 단어와 혼동 상대 중 **더 어려운 쪽**이다.
- 참고 자료로 쓸 수 있는 어휘 목록은 [10_data_sources_license.md](10_data_sources_license.md)에서 허용된 것만 쓴다. 현재는 CEFR-J, NGSL, wordfreq를 참조만 할 수 있고 등급을 앱에 넣지 않는다.
- 목록은 참고일 뿐이다. 최종 판정은 사람 검수자가 한다.
- PoC에서 실제 오답률을 얻을 방법이 없으므로, 출시 후 오류 신고와 자체 풀이 결과로 조정한다.

## 5. 데이터 구조

### 5.1 파일 구성

원본(검수 이력 포함)과 앱 번들(승인본만)을 분리한다.

```
content/                       ← 원본. 앱에 넣지 않는다
├─ words.json                  ← 단어 사전
├─ groups/g_0001.json          ← 그룹 1개 + 그 그룹의 문제 + 이력
└─ candidates.jsonl            ← 후보 목록 (그룹이 되기 전)

assets/data/                   ← 앱 번들. 내보내기 스크립트가 생성한다
├─ manifest.json               ← 데이터 버전, 스키마 버전, 건수, 해시
├─ words.json
├─ groups.json
└─ questions.json
```

- 그룹 하나를 파일 하나로 두는 이유: 변경 이력을 그룹 단위로 보기 쉽고, 검수 단위와 일치한다.
- 앱 번들에는 `struct_passed` 상태의 문제와 그 문제가 참조하는 그룹·단어만 들어간다(D26으로 변경, 사람 승인 없음). 이력 필드는 제거한다.

### 5.2 ID 규칙

| 대상 | 형식 | 예 |
|---|---|---|
| 단어 | `w_` + 소문자 표제어 | `w_momentous` |
| 뜻 | 단어 안에서 `s1`, `s2` … | `w_fine#s2` |
| 그룹 | `g_` + 4자리 번호 | `g_0012` |
| 문제 | 그룹 ID + `_m`(뜻 고르기) 또는 `_c`(빈칸형) + 번호 | `q_0012_m1`, `q_0012_c1` |
| 선택지 | 문제 안에서 `a`~`d` | `a` |

- ID는 한 번 배포되면 바꾸거나 재사용하지 않는다. 앱의 풀이 기록이 문제 ID와 선택지 ID를 참조한다.
- 철자가 같은 다른 단어(동형이의어)는 `w_lead_1`, `w_lead_2`처럼 번호를 붙인다.

### 5.3 단어 (`words.json`)

```json
{
  "id": "w_momentous",
  "lemma": "momentous",
  "senses": [
    { "id": "s1", "pos": "adj", "ko": "중대한", "note": "사건·결정이 매우 중요함" }
  ],
  "ipa": { "us": null, "uk": null, "source": null },
  "levelHint": null,
  "refs": [
    { "source": "oewn", "checked": "pos", "accessedAt": "2026-12-11" }
  ]
}
```

| 필드 | 필수 | 설명 |
|---|---|---|
| `id`, `lemma` | 예 | |
| `senses[]` | 예 | 앱에서 쓰는 뜻만 담는다. 사전처럼 모든 뜻을 담지 않는다 |
| `senses[].pos` | 예 | `n`, `v`, `adj`, `adv`, `prep`, `conj`, `etc` |
| `senses[].ko` | 예 | 직접 쓴 한국어 대표 뜻. 사전 문구를 옮기지 않는다 |
| `senses[].note` | 아니오 | 구분에 도움이 되는 짧은 설명 |
| `ipa` | 아니오 | 번들 가능한 출처에서 얻은 경우에만 채운다. `source`에 출처 코드를 적는다 |
| `levelHint` | 아니오 | 참고 어휘 목록의 등급. 원본에만 두고 앱 번들로 내보내지 않는다 |
| `refs[]` | 예 | 사실 확인에 쓴 자료와 확인한 항목 |

### 5.4 그룹 (`groups/g_XXXX.json`)

```json
{
  "id": "g_0012",
  "title": "momentary / momentous",
  "members": ["w_momentary#s1", "w_momentous#s1"],
  "primaryCause": "affix",
  "secondaryCauses": [],
  "difficulty": "intermediate",
  "confusionReason": "둘 다 moment에서 나왔고 끝만 다르다. -ary는 '순간의', -ous는 '중요한' 쪽으로 뜻이 갈렸다.",
  "comparison": [
    { "member": "w_momentary#s1", "point": "아주 짧은 시간 동안의" },
    { "member": "w_momentous#s1", "point": "결과가 큰, 역사적으로 중요한" }
  ],
  "candidate": { "foundIn": ["own"], "note": "수능 빈출 혼동 어휘" },
  "status": "approved",
  "questions": [ ... ],
  "history": { ... }
}
```

| 필드 | 필수 | 설명 |
|---|---|---|
| `members[]` | 예 | 2~4개. `단어ID#뜻ID`. `polysemy` 그룹은 같은 단어의 서로 다른 뜻이 멤버다 |
| `primaryCause` | 예 | 2절의 코드 |
| `secondaryCauses[]` | 아니오 | 0~2개 |
| `confusionReason` | 예 | 왜 헷갈리는지. 해설 화면에 나온다 |
| `comparison[]` | 예 | 멤버마다 한 줄. 혼동 단어 비교 화면에 나온다 |
| `candidate` | 예 | 이 그룹을 어디서 찾았는지([12_content_pipeline.md](12_content_pipeline.md) 2절) |
| `status` | 예 | 5.6절 |

### 5.5 문제

뜻 고르기:

```json
{
  "id": "q_0012_m1",
  "type": "meaning_choice",
  "target": "w_momentous#s1",
  "context": null,
  "options": [
    { "id": "a", "text": "중대한", "isAnswer": true, "from": "w_momentous#s1",
      "rationale": "정답. 매우 중요한 사건이나 결정에 쓴다." },
    { "id": "b", "text": "순간적인", "isAnswer": false, "from": "w_momentary#s1",
      "rationale": "momentary의 뜻이다." },
    { "id": "c", "text": "추진력 있는", "isAnswer": false, "from": null,
      "rationale": "momentum(추진력)에서 떠올리기 쉬운 오답이다." },
    { "id": "d", "text": "기념하는", "isAnswer": false, "from": null,
      "rationale": "memorial과 섞어 떠올리기 쉬운 오답이다." }
  ],
  "explanation": "momentous는 결과가 크고 중요한 일에 쓴다. 철자가 닮은 momentary는 '순간적인'이다.",
  "example": {
    "en": "Moving abroad was a momentous decision for the whole family.",
    "ko": "해외로 이주하는 것은 온 가족에게 중대한 결정이었다.",
    "surface": "momentous"
  },
  "difficulty": "intermediate",
  "rev": 1,
  "status": "approved"
}
```

빈칸형:

```json
{
  "id": "q_0031_c1",
  "type": "cloze_choice",
  "target": "w_affect#s1",
  "stem": { "en": "Lack of sleep can ____ your concentration.",
            "ko": "수면 부족은 집중력에 영향을 줄 수 있다." },
  "options": [
    { "id": "a", "text": "affect", "isAnswer": true,  "from": "w_affect#s1", "rationale": "..." },
    { "id": "b", "text": "effect", "isAnswer": false, "from": "w_effect#s1", "rationale": "..." },
    { "id": "c", "text": "infect", "isAnswer": false, "from": null, "rationale": "..." },
    { "id": "d", "text": "defect", "isAnswer": false, "from": null, "rationale": "..." }
  ],
  "explanation": "...",
  "example": null,
  "difficulty": "basic",
  "rev": 1,
  "status": "drafted"
}
```

| 필드 | 필수 | 설명 |
|---|---|---|
| `type` | 예 | `meaning_choice` 또는 `cloze_choice` |
| `target` | 예 | 정답이 되는 `단어ID#뜻ID` |
| `context` | 조건부 | 뜻 고르기에서 타깃 단어가 들어간 영어 문장. `polysemy` 그룹은 필수 |
| `stem` | 조건부 | 빈칸형 필수. `en`에 `____`가 정확히 한 번 나온다. `ko`는 해설에서만 보여 준다 |
| `options[]` | 예 | 정확히 4개. `isAnswer`가 참인 것은 정확히 1개 |
| `options[].from` | 아니오 | 그 선택지가 어느 단어의 뜻(또는 어느 단어)에서 왔는지. 지어낸 오답이면 `null` |
| `options[].rationale` | 예 | 선택지별 해설 |
| `explanation` | 예 | 핵심 해설 |
| `example` | 조건부 | 뜻 고르기 필수. 직접 쓴 예문과 번역. `surface`는 예문 속 타깃 단어의 실제 형태 |
| `rev` | 예 | 내용이 바뀔 때마다 1 증가 |
| `status` | 예 | 5.6절 |

### 5.6 상태

```
candidate → drafted → struct_passed → cross_reviewed → human_review → approved
                ↑           │                │               │
                └───────────┴── needs_revision ←─────────────┤
                                                             └→ rejected
approved → retired   (배포 후 폐기)
```

| 상태 | 뜻 |
|---|---|
| `candidate` | 후보로 수집됨 |
| `drafted` | 초안 생성됨 |
| `struct_passed` | 구조 검증 통과 |
| `cross_reviewed` | 교차 검수 완료 (일치 또는 불일치 표시 포함) |
| `human_review` | 사람 검수 대기 또는 진행 중 |
| `needs_revision` | 수정 필요. 수정하면 `rev`를 올리고 `drafted`로 돌아간다 |
| `approved` | 사람이 최종 승인함. D26 이후 앱 포함 조건이 아니다(`struct_passed`가 들어간다) |
| `rejected` | 탈락. 사유 코드를 남기고 보존한다 |
| `retired` | 배포 후 폐기. ID는 재사용하지 않는다 |

승인된 문제의 내용을 한 글자라도 바꾸면 `rev`를 올리고 `drafted`로 되돌린다. 재승인 전에는 앱에 들어가지 않는다.

### 5.7 이력 (`history`)

문제마다 다음을 기록한다. 앱 번들에는 넣지 않는다.

```json
{
  "q_0012_m1": {
    "generation": { "by": "claude", "model": "모델 ID", "promptVersion": "gen-v1", "at": "2026-12-20" },
    "sources": [
      { "source": "oewn", "checked": "품사, 뜻 범위", "accessedAt": "2026-12-20" },
      { "source": "wiktionary", "checked": "드문 뜻 유무", "accessedAt": "2026-12-20" }
    ],
    "structCheck": { "rev": 1, "passed": true, "toolVersion": "0.1.0", "at": "2026-12-20" },
    "reviews": [
      { "rev": 1, "by": "codex", "model": "모델 ID", "promptVersion": "rev-v1",
        "blindAnswer": "a", "blindMatch": true, "flags": [], "notes": "", "at": "2026-12-21" },
      { "rev": 1, "by": "human", "reviewer": "검수자 ID", "verdict": "approve",
        "rejectCodes": [], "notes": "", "seconds": 140, "at": "2026-12-22" }
    ],
    "revisions": [
      { "rev": 1, "at": "2026-12-20", "by": "claude", "summary": "최초 생성" }
    ],
    "approval": { "rev": 1, "by": "검수자 ID", "at": "2026-12-22", "dataVersion": "0.1.0" },
    "reports": []
  }
}
```

- `sources[].source`는 [10_data_sources_license.md](10_data_sources_license.md)의 출처 코드만 쓴다.
- `reviews[]`는 지우지 않고 쌓는다. 어느 `rev`에 대한 검수인지 항상 적는다.
- `reports[]`에는 출시 후 사용자 오류 신고를 연결한다.

### 5.8 매니페스트 (`manifest.json`)

```json
{
  "schemaVersion": 1,
  "dataVersion": "0.1.0",
  "builtAt": "2026-12-22",
  "counts": { "words": 120, "groups": 50, "questions": 100 },
  "sha256": { "words.json": "...", "groups.json": "...", "questions.json": "..." }
}
```

데이터 버전 규칙: 구조가 바뀌면 첫째 자리, 문제가 추가·폐기되면 둘째 자리, 기존 문제의 내용 수정이면 셋째 자리를 올린다.

## 6. 정답 위치

- 데이터에는 선택지 순서를 저장하지 않는다. 앱이 출제할 때마다 섞는다.
- 오늘의 5문제는 날짜와 문제 ID로 정한 고정 순서로 섞는다. 같은 날 모든 기기에서 같은 순서가 나오게 하기 위해서다.
- 섞기 결과가 네 위치에 고르게 분포하는지는 앱의 단위 테스트로 검증한다.
- 풀이 기록에는 선택지 ID를 저장한다. 화면상의 번호는 저장하지 않는다.

## 7. 구조 검증 규칙

스크립트가 자동으로 검사하는 항목이다. 의미 검증은 포함하지 않는다.

| 번호 | 규칙 |
|---|---|
| V01 | 모든 ID가 형식에 맞고 중복이 없다 |
| V02 | `target`, `members`, `from`이 가리키는 단어와 뜻이 존재한다 |
| V03 | 선택지는 정확히 4개, 정답은 정확히 1개다 |
| V04 | 선택지 문구가 서로 다르다 (공백·조사 차이만 있는 경우 포함) |
| V05 | 오답 중 최소 1개는 `from`이 같은 그룹의 다른 멤버다 |
| V06 | 뜻 고르기의 정답 문구가 타깃 뜻의 `ko`와 일치한다 |
| V07 | 빈칸형의 `stem.en`에 `____`가 정확히 한 번 있다 |
| V08 | 빈칸형의 선택지는 영어 단어이고, 그룹 멤버가 2개 이상 포함된다 |
| V09 | 뜻 고르기의 `example.en`에 `surface`가 들어 있다 |
| V10 | `polysemy` 그룹의 뜻 고르기에 `context`가 있다 |
| V11 | 길이 제한: 한국어 선택지 18자, 영어 문장 120자, 핵심 해설 200자 이내 |
| V12 | 같은 타깃·같은 유형의 문제가 그룹 안에 중복되지 않는다 |
| V13 | 다른 그룹에 같은 멤버 조합이 없다 |
| V14 | 표제어가 Open English WordNet(`oewn`)에 존재한다. 없으면 경고로 표시하고 사람이 확인한다 |
| V15 | 상태 전이가 5.6절의 흐름을 따른다. `approved`에는 같은 `rev`의 구조 검증 통과, Codex 검수, 사람 승인 기록과 참조 자료 2개 이상이 있다 |
| V16 | `sources[].source`가 허용된 출처 코드다 |

V11의 길이 값은 초기값이다. PART 2에서 화면 설계가 확정되면 조정한다.
