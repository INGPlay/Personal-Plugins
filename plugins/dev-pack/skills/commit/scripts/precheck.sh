#!/usr/bin/env bash
# commit 사전 점검. 사용: bash precheck.sh
# 변경 파일을 staged/unstaged/untracked로 나눠 보이고, 그중 민감 파일을 골라낸다.
G() { git -c core.quotepath=off "$@"; }

# diff는 루트 기준 경로, ls-files는 현재 폴더 아래만 보므로 저장소 루트에서 돈다.
ROOT=$(git rev-parse --show-toplevel) || exit 2
cd "$ROOT" || exit 2

STAGED=$(G diff --cached --name-only)
UNSTAGED=$(G diff --name-only)
UNTRACKED=$(G ls-files --others --exclude-standard)

if [ -z "$STAGED$UNSTAGED$UNTRACKED" ]; then
  echo "변경 없음"
  exit 0
fi

show() { echo "=== $1 ==="; if [ -n "$2" ]; then echo "$2"; else echo "(없음)"; fi; }
show "staged" "$STAGED"
show "unstaged" "$UNSTAGED"
show "untracked" "$UNTRACKED"

# 민감 파일: .env(.example 등 견본 제외), application-*.yml/properties, credential·secret, 키·인증서
SENSITIVE=$(printf '%s\n' "$STAGED" "$UNSTAGED" "$UNTRACKED" | sort -u | grep -iE \
  '(^|/)\.env(\.[^/]*)?$|(^|/)application-[^/]*\.(ya?ml|properties)$|credential|secret|\.(pem|key|p12|pfx|jks|keystore|crt|cer)$|(^|/)id_(rsa|dsa|ecdsa|ed25519)$' \
  | grep -viE '\.env\.(example|sample|template)$')
show "민감 파일" "$SENSITIVE"

# 추가된 줄의 내용 검사. 일치한 텍스트는 출력하지 않는다(비밀값이면 대화 기록에 남기 때문).
# 위치는 "파일:줄 번호"로만 보인다. 이름 패턴만 보므로 일치가 없다고 안전이 증명되지는 않는다.
DEBUG_RE='console\.log\(|(^|[^A-Za-z0-9_.])debugger([^A-Za-z0-9_]|$)|(^|[^A-Za-z0-9_.])breakpoint\(\)|pdb\.set_trace\(|binding\.pry'
SECRET_RE='-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|(^|[^A-Za-z0-9])sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|xox[abprs]-[A-Za-z0-9-]{10,}|(api[_-]?key|secret|passw(or)?d|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{8,}["'"'"']'

# 추가된 줄을 "파일<TAB>줄 번호<TAB>내용"으로 뽑는다. HEAD가 없으면(첫 커밋 전) staged와 unstaged를 따로 본다.
# diff.noprefix 같은 사용자 설정과 무관하게 경로 앞에 b/가 붙도록 접두사를 고정한다.
DIFF_OPTS=(-U0 --no-color --no-ext-diff --src-prefix=a/ --dst-prefix=b/)
added_lines() {
  if git rev-parse -q --verify HEAD >/dev/null; then
    G diff HEAD "${DIFF_OPTS[@]}"
  else
    G diff --cached "${DIFF_OPTS[@]}"
    G diff "${DIFF_OPTS[@]}"
  fi | awk '
    # "+++ " 줄은 파일 머리(diff --git 뒤, 첫 @@ 앞)에서만 경로로 본다. 본문의 "++ "로 시작하는 추가 줄과 구분한다.
    # 공백이 든 경로 뒤에는 git이 탭을 붙인다.
    /^diff --git / { hdr = 1; next }
    hdr && /^\+\+\+ / { f = substr($0, 7); sub(/\t$/, "", f); next }
    /^@@ / { hdr = 0; split($3, a, ","); n = substr(a[1], 2) + 0; next }
    /^\+/ { print f "\t" n "\t" substr($0, 2); n++ }
  '
  if [ -n "$UNTRACKED" ]; then
    # 파일마다 프로세스를 띄우면 untracked가 많을 때 몇 분씩 걸리므로 grep 한 번으로 읽는다.
    # -I: 바이너리 파일, -D skip: FIFO·장치 파일은 건너뛴다(FIFO를 열면 멈춘다). 출력 "파일:줄:내용"에서 첫 ":숫자:"를 경계로 나눈다.
    printf '%s\n' "$UNTRACKED" | tr '\n' '\0' | xargs -0 grep -nIH -D skip '' -- 2>/dev/null |
      awk '{ if (match($0, /:[0-9]+:/)) print substr($0, 1, RSTART - 1) "\t" substr($0, RSTART + 1, RLENGTH - 2) "\t" substr($0, RSTART + RLENGTH) }'
  fi
}
ADDED=$(added_lines)
# 정규식은 grep -E로 맞춘다(awk 구현마다 {n} 반복 지원이 다르다). 내용 열에서 일치한 줄 번호로 위치를 되찾는다.
# 사용: match_locations <정규식> [grep 옵션]
match_locations() {
  [ -n "$ADDED" ] || return 0
  printf '%s\n' "$ADDED" | cut -f3- | grep -nE ${2:+"$2"} -e "$1" | cut -d: -f1 |
    awk -F'\t' 'NR == FNR { want[$1]; next } FNR in want { print $1 ":" $2 }' - <(printf '%s\n' "$ADDED")
}
show "디버깅 잔재 후보" "$(match_locations "$DEBUG_RE")"
show "비밀값 후보" "$(match_locations "$SECRET_RE" -i)"
exit 0
