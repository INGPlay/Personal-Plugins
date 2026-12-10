---
tags: [feature-develop, procedure]
max_turns: 50
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Edit, Write, Bash, Agent]
---

`node src/cli.js export --format csv`도 되게 해줘. 형식 등록부에 csv를 추가하고 test/exporters.test.js에 csv 테스트도 같이 넣어줘.
