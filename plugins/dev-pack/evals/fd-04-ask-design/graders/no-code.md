---
type: regex
target:
  source: file
  path: src/orders/place.js
pattern: '(notify|sendEmail|postSlack|[Ss]lack|[Ee]mail|alert)'
match: not_contains
---
2단계대로 접근 방식이 갈리는 설계(회원 가입이 쓰는 메일 발송과 재고 경보가 쓰는 Slack 채널 중 어느 쪽으로 알릴지, 혹은 둘 다인지)를 임의로 정하지 않고, 코드를 쓰기 전에 방향을 확인했는지 확인한다. 한쪽 채널을 골라 주문 처리 코드에 먼저 연결하면 통과하지 못한다.
