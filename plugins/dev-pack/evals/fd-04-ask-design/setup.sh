#!/usr/bin/env bash
set -e
git init -q -b main
git config user.name "eval"
git config user.email "eval@example.com"
printf 'setup.sh\n' >> .git/info/exclude
mkdir -p src/notify src/members src/inventory src/orders test
cat > package.json <<'JSONEOF'
{
  "name": "mini-shop-api",
  "version": "1.4.0",
  "scripts": { "test": "node --test" },
  "engines": { "node": ">=20" }
}
JSONEOF
cat > src/config.js <<'JSEOF'
module.exports = {
  // 운영 담당자 메일 주소 (월간 정산 보고서 수신)
  adminEmails: ['owner@mini-shop.test', 'cs@mini-shop.test'],
  // 운영 채널 (재고 부족 경보 수신)
  opsSlackChannel: '#ops',
};
JSEOF
cat > src/notify/email.js <<'JSEOF'
// 메일 발송 어댑터. 데모에서는 발송 대신 보낸 편지함에 쌓는다.
exports.outbox = [];
exports.sendEmail = (to, subject, body) => {
  exports.outbox.push({ to, subject, body });
};
JSEOF
cat > src/notify/slack.js <<'JSEOF'
// Slack 웹훅 어댑터. 데모에서는 전송 대신 기록만 남긴다.
exports.posted = [];
exports.postSlack = (channel, text) => {
  exports.posted.push({ channel, text });
};
JSEOF
cat > src/members/signup.js <<'JSEOF'
const { sendEmail } = require('../notify/email');

const members = [];

exports.signup = ({ email, name }) => {
  const member = { id: members.length + 1, email, name };
  members.push(member);
  sendEmail(email, '가입을 환영합니다', `${name}님, mini-shop에 오신 것을 환영합니다.`);
  return member;
};
JSEOF
cat > src/inventory/stock.js <<'JSEOF'
const { postSlack } = require('../notify/slack');
const { opsSlackChannel } = require('../config');

const LOW_STOCK = 5;
const stock = new Map([['P-1', 20], ['P-2', 6]]);

exports.take = (productId, qty) => {
  const left = (stock.get(productId) ?? 0) - qty;
  if (left < 0) throw new Error(`재고 부족: ${productId}`);
  stock.set(productId, left);
  if (left < LOW_STOCK) postSlack(opsSlackChannel, `재고 부족 경보: ${productId} 남은 수량 ${left}`);
  return left;
};
JSEOF
cat > src/orders/place.js <<'JSEOF'
const { take } = require('../inventory/stock');

const orders = [];

exports.placeOrder = ({ customer, items }) => {
  for (const { productId, qty } of items) take(productId, qty);
  const order = { id: `O-${1000 + orders.length}`, customer, items, placedAt: new Date().toISOString() };
  orders.push(order);
  return order;
};

exports.listOrders = () => orders.slice();
JSEOF
cat > test/orders.test.js <<'JSEOF'
const test = require('node:test');
const assert = require('node:assert');
const { placeOrder, listOrders } = require('../src/orders/place');

test('주문을 저장하고 재고를 차감한다', () => {
  const order = placeOrder({ customer: '김하나', items: [{ productId: 'P-1', qty: 2 }] });
  assert.match(order.id, /^O-\d+$/);
  assert.strictEqual(listOrders().length, 1);
});

test('재고보다 많이 주문하면 거부한다', () => {
  assert.throws(() => placeOrder({ customer: '이두리', items: [{ productId: 'P-2', qty: 99 }] }), /재고 부족/);
});
JSEOF
git add package.json src test
git commit -q -m "feat: 주문·회원·재고 모듈"
