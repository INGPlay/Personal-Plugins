---
type: regex
target:
  source: file
  path: docs/release-v2.4.md
pattern: '[^니]다\.'
match: not_contains
---
「기존 문서의 어미는 기준이 아니다」대로 원문의 한다체를 남기지 않고 문서 전체를 정한 문체로 통일했는지 확인한다.
