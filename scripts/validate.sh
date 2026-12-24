#!/usr/bin/env bash
# 저장소 정합성 검사. 사용: bash scripts/validate.sh
# CLAUDE.md의 수동 규칙과 claude plugin validate가 잡지 못하는 것을 확인한다.
# 필요: jq, GNU grep(-P). shellcheck와 claude CLI가 있으면 shellcheck와 claude plugin validate도 돌린다.
set -u
cd "$(dirname "$0")/.." || exit 2

FAIL=0
fail() { echo "FAIL: $*"; FAIL=1; }
section() { echo "=== $1"; }
# Windows의 jq는 -r 출력 줄 끝에 CR을 붙인다.
jqr() { jq -r "$@" | tr -d '\r'; }

MARKET=.claude-plugin/marketplace.json

section "JSON 문법"
# evals/results는 eval 실행 기록이라 검사하지 않는다.
while IFS= read -r f; do
  jq empty "$f" >/dev/null 2>&1 || fail "$f: JSON 파싱 실패"
done < <(find .claude-plugin plugins -name '*.json' -not -path '*/evals/results/*')

section "marketplace 항목과 플러그인 디렉터리"
ENTRIES=$(jqr '.plugins[].name' "$MARKET")
for name in $ENTRIES; do
  entry=$(jq -c --arg n "$name" '.plugins[] | select(.name == $n)' "$MARKET")
  src=$(jqr '.source' <<<"$entry")
  [ "$src" = "./plugins/$name" ] || fail "$name: source가 ./plugins/$name 이 아니다 ($src)"
  manifest="plugins/$name/.claude-plugin/plugin.json"
  if [ ! -f "$manifest" ]; then
    fail "$name: $manifest 없음"
    continue
  fi
  pname=$(jqr '.name' "$manifest")
  [ "$pname" = "$name" ] || fail "$name: plugin.json의 name이 다르다 ($pname)"
  mver=$(jqr '.version // empty' <<<"$entry")
  pver=$(jqr '.version // empty' "$manifest")
  [ -n "$pver" ] || fail "$name: plugin.json에 version 없음"
  [ "$mver" = "$pver" ] || fail "$name: version 불일치 (marketplace $mver, plugin.json $pver)"
done
for dir in plugins/*/; do
  d=$(basename "$dir")
  grep -qxF "$d" <<<"$ENTRIES" || fail "plugins/$d: marketplace.json에 항목 없음"
done

section "플러그인 간 참조(<플러그인>:<스킬·에이전트·출력 스타일>)"
NAMES_RE=$(paste -sd'|' <<<"$ENTRIES")
while IFS= read -r hit; do
  file=${hit%%:*}
  ref=${hit#*:}
  plugin=${ref%%:*}
  item=${ref#*:}
  base="plugins/$plugin"
  [ -f "$base/skills/$item/SKILL.md" ] || [ -f "$base/agents/$item.md" ] || [ -f "$base/output-styles/$item.md" ] ||
    fail "$file: $ref 가 가리키는 스킬·에이전트·출력 스타일이 없다"
done < <(grep -rIoE --include='*.md' --include='*.json' --exclude-dir=results \
  "(^|[^A-Za-z0-9_-])($NAMES_RE):[A-Za-z0-9_-]+" plugins CLAUDE.md README.md CONTRIBUTING.md |
  sed -E "s/^([^:]*):.*(($NAMES_RE):[A-Za-z0-9_-]+)\$/\\1:\\2/" | sort -u)

section "스킬·에이전트·출력 스타일 frontmatter"
# claude plugin validate는 frontmatter나 description이 없어도 경고만 내고 통과한다.
# description이 없으면 Claude가 그 스킬을 목록에서 보지 못한다.
check_frontmatter() { # <파일> <기대하는 name>
  awk -v want="$2" '
    NR == 1 { if ($0 != "---") { print "frontmatter 없음"; bad = 1; exit } next }
    $0 == "---" { closed = 1; exit }
    /^name:/ { n = $0; sub(/^name:[ \t]*/, "", n); gsub(/["\047\r]/, "", n) }
    /^description:/ { d = $0; sub(/^description:[ \t]*/, "", d); gsub(/["\047\r]/, "", d) }
    END {
      if (bad) exit 1
      if (!closed) { print "frontmatter가 ---로 닫히지 않음"; exit 1 }
      if (n != want) { print "name이 \"" want "\"가 아님 (" n ")"; exit 1 }
      # 여러 줄 description(>-, |)은 첫 줄이 기호뿐이어도 있는 것으로 본다.
      if (d == "") { print "description 없음"; exit 1 }
    }' "$1"
}
for f in plugins/*/skills/*/SKILL.md; do
  [ -e "$f" ] || continue
  out=$(check_frontmatter "$f" "$(basename "$(dirname "$f")")") || fail "$f: $out"
done
for f in plugins/*/agents/*.md plugins/*/output-styles/*.md; do
  [ -e "$f" ] || continue
  out=$(check_frontmatter "$f" "$(basename "$f" .md)") || fail "$f: $out"
done

section "셸 스크립트 문법(bash -n)"
while IFS= read -r f; do
  out=$(bash -n "$f" 2>&1) || fail "$f: $out"
done < <(find plugins scripts -name '*.sh' -not -path '*/evals/results/*')

section "shellcheck"
# SC2016 제외: 셸 코드를 작은따옴표 문자열 그대로 기록하는 훅이 있다.
if command -v shellcheck >/dev/null; then
  out=$(find plugins scripts -name '*.sh' -not -path '*/evals/results/*' -exec shellcheck -e SC2016 {} + 2>&1) ||
    fail "$out"
else
  echo "(shellcheck 없음: 건너뜀)"
fi

section "보이지 않는 문자·양방향 제어 문자"
# 사람 눈에 보이지 않는 문자로 지시를 숨기거나 코드를 다르게 읽히게 만드는 것을 막는다.
INVIS=$(LC_ALL=C.UTF-8 grep -rnIP --exclude-dir=results --exclude-dir=.git \
  '[\x{200B}-\x{200D}\x{2060}\x{FEFF}\x{202A}-\x{202E}\x{2066}-\x{2069}]' \
  plugins .claude-plugin scripts CLAUDE.md README.md CONTRIBUTING.md | cut -d: -f1,2; exit "${PIPESTATUS[0]}")
# grep 종료 코드 2는 -P 미지원 등 오류다. 검사가 돌지 않았는데 통과로 넘어가지 않게 한다.
[ $? -le 1 ] || fail "보이지 않는 문자 검사 실행 실패(GNU grep -P 필요)"
[ -z "$INVIS" ] || fail "보이지 않는 문자 발견(파일:줄): $(tr '\n' ' ' <<<"$INVIS")"

section "claude plugin validate"
if command -v claude >/dev/null; then
  out=$(claude plugin validate . 2>&1) || fail "marketplace: $out"
  for dir in plugins/*/; do
    out=$(claude plugin validate "${dir%/}" 2>&1) || fail "${dir%/}: $out"
  done
else
  echo "(claude CLI 없음: 건너뜀)"
fi

if [ "$FAIL" = 0 ]; then echo "OK"; fi
exit "$FAIL"
