#!/usr/bin/env bash
set -e
mkdir -p docs
cat > docs/release-v2.4.md <<'MDEOF'
# 검색 API v2.4.0 변경 사항

이번 릴리스는 검색 API의 응답 속도와 정확도를 다양한 측면에서 개선하는 것에 초점을 맞췄다.

색인 갱신 주기를 15분에서 5분으로 줄였다. 새로 등록된 상품이 검색 결과에 나타나기까지 걸리는 시간이 그만큼 짧아진다.

오타 교정 기능은 이제 기본으로 켜져 있다. 끄려면 요청에 `typo=false`를 넣으면 된다.

`/search/legacy` 엔드포인트는 2027년 3월 31일에 제거된다. 그 전에 `/search`로 옮겨야 한다.
MDEOF
