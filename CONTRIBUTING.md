# Contributing / 기여 가이드

How to add components to this marketplace.
이 마켓플레이스에 구성요소를 추가하는 방법입니다.

---

## Add a new plugin / 새 플러그인 추가

1. Copy an existing plugin, then delete what the new plugin does not ship:

   ```bash
   cp -r plugins/dev-pack plugins/my-plugin
   ```

2. Edit `plugins/my-plugin/.claude-plugin/plugin.json`:
   - Change `name` (kebab-case, unique), `displayName`, `description`, `version`.
   - Add `hooks` / `mcpServers` keys only if the new plugin ships those files
     (`plugins/dev-env-windows/.claude-plugin/plugin.json` shows `hooks`).

3. Register it in `.claude-plugin/marketplace.json` — add an entry to the
   `plugins` array. `source` is an explicit relative path from the marketplace
   root and **must start with `./`**:

   ```json
   {
     "name": "my-plugin",
     "source": "./plugins/my-plugin",
     "description": "What it does.",
     "version": "0.1.0"
   }
   ```

4. Test locally: `/plugin marketplace update Personal-Plugins` then
   `/plugin install my-plugin@Personal-Plugins`.

---

## Add a meta-plugin (bundle) / 메타 플러그인(묶음) 추가

A **meta-plugin** declares `dependencies` on other plugins so installing it
pulls them all in. Use this to group external plugins into a single install. A
plugin that ships skills must **not** also declare `dependencies` — Claude
Desktop silently drops that plugin's own skills (see the `dev-pack-bundle`
section in `README.md`). Keep them apart: `dev-pack` carries the workflow skills, and the
skill-less `dev-pack-bundle` carries the `dependencies`.

메타 플러그인은 `dependencies`로 다른 플러그인들을 선언해, 설치 한 번으로 여러
플러그인을 함께 끌어옵니다. 외부 플러그인을 하나로 묶을 때 사용합니다. 스킬을
포함하는 플러그인은 `dependencies`를 **함께 선언하면 안 됩니다** — Claude
Desktop이 그 플러그인의 자기 스킬을 조용히 드롭합니다(`README.md`의 `dev-pack-bundle`
절 참고). 둘은 분리합니다 — `dev-pack`이 워크플로 스킬을, 스킬이 없는
`dev-pack-bundle`이 `dependencies`를 담당합니다.

1. Create `plugins/<name>/.claude-plugin/plugin.json` with a `dependencies`
   array. Each entry is a plugin name, or an object when it lives in another
   marketplace or needs a version range:

   ```json
   {
     "name": "my-bundle",
     "version": "0.1.0",
     "description": "...",
     "dependencies": [
       { "name": "feature-dev", "marketplace": "claude-plugins-official" },
       { "name": "secrets-vault", "version": "~2.1.0" }
     ]
   }
   ```

   - Bare string (`"audit-logger"`) — same marketplace, latest version.
   - `marketplace` — resolve the dependency in a **different** marketplace.
   - `version` — a semver range (`~2.1.0`, `^2.0`, `>=1.4`, `=2.1.0`); omit to
     track the latest.

2. To depend on plugins from another marketplace, add that marketplace to
   `allowCrossMarketplaceDependenciesOn` at the **root** of
   `.claude-plugin/marketplace.json`. Without it, cross-marketplace deps fail to
   auto-install:

   ```json
   "allowCrossMarketplaceDependenciesOn": ["claude-plugins-official"]
   ```

3. Register the meta-plugin in `marketplace.json` like any other plugin (step 3
   above).

- The installer must already have the dependency's marketplace added
  (`claude plugin marketplace add …`); otherwise deps surface as
  `dependency-unsatisfied`. 설치하는 쪽에 의존성의 마켓플레이스가 미리 추가돼
  있어야 합니다.
- `claude plugin prune` removes auto-installed deps once no plugin needs them.
- Companion plugins the user may want to turn off on their own go in
  `optionalDependencies` (same entry format as `dependencies`, Claude Code
  2.1.331+). They install with the meta-plugin but can be disabled or
  uninstalled individually, and a missing marketplace only leaves that one out
  instead of failing the whole meta-plugin. Keep required plugins (e.g.
  `dev-pack` in `dev-pack-bundle`) in `dependencies`.
  사용자가 따로 끌 수 있어야 하는 동반 플러그인은 `optionalDependencies`에
  `dependencies`와 같은 형식으로 선언합니다(Claude Code 2.1.331 이상). 메타
  플러그인과 함께 설치되지만 하나씩 끄거나 지울 수 있습니다. 마켓플레이스가 없으면
  그 플러그인만 빠집니다. 반드시 필요한 플러그인(예: `dev-pack-bundle`의 `dev-pack`)은
  `dependencies`에 둡니다.

---

## Add a skill / 스킬 추가

Create `plugins/<plugin>/skills/<skill-name>/SKILL.md`. It is auto-discovered.

`plugins/<plugin>/skills/<skill-name>/SKILL.md`를 만듭니다. 자동으로 검색됩니다.

```markdown
---
name: my-skill
description: 무엇을 하는 스킬인지, 어떤 요청에 쓰는지, 어떤 경우에는 쓰지 않는지를 한국어로 적는다.
---

스킬이 호출된 뒤 Claude가 따를 지시.
```

- `description` is the trigger. Write it in Korean like the existing skills:
  what the skill does, example requests, and when not to use it.
- Optional frontmatter: `model`, `allowed-tools`, `disallowedTools`.

---

## Add a subagent / 서브에이전트 추가

Create `plugins/<plugin>/agents/<agent-name>.md`. Auto-discovered.

```markdown
---
name: my-agent
description: When Claude should delegate to this agent.
tools:
  - Read
  - Grep
---

The agent's system prompt.
```

- `name` and `description` are required. `tools` restricts what it can call.

---

## Add hooks / 훅 추가

Edit `plugins/<plugin>/hooks/hooks.json` and ensure `plugin.json` has
`"hooks": "./hooks/hooks.json"`.

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          { "type": "command", "command": "\"${CLAUDE_PLUGIN_ROOT}\"/scripts/format.sh" }
        ]
      }
    ]
  }
}
```

- Use `${CLAUDE_PLUGIN_ROOT}` for paths inside the plugin.
- Common events: `SessionStart`, `UserPromptSubmit`, `PreToolUse`, `PostToolUse`, `Stop`.

---

## Add an MCP server / MCP 서버 추가

Edit `plugins/<plugin>/.mcp.json` and ensure `plugin.json` has
`"mcpServers": "./.mcp.json"`.

```json
{
  "mcpServers": {
    "my-server": {
      "command": "npx",
      "args": ["-y", "@scope/my-mcp-server"],
      "env": { "API_KEY": "${user_config.api_key}" }
    }
  }
}
```

- Variables: `${CLAUDE_PLUGIN_ROOT}`, `${CLAUDE_PROJECT_DIR}`, `${user_config.KEY}`,
  and any environment variable.

---

## Conventions / 규칙

- Plugin and skill `name` values are **kebab-case** and unique.
- Bump a plugin's `version` on every meaningful change.
- Keep each plugin focused; prefer several small plugins over one giant one.
- 플러그인·스킬 `name`은 **kebab-case**로 고유하게. 변경 시 `version`을 올리고,
  하나의 거대한 플러그인보다 작고 집중된 여러 플러그인을 선호하세요.
- Run `bash scripts/validate.sh` before committing. CI runs the same script on
  every push to `master` and every pull request.
- 커밋하기 전에 `bash scripts/validate.sh`를 실행합니다(jq 필요). marketplace
  항목과 플러그인 디렉터리의 대응, 두 매니페스트의 `version` 일치,
  `<플러그인>:<이름>` 참조가 실제 스킬·에이전트·출력 스타일을 가리키는지,
  스킬·에이전트·출력 스타일의 frontmatter(`name`이 파일·디렉터리 이름과 같은지,
  `description`이 있는지), 셸 스크립트 문법, 보이지 않는 유니코드 문자를
  확인하고 `shellcheck`와 `claude` CLI가 있으면 `shellcheck`와
  `claude plugin validate`도 돌립니다. CI도 `master` push와 pull request마다 같은
  스크립트를 실행합니다.
