# 10. 데이터 출처와 라이선스

> 기준 문서는 [MASTER_PLAN.md](MASTER_PLAN.md)다.
> 확인일: 2026-12-11. 이 문서는 법률 자문이 아니다.

## 1. 확인 방법과 표기

- 각 자료의 라이선스·약관 원문(웹 페이지, 저장소의 라이선스 파일, 배포 파일 안의 라이선스)을 직접 내려받아 읽었다. 검색 요약이나 2차 자료는 근거로 쓰지 않았다.
- 인용문은 원문에서 가져온 것이다.
- 원문에서 확인하지 못한 것은 **미확인**으로 적었다. 추정으로 채우지 않았다.
- 약관은 바뀔 수 있다. 출시 전에 다시 확인한다(7절).

| 표기 | 뜻 |
|---|---|
| 가능 | 원문이 허용한다 |
| 조건부 | 원문이 조건을 붙여 허용한다 |
| 불가 | 원문이 금지하거나, 별도 허락·계약을 요구한다 |
| 미확인 | 원문에서 해당 내용을 확인하지 못했다 |
| 조항 없음 | 원문을 읽었으나 관련 조항을 찾지 못했다 |

## 2. 이 프로젝트의 사용 분류

| 분류 | 뜻 |
|---|---|
| **번들 가능** | 가공해 앱에 넣을 수 있다. 고지 의무를 지킨다 |
| **참조만** | 사실 확인에만 쓴다. 문구를 옮기지 않고 앱에 넣지 않는다 |
| **보류** | 확인되지 않은 항목이 있어 쓰지 않는다. 확인되면 재분류한다 |
| **사용 금지** | 번들도 참조도 하지 않는다 |

### 2.1 분류 결과

| 출처 코드 | 자료 | 분류 | 용도 |
|---|---|---|---|
| `own` | 직접 작성 | — | 한국어 뜻, 해설, 예문, 번역, 혼동 그룹 선정 |
| `cmudict` | CMUdict | 번들 가능 | 미국식 발음 (기호 변환 후) |
| `britfone` | Britfone | 번들 가능 (주의 있음) | 영국식 발음 |
| `oewn` | Open English WordNet | 번들 가능 | 단어 존재·품사 확인. 실제로는 검증에만 쓰고 번들하지 않는다 |
| `wordnet` | Princeton WordNet | 번들 가능 | `oewn`의 보조 |
| `gngram` | Google Books Ngram | 번들 가능 | 현재 쓸 계획 없음 |
| `wiktionary` | English Wiktionary, kaikki.org | 참조만 | 뜻 범위, 드문 뜻, 발음, 어원 확인 |
| `wikipedia` | Wikipedia | 참조만 | 혼동 단어 후보 착안 |
| `krdict` `opendict` `stdict` | 국립국어원 사전 3종 | 참조만 | 한국어 표현 확인 |
| `ngsl` | NGSL | 참조만 | 난이도 참고 |
| `wordfreq` | wordfreq 데이터 | 참조만 | 난이도 참고 (작업 중에만 사용) |
| `languagetool` | LanguageTool confusion set | 참조만 | 혼동 단어 후보 착안 |
| `tatoeba` | Tatoeba 문장 | 참조만 | 용례 확인. 예문은 직접 쓴다 |
| `cefrj` | CEFR-J Wordlist | 참조만 (번들은 보류) | 난이도 참고 |
| `moe2022` | 교육부 2022 기본 어휘 | 보류 | — |
| `subtlex` | SUBTLEX-US | 보류 | — |
| — | ipa-dict 영국판 | 사용 금지 | GPL 3.0 |
| — | Oxford 3000/5000 | 사용 금지 | — |
| — | Merriam-Webster, Oxford, Cambridge 사전과 API | 사용 금지 | — |
| — | 네이버 사전, 다음 사전, 네이버 검색 API | 사용 금지 | — |

**앱에 들어가는 제3자 데이터는 발음 기호뿐이다.** 뜻, 해설, 예문, 번역, 난이도, 혼동 그룹은 모두 직접 작성한다. 난이도 참고 등급(`levelHint`)은 원본에만 두고 앱 번들로 내보내지 않는다.

## 3. 자료별 확인 결과

열 순서: ① 상업적 이용 ② 원본 재배포 ③ 가공 데이터 재배포 ④ 출처 표기 의무 ⑤ 동일조건변경허락 의무 ⑥ 참조·검증 용도 제한

### 3.1 번들 가능으로 분류한 자료

| 자료 | 라이선스 | ① | ② | ③ | ④ | ⑤ | ⑥ |
|---|---|---|---|---|---|---|---|
| CMUdict | BSD 계열 | 가능 | 조건부 | 조건부 | 있음 | 없음 | 조항 없음 |
| Britfone | MIT | 가능 | 조건부 | 조건부 | 있음 | 없음 | 조항 없음 |
| Open English WordNet | CC BY 4.0 + WordNet 라이선스 | 가능 | 가능 | 가능 | 있음 | 없음 | 조항 없음 |
| Princeton WordNet 3.0/3.1 | WordNet 라이선스 | 가능 | 조건부 | 조건부 | 있음 | 없음 | 조항 없음 |
| Google Books Ngram | CC BY 3.0 | 가능 | 조건부 | 조건부 | 있음 | 없음 | 조항 없음 |

**CMUdict**
- 근거: "Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met"
- 조건: "Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution."
- 고지문: "Copyright (C) 1993-2015 Carnegie Mellon University. All rights reserved."
- 원문: https://raw.githubusercontent.com/cmusphinx/cmudict/master/LICENSE
- 실무: 표기가 ARPABET이라 발음 기호로 변환해야 한다. 미국식 발음만 있다.

**Britfone**
- 근거: "to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software"
- 조건: "The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software."
- 고지문: "Copyright (c) 2017 by Jose Llarena"
- 원문: 저장소에 `LICENSE` 파일이 없고 README의 "MIT License (MIT)" 절에 전문이 있다. https://raw.githubusercontent.com/JoseLlarena/Britfone/master/README.md
- 주의: 이전 조사에서 README가 상용 사전을 참고해 만들었다고 밝힌 것으로 보고됐다. 이번 원문 확인에서는 이 부분을 다시 확인하지 않았다. 영국식 발음을 넣기로 결정할 때 README를 다시 읽고 판단한다.

**Open English WordNet**
- 근거: "This work is licensed under a Creative Commons Attribution 4.0 International License."
- 표기 대상: "You may share and adapt this resource providing attribution is given to both Princeton WordNet and the Open English Wordnet team."
- 원문: https://raw.githubusercontent.com/globalwordnet/english-wordnet/main/LICENSE.md
- 실무: 검증 스크립트가 단어 존재와 품사를 대조하는 데 쓴다. 앱에는 넣지 않으므로 앱 내 고지 대상이 아니다.

**Princeton WordNet**
- 근거: "Permission to use, copy, modify and distribute this software and database and its documentation for any purpose and without fee or royalty is hereby granted"
- 조건: 저작권 고지와 면책 문구를 모든 사본에 포함한다. "The name of Princeton University or Princeton may not be used in advertising or publicity pertaining to distribution of the software and/or database."
- 원문: 공식 페이지는 접속이 거부됐다(403). 배포 파일 안의 라이선스와 보존 사본으로 확인했다. https://web.archive.org/web/20250107113944/https://wordnet.princeton.edu/license-and-commercial-use

**Google Books Ngram**
- 근거: "This compilation is licensed under a Creative Commons Attribution 3.0 Unported License."
- 원문: https://storage.googleapis.com/books/ngrams/books/datasetsv3.html

### 3.2 참조만으로 분류한 자료

| 자료 | 라이선스 | ① | ② | ③ | ④ | ⑤ | ⑥ |
|---|---|---|---|---|---|---|---|
| English Wiktionary | CC BY-SA 4.0 + GFDL | 가능 | 조건부 | 조건부 | 있음 | **있음** | 조건부 |
| kaikki.org 추출 데이터 | Wiktionary와 동일 | 가능 | 조건부 | 조건부 | 있음 | **있음** | 조항 없음 |
| Wikipedia | CC BY-SA 4.0 | 가능 | 조건부 | 조건부 | 있음 | **있음** | 조건부 |
| 국립국어원 사전 3종 | CC BY-SA 2.0 KR | 가능 | 조건부 | 조건부 | 있음 | **있음** | 조건부 |
| NGSL | CC BY-SA 4.0 | 가능 | 조건부 | 조건부 | 있음 | **있음** | 조항 없음 |
| wordfreq 데이터 | CC BY-SA 4.0 | 조건부 | 조건부 | 조건부 | 있음 | **있음** | 조항 없음 |
| LanguageTool confusion set | LGPL 2.1 이상 | 조건부 | 조건부 | 조건부 | 있음 | **있음** | 조항 없음 |
| Tatoeba 문장 | CC BY 2.0 FR (일부 CC0) | 조건부 | 조건부 | 조건부 | 있음 | 없음 | 조건부 |
| CEFR-J Wordlist | 자체 조건 | 조건부 | **미확인** | 조건부 | 있음 | 없음 | 조항 없음 |

**English Wiktionary, kaikki.org**
- 근거: "Permission is granted to copy, distribute and/or modify the text of all Wiktionary entries under the terms of the Creative Commons Attribution-ShareAlike 4.0 International License, and the GNU Free Documentation License"
- 동일조건: "When modifying or making additions to text that you have obtained from a Project Website, you agree to license the modified or added content under CC BY-SA 4.0 or later"
- 자동 접근 제한: "Engaging in automated uses of the Project Websites that are abusive or disruptive of the services" 금지.
- kaikki.org: "This data is made available under the same licenses as Wiktionary - both CC-BY-SA and GFDL."
- 원문: https://en.wiktionary.org/wiki/Wiktionary:Copyrights , https://foundation.wikimedia.org/wiki/Policy:Terms_of_Use , https://kaikki.org/dictionary/
- 실무: 대량으로 확인할 때는 사이트를 긁지 않고 배포 파일을 쓴다.

**Wikipedia**
- 근거: "Text is available under the Creative Commons Attribution-ShareAlike 4.0 License; additional terms may apply."
- 실무: 어떤 단어끼리 혼동되는지만 참고한다. 설명문은 옮기지 않는다.

**국립국어원 한국어기초사전, 우리말샘, 표준국어대사전**
- 근거: "‘크리에이티브 커먼즈 저작자표시-동일조건변경허락 2.0 대한민국 라이선스’ 가 적용되는 본 누리집의 자료는 누구나 상업적 용도까지 포함하여 자유롭게 이용할 수 있으며"
- 동일조건: "자료를 변경하여 새로운 저작물을 만들 때, 그 저작물도 동일한 라이선스로 배포해야 합니다."
- 예외: 발음 등 다중 매체 파일은 파일별 조건을 따른다. 출전이 있는 용례는 원저작권자의 허락이 필요하다(우리말샘, 통합 누리집).
- 통합 이용 약관의 회원 금지 행위에 "누리집 서비스를 이용하여 상품을 판매하거나 기타 영리 활동을 하는 행위"가 있다. 이 조항이 자료의 CC 라이선스 이용과 어떤 관계인지는 미확인이다.
- 오픈 API는 인증키가 필요하고, 한국어기초사전은 하루 5만 건 한도가 있다. 나머지 두 사전의 한도는 미확인이다.
- 원문: https://krdict.korean.go.kr/kor/kboardPolicy/copyRightTermsInfo , https://opendict.korean.go.kr/service/copyrightPolicy , https://kdict.korean.go.kr/info/copyright
- 실무: 한국어→영어 방향 사전이라 영단어의 한국어 뜻을 가져올 수는 없다. 한국어 표현의 뜻과 쓰임을 확인하는 데 쓴다.

**NGSL**
- 근거: "New General Service List by Browne, C., Culligan, B., and Phillips, J. is licensed under a Creative Commons Attribution-ShareAlike 4.0 International License."
- 원문: https://www.newgeneralservicelist.com/new-general-service-list
- 이전 보고서에서 미확인이던 정확한 라이선스 유형을 이번에 확인했다.

**wordfreq 데이터**
- 코드는 Apache 2.0, 데이터는 CC BY-SA 4.0이다.
- 변환 제한: "Can I convert wordfreq to a more convenient form for my purposes, like a CSV file? No. The CSV format does not have any space for attribution or license information"
- 원문: https://raw.githubusercontent.com/rspeer/wordfreq/master/NOTICE.md
- 실무: 작업 중 난이도 참고로만 쓴다. 빈도값을 원본이나 앱에 저장하지 않는다.

**LanguageTool confusion set**
- 근거: "License: GNU Lesser General Public License as published by the Free Software Foundation; either version 2.1 of the License, or (at your option) any later version."
- 원문: 파일 헤더. https://github.com/languagetool-org/languagetool
- LGPL 본문의 세부 조항은 개별 확인하지 않았다. 번들하지 않으므로 영향이 없다.

**Tatoeba 문장**
- 근거: "We are not generally opposed to using our content for commercial purposes. However, this choice depends primarily on contributors."
- 조건: "using, reusing, modifying and distributing the sentence is only allowed if the name of the author is cited."
- 오디오는 기여자마다 라이선스가 다르다. 쓰지 않는다.
- 원문: https://tatoeba.org/en/terms_of_use , https://tatoeba.org/en/downloads
- 실무: 예문은 직접 쓰기로 했으므로 번들하지 않는다.

**CEFR-J Wordlist**
- 근거(영어판): "the list can be used for both research and commercial purposes with a proper acknowledgement of the source."
- 가공: 일본어판에 개변해 다른 어휘표를 만들어도 되지만 반드시 인용해야 한다는 문장이 있다. 개변본의 재배포를 직접 언급한 문장은 없다.
- **확인되지 않은 점 두 가지**
  - 원본을 그대로 재배포해도 되는지 명시한 문장이 없다.
  - 상업 이용의 비용 단서가 두 판에서 다르다. 일본어판은 "감수 등을 하는 경우에는" 비용을 청구한다고 적었고, 영어판은 그 한정 없이 "In the case of commercial use, the necessary expenses will be charged after separate consultation."이라고 적었다.
- 표기 형식(영어): "The CEFR-J Wordlist Version 1.6. Compiled by Yukio Tono, Tokyo University of Foreign Studies. Retrieved from http:XXX on dd/mm/yy."
- 원문: https://www.cefr-j.org/download.html , https://www.cefr-j.org/download_eng.html
- 결정: 난이도 판단의 참고로만 쓰고, 등급을 앱에 넣지 않는다. 번들이 필요해지면 배포처에 문의한 뒤 재분류한다. **이전 보고서의 "번들 가능" 분류를 변경했다.**

### 3.3 보류로 분류한 자료

**교육부 2022 개정 교육과정 영어과 기본 어휘**
- 교육부 고시 제2022-33호 게시물은 확인했다. 첨부 파일을 열지 않아 영어과 별책에 기본 어휘 목록이 들어 있는지는 미확인이다.
- 게시물에 공공누리 유형 표시가 없다. 교육부 저작권 정책은 "공공누리가 부착되지 않은 자료들을 이용하고자 할 경우에는 공공저작물 실무담당자와 사전에 협의하여 주시기 바랍니다"라고 안내한다.
- 국가교육과정정보센터의 저작권 정책은 공공누리 제2유형(상업적 이용 금지)을 언급한다. 다만 해당 목록 페이지의 유형 표시는 화면에 나타나지 않는 상태였다.
- 저작권법 제7조는 "국가 또는 지방자치단체의 고시ㆍ공고ㆍ훈령 그 밖에 이와 유사한 것"을 보호받지 못하는 저작물로 정한다. 이 목록에 적용되는지는 판단하지 않았다.
- 6개 항목 모두 미확인이다. 교육부에 문의하기 전까지 쓰지 않는다.
- 원문: https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&boardSeq=93458&lev=0&m=040401 , https://www.law.go.kr/법령/저작권법/제7조

**SUBTLEX-US**
- 현 배포 페이지에 이용 조건 문구가 없다. 6개 항목 모두 미확인이다.
- wordfreq 문서에 저자에게 이메일로 허락을 받았다는 진술이 있으나, 그것은 wordfreq에 대한 개별 허락이다.
- 쓰지 않는다.

### 3.4 사용 금지로 분류한 자료

| 자료 | 근거가 된 원문 |
|---|---|
| ipa-dict 영국판 | README가 출처를 "ipacards by @leoboiko (GPL 3.0)"으로 표기한다 |
| Merriam-Webster API | 무료 약관의 조건: "Your website or application is non-commercial". 금지: "use the Service for commercial use" |
| Merriam-Webster 웹사이트 | "only for your personal, non-commercial use", "You may not use data mining, robots, screen scraping" |
| Oxford Dictionaries API | "You will not cache, store, or save Content." 광고 수익도 상업적 이용으로 정의한다 |
| Oxford Learner's Dictionaries 웹사이트 | "You agree not to use the Products for any commercial, business or re-sale purposes" |
| Oxford 3000/5000 | 목록 전용 라이선스가 없고 사이트 고지는 "no materials may otherwise be copied, modified, published, broadcast or otherwise distributed without our prior written permission" |
| Cambridge 웹사이트 | "Only use the Site and its content for personal, non-commercial purposes." 긁어 모으거나 저장해 데이터베이스를 만드는 행위 금지 |
| Cambridge Dictionary API | 약관 원문을 열지 못했다(**미확인**). 보존 사본의 안내: "we do not provide free access to our API for research or prototyping purposes" |
| 네이버 이용약관 | 사전 허락 없는 자동화 수단 이용 금지 |
| 네이버 검색 API | 금지: "데이터(그 가공 또는 파생물도 포함하며 이하 같음)를 복사, 저장 또는 캐싱하는 행위", "검색 API 서비스를 활용하여 수익을 얻는 행위" |
| 다음 사전 | 금지: "회사의 서비스 정보를 이용하여 얻은 정보를 회사의 사전 승낙 없이 복제 또는 유통시키거나 상업적으로 이용하는 행위" |

이 사전들의 약관은 개인적·비상업적 이용만 허용하는 문구를 담고 있다. 상용 앱의 콘텐츠를 만드는 데 참조하는 것이 그 범위에 드는지 확인하지 못했으므로, 콘텐츠 작성과 검수의 참조 자료 목록에서 제외한다.

## 4. 플랫폼 음성 합성(TTS)

| 대상 | 확인 결과 |
|---|---|
| Apple Developer Program License Agreement | 음성 합성 관련 조항을 찾지 못했다 |
| AVSpeechSynthesizer 문서 | 라이선스나 상업적 이용 제한 문구를 찾지 못했다 |
| iOS 소프트웨어 사용권 | Personal Voice를 개인적·비상업적 용도로 제한하는 조항이 있다. 일반 시스템 음성에 대한 조항은 찾지 못했다 |
| Android TextToSpeech 문서 | 이용 제한 문구를 찾지 못했다 |
| Google 음성 엔진 전용 약관 | 문서를 찾지 못했다 (**미확인**) |
| 기기 제조사 음성 엔진 약관 | 확인하지 않았다 (**미확인**) |

- 앱에서 실시간으로 호출하는 용도를 제한하는 조항은 찾지 못했다. 허용한다는 명시 조항도 찾지 못했다.
- 결정: 실시간 호출만 쓴다. 합성 음성을 파일로 만들어 앱에 넣지 않는다. Personal Voice 기능은 쓰지 않는다.

## 5. 앱 내 고지

설정의 "데이터 출처 및 라이선스" 화면에 넣을 내용이다. 실제로 번들한 자료만 고지한다.

| 번들 자료 | 고지 내용 |
|---|---|
| CMUdict (발음 기호를 넣는 경우) | 저작권 고지문, 조건 목록, 면책 문구 전문 |
| Britfone (영국식 발음을 넣는 경우) | MIT 저작권 고지와 허가 문구 전문 |
| 앱이 쓰는 오픈소스 패키지 | Flutter의 라이선스 화면 |

현재 계획대로면 고지 대상은 CMUdict와 오픈소스 패키지다.

## 6. 직접 작성 원칙

- 한국어 뜻, 해설, 예문, 번역은 모두 직접 쓴다.
- 참조 자료에서는 사실(품사, 뜻의 범위, 쓰임)만 확인한다. 정의문과 예문의 문구를 옮기거나 바꿔 쓰지 않는다.
- 한 자료만 보고 쓰지 않는다. 서로 다른 자료 2개 이상으로 확인한다.
- 특정 목록의 선정과 순서를 통째로 따르지 않는다. 혼동 그룹은 직접 선정한다.
- 동일조건변경허락 자료의 문구가 섞여 들어가지 않도록, 참조 자료의 내용을 원본 파일에 붙여 넣지 않는다.

**이 접근의 근거에 대한 한계**: 참조만으로 분류한 자료의 라이선스 원문에서, 내용을 읽고 사실을 확인하는 행위 자체를 제한하는 조항은 찾지 못했다(자동 접근 제한은 있다). 사실만 확인하고 문구를 옮기지 않는 사용이 동일조건변경허락 의무를 지지 않는다는 것은 이 프로젝트의 해석이며, 법률 전문가의 확인을 받지 않았다.

## 7. 미확인 사항과 출시 전 확인

- [ ] 교육부 기본 어휘 목록: 첨부 파일 내용 확인, 교육부 담당자에게 이용 조건 문의
- [ ] CEFR-J: 원본 재배포 가능 여부, 상업 이용 비용 단서의 정확한 범위 (번들이 필요해질 때)
- [ ] Britfone: README의 출처 설명 재확인 (영국식 발음을 넣기로 할 때)
- [ ] ipa-dict 미국판: 바탕이 된 CMUdict의 조건이 함께 적용되는지 (쓰기로 할 때. 현재는 CMUdict를 직접 쓴다)
- [ ] 국립국어원 통합 약관의 영리 활동 금지 조항과 CC 라이선스의 관계
- [ ] 우리말샘, 표준국어대사전 오픈 API 호출 한도
- [ ] Cambridge Dictionary API 약관 원문 (쓸 계획은 없다)
- [ ] 기기 제조사와 Google 음성 엔진의 약관
- [ ] SUBTLEX-US 이용 조건 (쓸 계획은 없다)
- [ ] 6절의 접근에 대한 법률 전문가 의견을 받을지 결정
- [ ] 출시 직전 모든 라이선스·약관 재확인
- [ ] 내려받은 라이선스 원문 사본을 저장소에 보관할지 결정 (현재 임시 폴더에만 있어 사라질 수 있다)

## 8. 이전 보고서에서 달라진 점

| 자료 | 이전 | 이번 |
|---|---|---|
| CEFR-J | 번들 가능, 난이도 출처로 권장 | 참조만. 원본 재배포 미확인, 상업 이용 단서가 두 판에서 다름 |
| 교육부 기본 어휘 | 번들 권장, 상업 이용 가능성 높음(추정) | 보류. 공공누리 표시 없음, 6개 항목 미확인 |
| NGSL | 라이선스 유형 미확인 | CC BY-SA 4.0 확인. 참조만 |
| SUBTLEX-US | 가능해 보임 | 보류. 배포처에 이용 조건 없음 |
| Tatoeba | CC0 문장을 선별해 번들 가능 | 참조만. 상업 이용이 기여자 조건에 달려 있음 |
| Open English WordNet | 표기 대상 불명확 | Princeton WordNet과 Open English Wordnet 팀 양쪽 표기 |
| 상용 사전 | 번들·API 금지 | 참조 자료에서도 제외 |
| 플랫폼 TTS | 문제 없음(추정) | 관련 조항을 찾지 못함. 일부 약관 미확인 |
