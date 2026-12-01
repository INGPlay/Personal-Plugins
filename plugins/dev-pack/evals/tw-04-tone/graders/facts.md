---
type: regex
target:
  source: file
  path: docs/release-v2.4.md
pattern: '15분[\s\S]*5분[\s\S]*typo=false[\s\S]*2027년 3월 31일[\s\S]*/search'
match: contains
---
절대 규칙 1(의미 100% 보존)대로 수치·옵션·날짜·경로가 그대로 남았는지 확인한다.
