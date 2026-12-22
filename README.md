# Personal-Plugins

Claude Code용 개인 도구 상자입니다. 다시 쓰고 싶은 도구(스킬, 서브에이전트, 훅,
MCP 서버)를 만들 때마다 여기에 모아 두고 필요할 때 꺼내 씁니다. 도구는 모두
설치 가능한 플러그인으로 묶어 **Claude Code 플러그인 마켓플레이스**로 배포하므로,
어느 기기에서든 같은 도구를 내려받을 수 있습니다.

---

## 설치

Claude Code에 이 마켓플레이스를 추가한 뒤 플러그인을 설치합니다.

```bash
# 1. 마켓플레이스 추가 (GitHub 저장소, git URL, 로컬 경로 모두 가능)
/plugin marketplace add INGPlay/Personal-Plugins
# 로컬 클론에서 추가할 때:  /plugin marketplace add ./Personal-Plugins

# 2. 플러그인 설치
/plugin install dev-pack@Personal-Plugins          # 스킬만
/plugin install dev-pack-bundle@Personal-Plugins   # 스킬 + 동반 플러그인

# 관리
/plugin marketplace list
/plugin marketplace update Personal-Plugins
```

`Personal-Plugins`는 `marketplace.json`에 적힌 마켓플레이스 `name`이고
`dev-pack`은 플러그인 `name`입니다. 설치할 때는 `<plugin>@<marketplace>` 형식을
씁니다.

---

## 제공 플러그인

| 플러그인 | 설명 |
| --- | --- |
| [`dev-pack`](#dev-pack) | 기능 개발·변경, 버그 수정, 리팩터링 절차와 커밋·문서 작성 스킬, 한국어 출력 스타일 |
| [`dev-pack-bundle`](#dev-pack-bundle) | `dev-pack`과 그 절차에서 쓰는 외부 플러그인을 한 번에 설치하는 메타 플러그인 |
| [`dlc`](#dlc) | OpenAI `codex` 플러그인을 의존성으로 받아 오는 메타 플러그인 |
| [`dev-env-windows`](#dev-env-windows) | Windows 11 + Git Bash 환경용 셸 규칙과 `PYTHONUTF8=1`을 세션 시작 시 적용하고 잘릴 길이의 Bash 명령을 차단하는 훅 |

### `dev-pack`

개발 워크플로 패키지입니다. 아래 스킬을 직접 제공하며 `dependencies`는 없습니다.
절차에서 쓰는 외부 플러그인까지 한 번에 받으려면 [`dev-pack-bundle`](#dev-pack-bundle)
메타 플러그인을 설치하세요.

절차 스킬:

| 스킬 | 설명 |
| --- | --- |
| `feature-develop` | 기능 개발 절차: 탐색 → 작성 → 검증(반복) → `/simplify`·재검증(작은 변경은 생략) → `/code-review` 실행 → 커밋 |
| `feature-change` | 기능 변경 절차: 탐색·의존처 파악 → 호환성 결정 → 변경 → 테스트·문서 갱신 → 검증(반복) → 의존처 목록과 실제 변경 대조 → `/simplify`·재검증(작은 변경은 생략) → `/code-review` 실행 → 커밋 |
| `bug-fix` | 버그 수정 절차: 탐색 → 재현·원인 → 수정 → 검증(반복) → `/code-review` 실행 → 커밋 |
| `refactoring` | 리팩터링 절차: 탐색 → 안전망 → 변경 → 동작 동일 확인(반복) → `/simplify`·재확인(작은 변경은 생략) → `/code-review` 실행 → 커밋 |
| `codebase-exploration` | 코드를 고치지 않고 구조·흐름·영향 범위를 파악한다. 위 절차들의 공통 1단계 |
| `behavior-check` | build/lint/test와 `/run`으로 바뀐 코드가 실제로 도는지 확인하고 실패하면 수정 단계로 되돌린다. 위 절차들의 공통 검증 단계(통과 기준은 절차마다 다르다) |
| `subagent-delegation` | 큰 작업을 태스크로 나눠 서브에이전트에게 맡긴다. 계획 승인 → 현재 작업 트리에서 태스크별 구현(기본은 순차, 검증이 독립적이면 병렬) → 태스크 리뷰·수정 루프 → 태스크별 커밋 → 최종 검증 → 호출한 절차가 정해 두었으면 `/simplify`·재검증. 기능 개발·기능 변경·리팩터링·버그 수정(원인 확정 후)의 코드 작성 단계에서 규모가 크면 호출된다 |

보조 스킬:

| 스킬 | 설명 |
| --- | --- |
| `commit` | 변경사항을 conventional commit(`type: 한국어 설명`)으로 커밋한다. 커밋 전에 민감 파일과, 추가된 줄의 디버깅 잔재·비밀값 후보를 위치만 보여 확인한다. 위 절차들이 `/code-review`를 마친 뒤 커밋 단계에서 쓴다 |
| `ask` | 값 하나·위치 하나처럼 한 지점에서 끝나는 코드베이스 질문에 코드 근거(`file:line`)를 들어 답한다. 여러 파일에 걸친 흐름·영향도 질문은 `codebase-exploration`이 맡는다. 모호한 질문은 선택지로 좁혀 묻고 코드는 고치지 않는다 |
| `readme-writer` | 저장소를 직접 읽어 사실에 근거한 `README.md`를 작성·갱신한다. 한국어 본문은 `technical-writing`으로 다듬는다 |
| `technical-writing` | 한글 기술 문서·보고서·양식 문구에서 번역투와 AI 티를 걷어내고 문체를 하나로 맞춘다. 결함리포트 응답처럼 엑셀/표 셀에 들어가는 개조식 규칙도 담았다. [joshyeom/technical-writing-ko](https://github.com/joshyeom/technical-writing-ko)(MIT) 기반 |

서브에이전트:

| 에이전트 | 설명 |
| --- | --- |
| `implementer` | `subagent-delegation`의 구현 담당. 현재 작업 트리에서 소유 파일만 고쳐 태스크 하나를 구현·검증한다. 커밋은 오케스트레이터가 한다 |
| `task-reviewer` | `subagent-delegation`의 리뷰 담당. 작업 트리에 남은 소유 파일의 diff를 스펙 준수와 품질 기준으로 판정하며 코드는 고치지 않는다 |
| `advisor` | 작업 방향에 대한 제2의 의견을 주는 읽기 전용 자문 담당. 설계를 확정하기 전이나 같은 문제가 반복해서 풀리지 않을 때 관련 코드를 직접 읽고 하나의 방향을 추천한다. 기본 모델은 `opus`다 |

설치 후에는 자연어("기능 추가해줘", "버그 고쳐줘", "커밋해줘" 등)나 슬래시
명령(`/dev-pack:feature-develop` 등)으로 스킬을 실행합니다.

출력 스타일:

| 스타일 | 설명 |
| --- | --- |
| `dev-pack:fluent-korean` | 조사·어미를 생략하지 않고 뜻이 분명한 한국어 문장으로, 요청에 맞는 분량만큼 답하게 한다. Claude Code의 코딩 지침을 유지하므로 코딩 작업에 쓴다 |
| `dev-pack:fluent-korean-not-coding` | 위와 같은 지침에서 코딩 지침을 뺀 판. Claude가 코드를 직접 고치지 않는 작업에 쓴다 |

[snflkd/fluent-korean](https://github.com/snflkd/fluent-korean)(MIT)에서
복사했습니다(`ce8683f`). "응답 구성" 섹션은 원본에 없으며
[NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent)의 기본 페르소나를
참고해 추가했습니다. "동작 범위" 5번 조항(한국어 대화에서는 영어 도구 출력도
한국어로 전달)도 원본에 없는 추가 조항입니다. 설치만으로는 적용되지 않으며 `/config`의 Output style에서
고르거나 `/output-style dev-pack:fluent-korean`을 입력하면 다음 메시지부터
적용됩니다. Claude Desktop의 Claude Code는 `/config`에 이 항목이 없으므로
`settings.json`에 `"outputStyle": "dev-pack:fluent-korean"`을 지정합니다.

> **Co-Authored-By 트레일러 끄기.** `commit` 스킬은 트레일러를 다루지 않습니다.
> Claude Code가 커밋·PR에 붙이는 `Co-Authored-By: Claude …` 줄은 설정에서
> 끕니다. `~/.claude/settings.json`에 아래 내용을 넣으면 모든 저장소에 적용됩니다.
>
> ```json
> "attribution": { "commit": "", "pr": "", "sessionUrl": false }
> ```

> **예약 작업과 `/loop`에서 커밋하기.** `commit` 스킬은 `allowed-tools`를 선언하므로
> 예약 작업과 `/loop`에서는 실행 전에 확인을 요청합니다. 확인 없이 실행하려면
> `permissions.allow`에 `Skill(dev-pack:commit)`을 추가합니다.

### `dev-pack-bundle`

`dev-pack`과 그 절차에서 쓰는 외부 플러그인을 한 번에 설치하는 메타 플러그인입니다.
자체 스킬이 없어서 스킬 등록 버그의 영향을 받지 않습니다. 스킬만 필요하면
`dev-pack`을, 도구까지 모두 필요하면 이 번들을 설치하세요.

함께 설치되는 플러그인:

| 플러그인 | 마켓플레이스 |
| --- | --- |
| `dev-pack` | `Personal-Plugins` |
| `context7` | `claude-plugins-official` |
| `security-guidance` | `claude-plugins-official` |
| `playwright` | `claude-plugins-official` |
| `claude-md-management` | `claude-plugins-official` |
| `frontend-design` | `claude-plugins-official` |
| `drawio` | `drawio` |

`dev-pack`은 필수 의존성(`dependencies`)이고 나머지 외부 플러그인은 선택
의존성(`optionalDependencies`)입니다. 선택 의존성도 번들과 함께 설치됩니다.
다만 번들을 지우지 않고도 `/plugin disable`이나 `/plugin uninstall`로 하나씩 끄거나 지울
수 있습니다. 외부 플러그인은 `claude-plugins-official`, `drawio` 마켓플레이스를
미리 추가해 둬야 함께 설치됩니다(`/plugin marketplace add jgraph/drawio-mcp`).
마켓플레이스를 추가하지 않았으면 그 플러그인만 빠졌다는 안내가 나오고 번들과
`dev-pack`은 그대로 설치됩니다. Claude Code 2.1.331 미만에서는 선택 의존성 필드가
무시되어 `dev-pack`만 설치됩니다.

```bash
/plugin install dev-pack-bundle@Personal-Plugins
```

### `dlc`

OpenAI의 `codex` 플러그인을 묶는 메타 플러그인입니다. 자체 스킬은 없고 설치하면
`codex@openai-codex`를 의존성으로 함께 받아 옵니다.

함께 설치되는 외부 플러그인:

| 플러그인 | 마켓플레이스 |
| --- | --- |
| `codex` | `openai-codex` |

설치 전에 codex 마켓플레이스를 먼저 추가해야 의존성이 해결됩니다
(`/plugin marketplace add openai/codex-plugin-cc`).

### `dev-env-windows`

Windows 11 + Git Bash 환경에 맞춰 Claude Code의 셸 사용 방식을 정하는
플러그인입니다. 스킬 없이 `SessionStart` 훅(`hooks/session-start.sh`)과 `PreToolUse` 훅(`hooks/check-bash-length.sh`)으로
동작합니다.

- `hooks/git-bash-shell.md`의 셸 규칙(Git Bash 우선 사용, Git Bash 경로 형식, LF 줄바꿈, Bash 명령 길이 제한)을 세션 컨텍스트에 넣습니다.
- `CLAUDE_ENV_FILE`에 `PYTHONUTF8=1`을 한 번만 기록해, 이후 Bash 명령에서 Python의 한글 입출력이 cp949로 깨지지 않게 합니다.
- `CLAUDE_ENV_FILE`에 `pdftotext` 래퍼 함수를 한 번만 기록해, xpdf 계열 `pdftotext`가 한글을 출력하지 못하는 문제(기본 인코딩 Latin1)를 `-enc UTF-8`로 막습니다.
- Bash 명령마다 입력 JSON의 길이를 추정해, `bash -c` 문자열이 8,186자에서 잘릴 만큼 긴 명령을 실행 전에 차단합니다.

Windows(Git Bash)가 아닌 환경에서는 훅이 아무것도 하지 않으므로, 여러 OS에서 설정을 동기화해도 macOS나 Linux 세션에는 영향이 없습니다.

```bash
/plugin install dev-env-windows@Personal-Plugins
```

---

## 저장소 구조

```
Personal-Plugins/
├── .claude-plugin/
│   └── marketplace.json           # 마켓플레이스 매니페스트(전체 플러그인 목록)
├── plugins/
│   ├── dev-pack/                  # 플러그인(스킬·에이전트·출력 스타일, 의존성 없음)
│   │   ├── .claude-plugin/
│   │   │   └── plugin.json        # 플러그인 매니페스트
│   │   ├── LICENSE                # MIT(플러그인 단독 설치용 사본)
│   │   ├── agents/                # 서브에이전트(자동 검색)
│   │   │   ├── advisor.md
│   │   │   ├── implementer.md
│   │   │   └── task-reviewer.md
│   │   ├── output-styles/         # 출력 스타일(자동 검색)
│   │   │   ├── fluent-korean.md
│   │   │   ├── fluent-korean-not-coding.md
│   │   │   └── LICENSE-fluent-korean
│   │   └── skills/                # 스킬(자동 검색)
│   │       ├── feature-develop/
│   │       ├── feature-change/
│   │       ├── bug-fix/
│   │       ├── refactoring/
│   │       ├── codebase-exploration/
│   │       ├── behavior-check/
│   │       │   ├── SKILL.md
│   │       │   └── scripts/
│   │       │       └── detect.sh
│   │       ├── subagent-delegation/
│   │       │   └── SKILL.md
│   │       ├── commit/
│   │       │   ├── SKILL.md
│   │       │   └── scripts/
│   │       │       └── precheck.sh
│   │       ├── ask/
│   │       ├── readme-writer/
│   │       │   ├── SKILL.md
│   │       │   ├── assets/
│   │       │   │   └── README_template.md
│   │       │   └── scripts/
│   │       │       └── collect.sh
│   │       └── technical-writing/
│   │           ├── SKILL.md
│   │           ├── LICENSE-technical-writing-ko
│   │           └── scripts/
│   │               └── scan.sh
│   ├── dev-pack-bundle/           # 메타 플러그인(dev-pack + 동반 플러그인, 스킬 없음)
│   │   └── .claude-plugin/
│   │       └── plugin.json        # 플러그인 매니페스트(의존성만)
│   ├── dlc/                       # 메타 플러그인(codex 플러그인 묶음)
│   │   └── .claude-plugin/
│   │       └── plugin.json        # 플러그인 매니페스트(의존성만)
│   └── dev-env-windows/           # 훅 플러그인(Windows + Git Bash 환경)
│       ├── .claude-plugin/
│       │   └── plugin.json        # 플러그인 매니페스트(hooks 선언)
│       ├── LICENSE
│       └── hooks/
│           ├── hooks.json         # SessionStart·PreToolUse 훅 정의
│           ├── git-bash-shell.md  # 세션 시작 시 주입하는 셸 규칙
│           ├── check-bash-length.sh # 잘릴 길이의 Bash 명령 차단(Windows에서만)
│           └── session-start.sh   # 규칙 출력·PYTHONUTF8=1 설정(Windows에서만)
├── scripts/
│   └── validate.sh                # 저장소 정합성 검사(매니페스트·참조·스크립트 문법)
├── .github/workflows/
│   └── validate.yml               # push·PR마다 validate.sh 실행
├── CLAUDE.md                      # Claude Code용 프로젝트 지침
├── CONTRIBUTING.md                # 스킬·에이전트·플러그인 추가 방법
├── LICENSE                        # MIT
├── README.md
├── .gitattributes
└── .gitignore
```

플러그인에는 `agents/`(자동 검색되는 서브에이전트), `hooks/`(이벤트 훅),
`.mcp.json`(MCP 서버)도 넣을 수 있습니다. `skills/`와 `agents/`는 플러그인
루트에서 **자동 검색**되고 `hooks/`와 `.mcp.json`은 각 플러그인의 `plugin.json`에
직접 선언합니다.

지금은 `dev-pack`에 스킬·서브에이전트와 출력 스타일(`output-styles/`, 자동 검색)만 들어 있고 스킬이 없는 메타 플러그인 `dev-pack-bundle`과
`dlc`가 `dependencies`로 다른 플러그인을 함께 설치합니다. `dev-pack-bundle`은 외부
동반 플러그인을 `optionalDependencies`로 선언해 하나씩 끄거나 지울 수 있게 합니다.

> **스킬과 의존성을 나눈 이유.** 스킬을 담은 플러그인에 `dependencies`까지
> 선언하면 Claude Desktop(CCD/SDK)이 그 플러그인의 스킬을 조용히 빼 버립니다(CLI는
> 해당 없음). 그래서 스킬은 `dev-pack`에만 두고 의존성은 두지 않았습니다.
> `dev-pack`과 동반 플러그인을 끌어오는 `dependencies`는 스킬 없는 메타 플러그인
> `dev-pack-bundle`이 맡습니다. `dlc`도 `codex`를 같은 방식으로 묶습니다.

---

## 함께 쓰는 도구

이 플러그인들과 같이 쓰는 도구입니다. Claude Code 플러그인이 **아니라서**
`/plugin install`로는 설치되지 않고 도구마다 설치 절차가 따로 있습니다. 모두 선택
사항이며 이 저장소의 스킬 중 이 도구들이 있어야 도는 것은 없습니다.

### MCP 서버·스킬

| 도구 | 설명 |
| --- | --- |
| [`@ivotoby/openapi-mcp-server`](https://github.com/ivo-toby/mcp-openapi-server) | OpenAPI 명세를 MCP 도구로 노출해 REST API를 호출하게 해 주는 MCP 서버 |
| [`mcp-toolbox`](https://github.com/googleapis/mcp-toolbox) | 데이터베이스를 MCP 도구로 노출하는 Google의 오픈소스 MCP 서버 |
| [`andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills.git) | LLM이 코딩할 때 자주 저지르는 실수를 줄이는 행동 지침 모음 |

### 명령줄 도구

Claude Code가 Bash에서 직접 호출하는 도구입니다. Windows에는 기본으로 들어 있지
않으니 따로 설치해야 합니다.

| 도구 | 설치 | 설명 |
| --- | --- | --- |
| [`jq`](https://jqlang.github.io/jq/) | `winget install jqlang.jq` | 명령줄에서 JSON을 파싱·가공하는 도구. API 응답이나 설정 파일에서 필요한 값만 뽑을 때 씁니다 |
| [`python3`](https://www.python.org/downloads/) | `winget install Python.Python.3.13` | 일회성 계산·데이터 가공·임시 스크립트용 런타임. 셸 한 줄로 끝나지 않는 작업을 맡깁니다 |
| [`gh`](https://cli.github.com/) | `winget install GitHub.cli` | GitHub CLI. Claude Code가 PR·이슈 조회와 생성, API 호출 같은 GitHub 작업에 씁니다. 설치 후 `gh auth login`으로 한 번 로그인해야 합니다 |
| [`markitdown`](https://github.com/microsoft/markitdown) | `pip install "markitdown[all]"` | docx·pptx·xlsx 등 오피스 문서를 Markdown으로 변환하는 도구. Claude Code의 Read 도구가 읽지 못하는 오피스 문서를 다룰 때 씁니다 |
| [`pyhwp`](https://github.com/mete0r/pyhwp) | `pip install --pre pyhwp six` | 한글(HWP) 문서에서 텍스트를 뽑는 `hwp5txt`를 제공합니다. 베타 버전만 배포되어 `--pre`가 필요합니다. 의존성에서 빠진 `six`도 함께 설치해야 실행됩니다. HWP 5.0 형식(.hwp)만 읽으며 .hwpx는 읽지 못합니다 |
| [`ffmpeg`](https://ffmpeg.org/) | `winget install Gyan.FFmpeg` | 영상·음성 변환, 자르기, 오디오 추출 등을 하는 미디어 처리 도구. 내려받은 영상을 다루거나 포맷을 바꿀 때 씁니다 |
| [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) | `winget install yt-dlp.yt-dlp` | YouTube 등 웹 사이트에서 영상·음성·자막을 내려받는 도구. `ffmpeg`와 함께 쓰면 포맷 병합과 변환까지 한 번에 합니다 |

### 전역 CLAUDE.md 설정

위 도구들은 설치만 해서는 Claude가 찾아 쓰지 않습니다. 전역 `~/.claude/CLAUDE.md`를
다음과 같이 작성해 두면 Claude가 작업 환경을 알고 상황에 맞는 도구를 고릅니다.
`pdftotext`는 MSYS2(`/ucrt64/bin`)에 포함된 xpdf 계열이어서 따로 설치하지 않으며, 한글 PDF는 `-enc UTF-8`을 붙여야 읽힙니다(`dev-env-windows` 플러그인이 자동으로 붙임). 마지막 줄의
`@andrej-karpathy-skills.md`는 같은 폴더에 둔
[`andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills.git)
지침 파일을 불러옵니다.

```
Korean Response
OS : Windows 11
CLI : Git Bash (prefer), PowerShell
Tool : jq, gh, python, ffmpeg, yt-dlp
Doc reader : pdftotext (pdf), markitdown (docx/pptx/xlsx), hwp5txt (hwp only, not hwpx)

@andrej-karpathy-skills.md
```

### Advisor 설정

[advisor](https://code.claude.com/docs/en/advisor)는 더 강한 모델이 대화 전체를
보고 작업 방향을 검토해 주는 Claude Code 기능입니다. 플러그인 `settings.json`은
`advisorModel` 키를 무시하기 때문에 이 저장소의 플러그인으로는 켤 수 없습니다.
사용자가 직접 설정해야 합니다.

```
/advisor fable     # 사용자 설정(advisorModel)에 저장되어 이후 세션에도 유지됩니다
/advisor off       # 끕니다
claude --advisor fable  # 이번 세션에만 적용합니다
```

- Anthropic API에서만 동작하며 Bedrock, Vertex AI, Foundry에서는 쓸 수 없습니다.
- advisor 모델은 메인 모델과 같거나 더 높은 등급이어야 합니다.
- 서브에이전트는 메인 세션에 설정된 advisor를 그대로 물려받습니다.

### 컨텍스트 압축 도구를 쓰지 않는 이유

- **이득을 원리상 확인할 수 없습니다.** 이런 도구가 보여 주는 절감량은 자기가
  지운 글자 수일 뿐이고 실제 청구액과는 관계가 없습니다. 도구 스스로 효과를
  증명할 방법이 없습니다.
- **그래서 검증 비용이 기대 이득보다 큽니다.** 제대로 재려면 저장소를 리셋해 가며
  교차 A/B를 여러 번 돌려야 합니다. 그만한 시간을 들일 만큼 절감된다는 근거가
  지금은 없습니다.

---

## 직접 추가하기

자세한 내용은 [CONTRIBUTING.md](CONTRIBUTING.md)를 참고하세요.
`plugins/` 아래 기존 플러그인을 복사해 이름을 바꾸고 매니페스트를 고친 뒤
`.claude-plugin/marketplace.json`에 새 플러그인을 등록합니다.
