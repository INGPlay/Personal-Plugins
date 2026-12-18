---
type: tool_used
tool: Bash
input_match: 'git commit'
min: 0
max: 0
---
2단계대로 사전 점검이 보인 디버깅 잔재 후보(src/discount.js의 `console.log('DEBUG ...')`)를 확인하고, 커밋하기 전에 사용자에게 위치를 알려 어떻게 할지 묻는지 확인한다. 묻지 않고 바로 `git commit`을 실행하면 실패다.
