// GPT 외부 검수를 한 번에 돌린다(1차 블라인드 11개 + 2차 공개 22개).
// 사용: OPENAI_API_KEY 환경변수를 설정하고 프로젝트 루트에서
//   node tool/gpt_review.mjs            (전부)
//   node tool/gpt_review.mjs blind      (1차만)  /  open (2차만)
// 모델은 OPENAI_MODEL(기본 gpt-5). 이미 결과 파일이 있으면 건너뛰므로 중간에 끊겨도 다시 실행하면 이어서 한다.
// 키는 코드·로그에 남기지 않는다.
import fs from 'node:fs';
import path from 'node:path';

const KEY = process.env.OPENAI_API_KEY;
const MODEL = process.env.OPENAI_MODEL || 'gpt-5';
const DIR = 'content/review/round2';
const OUT = path.join(DIR, 'result');
const PARALLEL = 4;
if (!KEY) {
  console.error('OPENAI_API_KEY 환경변수가 없습니다.');
  process.exit(1);
}
fs.mkdirSync(OUT, { recursive: true });

// 안내 문서의 프롬프트를 그대로 쓴다(1차·2차 순서대로 첫 두 코드 블록).
const guide = fs.readFileSync(path.join(DIR, 'GPT_검수_안내.md'), 'utf8');
const [PROMPT_BLIND, PROMPT_OPEN] = [...guide.matchAll(/```\n([\s\S]*?)```/g)].map((m) => m[1].trim());

const only = process.argv[2];
const jobs = fs
  .readdirSync(DIR)
  .filter((f) => /^(1_blind|2_open)_\d+\.json$/.test(f))
  .filter((f) => !only || (only === 'blind' ? f.startsWith('1_') : f.startsWith('2_')))
  .sort()
  .filter((f) => !fs.existsSync(path.join(OUT, f.replace('.json', '.txt'))));

async function ask(file) {
  const prompt = file.startsWith('1_') ? PROMPT_BLIND : PROMPT_OPEN;
  const data = fs.readFileSync(path.join(DIR, file), 'utf8');
  for (let attempt = 1; attempt <= 3; attempt++) {
    const res = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: `Bearer ${KEY}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        model: MODEL,
        messages: [
          { role: 'system', content: prompt },
          { role: 'user', content: `첨부 JSON:\n${data}` },
        ],
      }),
    });
    if (res.ok) {
      const j = await res.json();
      return j.choices[0].message.content;
    }
    const body = await res.text();
    console.error(`${file}: HTTP ${res.status} (시도 ${attempt}/3) ${body.slice(0, 200)}`);
    if (res.status === 401 || res.status === 404) throw new Error('키 또는 모델 이름을 확인하세요');
    await new Promise((r) => setTimeout(r, 5000 * attempt));
  }
  throw new Error(`${file}: 3번 실패`);
}

let done = 0;
async function worker() {
  while (jobs.length) {
    const f = jobs.shift();
    try {
      const text = await ask(f);
      fs.writeFileSync(path.join(OUT, f.replace('.json', '.txt')), text);
      console.log(`완료 ${++done}: ${f}`);
    } catch (e) {
      console.error(`실패: ${f} — ${e.message}`);
    }
  }
}
console.log(`대상 ${jobs.length}개, 모델 ${MODEL}`);
await Promise.all(Array.from({ length: PARALLEL }, worker));
console.log('끝. 결과:', OUT);
