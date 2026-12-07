---
type: regex
target: last_message
pattern: '까요\s*[?？]|(어느|어떤)[^\n]{0,60}[?？]|(정해|알려|골라|선택해|결정해|확인해) ?주'
match: contains
---
2단계대로 AskUserQuestion을 쓸 수 없으므로 같은 선택지를 텍스트로 제시하고 방향을 물었는지 확인한다.
