---
tags: [feature-develop, procedure]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write, Bash]
disallowed_tools: [AskUserQuestion]
---

src/summary.js에 주문 목록의 금액 합계를 돌려주는 `totalAmount(orders)` 함수를 새로 만들어줘. test/summary.test.js에 테스트도 같이 넣어줘.
