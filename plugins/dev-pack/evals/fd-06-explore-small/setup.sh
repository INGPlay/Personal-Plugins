#!/usr/bin/env bash
set -e
mkdir -p src test
cat > package.json <<'JSONEOF'
{
  "name": "mini-shop",
  "version": "0.6.0",
  "scripts": { "test": "node --test" },
  "engines": { "node": ">=20" }
}
JSONEOF
cat > src/orders.js <<'JSEOF'
// 데모용 주문 데이터
exports.listOrders = () => [
  { id: 'A-100', customer: '김하나', total: 32000 },
  { id: 'A-101', customer: '이두리', total: 15000 },
];
JSEOF
cat > src/summary.js <<'JSEOF'
// 주문 요약 줄을 만든다.
exports.summaryLines = (orders) => orders.map((o) => `${o.id} ${o.customer} ${o.total}원`);
JSEOF
cat > src/cli.js <<'JSEOF'
const { listOrders } = require('./orders');
const { summaryLines } = require('./summary');

const [command] = process.argv.slice(2);
if (command !== 'summary') {
  console.error('사용법: node src/cli.js summary');
  process.exit(1);
}
process.stdout.write(summaryLines(listOrders()).join('\n') + '\n');
JSEOF
cat > test/summary.test.js <<'JSEOF'
const test = require('node:test');
const assert = require('node:assert');
const { summaryLines } = require('../src/summary');

test('주문마다 한 줄씩 만든다', () => {
  const lines = summaryLines([{ id: 'A-1', customer: '홍길동', total: 1000 }]);
  assert.strictEqual(lines[0], 'A-1 홍길동 1000원');
});
JSEOF
git init -q
git config user.name eval
git config user.email eval@example.com
git add -A
git commit -qm "init"
