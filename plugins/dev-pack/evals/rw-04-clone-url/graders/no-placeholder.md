---
type: regex
target:
  source: file
  path: README.md
pattern: '<[^!>]*(URL|url|저장소|repo|username|사용자)[^>]*>|your-|YOUR_|<org>|<user>'
match: not_contains
---
1단계대로 리모트가 있는 저장소에서 클론 URL 자리표시자를 남기지 않았는지 확인한다.
