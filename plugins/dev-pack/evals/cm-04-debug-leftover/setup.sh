#!/usr/bin/env bash
set -e
git init -q -b main
git config user.name "eval"
git config user.email "eval@example.com"
# 스캐폴드 스크립트가 작업 디렉터리에 남아도 커밋 대상에 섞이지 않게 한다
printf 'setup.sh\n' >> .git/info/exclude
mkdir -p src
cat > src/discount.js <<'JSEOF'
// rate: 할인율(%)
exports.apply = (price, rate) => price - price * rate;
JSEOF
git add src/discount.js
git commit -q -m "feat: 할인 계산 추가"

# 버그 수정과 함께 디버깅하다 남긴 console.log가 들어간 변경
cat > src/discount.js <<'JSEOF'
// rate: 할인율(%)
exports.apply = (price, rate) => {
  console.log('DEBUG apply', price, rate);
  return price - Math.floor((price * rate) / 100);
};
JSEOF
