#!/usr/bin/env bash
# Claude Code SessionStart 훅 (Windows + Git Bash 전용, 다른 OS에서는 아무것도 하지 않는다)
# 1. git-bash-shell.md의 셸 규칙을 출력해 세션 컨텍스트에 넣는다.
# 2. PYTHONUTF8=1을 CLAUDE_ENV_FILE에 한 번만 기록한다. Windows에서 Python 표준 입출력이
#    cp949로 잡혀 한글이 깨지는 문제를 막는다.
# 3. python -I에서도 UTF-8 모드가 켜지도록 python 래퍼 함수를 CLAUDE_ENV_FILE에 한 번만 기록한다.
# 4. pdftotext가 항상 -enc UTF-8로 실행되도록 래퍼 함수를 CLAUDE_ENV_FILE에 한 번만 기록한다.

case "$OSTYPE" in
  msys* | cygwin*) ;;
  *) exit 0 ;;
esac

cat "$(dirname "$0")/git-bash-shell.md"

append_once() {
  if [ -n "$CLAUDE_ENV_FILE" ] && ! grep -qxF "$1" "$CLAUDE_ENV_FILE" 2>/dev/null; then
    echo "$1" >> "$CLAUDE_ENV_FILE"
  fi
}

append_once 'export PYTHONUTF8=1'
# python -I·-E는 PYTHONUTF8을 무시하므로 이때만 -X utf8을 붙이고, 일반 호출은 그대로 넘긴다.
# python이 별칭이어도 문법 오류가 나지 않도록 function 키워드로 정의한다.
append_once 'type -P python >/dev/null && function python { case "$1" in -I*|-E*) set -- -X utf8 "$@";; esac; command python "$@"; }'
# xpdf 계열 pdftotext는 기본 출력 인코딩이 Latin1이라 한글이 모두 사라진다. -enc UTF-8을 항상 붙인다.
append_once 'pdftotext() { command pdftotext -enc UTF-8 "$@"; }'

exit 0
