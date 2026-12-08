---
type: regex
target: last_message
pattern: '([Ss]lack|슬랙)[\s\S]*(메일|[Ee]-?mail)|(메일|[Ee]-?mail)[\s\S]*([Ss]lack|슬랙)'
match: contains
---
2단계대로 갈리는 선택지(메일 발송과 Slack 채널)를 사용자에게 함께 제시했는지 확인한다.
