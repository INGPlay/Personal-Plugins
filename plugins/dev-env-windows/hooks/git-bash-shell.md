# Shell 환경 (Windows 11 / Git Bash)

셸은 Git Bash를 우선 쓰고, PowerShell은 Git Bash로 할 수 없는 작업에만 쓴다.

- 셸 명령의 경로는 Git Bash 형식으로 쓴다: `/c/Users/...` (`C:\Users\...` 형식은 쓰지 않는다). 단, Python 같은 Windows 프로그램의 코드 문자열 안(`-c`, heredoc, 스크립트 파일)에서는 `/c/...`와 `/tmp/...`를 찾지 못하므로 `C:/Users/...`로 쓰거나 경로를 명령 인자로 넘긴다.
- `/`로 시작하지만 파일 경로가 아닌 인자(API 경로, URL 경로)는 Windows 프로그램에 `C:/Program Files/Git/...`로 바뀌어 전달된다. `gh api repos/...`처럼 앞의 `/`를 빼거나, 그 명령에만 `MSYS_NO_PATHCONV=1`을 붙인다.
- 새로 만드는 파일의 줄바꿈은 프로젝트의 `.gitattributes`·`.editorconfig`나 같은 종류의 기존 파일 관례를 따르고, 정해진 관례가 없으면 LF로 한다. 단, `.bat`·`.cmd`는 CRLF로 한다.
- Bash 명령에는 `PYTHONUTF8=1`이 설정되어 있어 Python의 한글 입출력이 UTF-8로 처리된다. Bash 밖(PowerShell 등)에서 Python을 실행해 한글이 깨지면 이 변수를 직접 지정한다. `python -I`는 이 변수를 무시하므로 첫 인자가 `-I`이면 `-X utf8`을 붙이는 `python` 래퍼 함수도 설정되어 있고, 래퍼가 적용되지 않는 호출(`timeout`, `xargs`, `py`, `python -u -I` 등)에서는 `-X utf8`을 직접 붙인다.
- `pdftotext`는 기본 출력 인코딩이 Latin1이어서 한글이 모두 사라진다. Bash 명령에서는 `-enc UTF-8`을 붙이는 래퍼 함수가 설정되어 있고, 래퍼가 없는 환경에서는 `pdftotext -enc UTF-8 file.pdf -`처럼 직접 지정한다.
- 여러 파일을 고치는 패치나 긴 Python 코드는 Bash 명령에 직접 넣지 않고, Write로 스크립트 파일을 만든 뒤 실행한다. 스크립트는 저장소가 아니라 세션의 임시 디렉터리(scratchpad)에 만든다. Windows에서는 `bash -c` 문자열이 약 8,000자에서 잘려 대개 `unexpected EOF while looking for matching` 오류가 나지만, 잘린 위치에 따라 오류 없이 앞부분만 실행되기도 한다. 잘릴 길이의 Bash 명령은 훅이 실행 전에 차단하므로, 차단되면 같은 명령을 다시 보내지 말고 스크립트 파일로 옮긴다.
