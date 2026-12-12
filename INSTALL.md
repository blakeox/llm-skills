# LLM Skills Installation

## GitHub Copilot CLI

```bash
git clone https://github.com/blakeox/llm-skills.git ~/Documents/GitHub/llm-skills
cd ~/Documents/GitHub/llm-skills
./scripts/bootstrap-copilot.sh
```

After installing, start a new Copilot CLI session so the updated skills are loaded.

### Update later

```bash
cd ~/Documents/GitHub/llm-skills
git pull
./scripts/bootstrap-copilot.sh
```

## Claude Code

```bash
git clone https://github.com/blakeox/llm-skills.git ~/Documents/GitHub/llm-skills
cd ~/Documents/GitHub/llm-skills
./scripts/install-claude.sh
```

This will:
- Symlink all skills into `~/.claude/skills/`
- Copy agents (with `skills:` frontmatter) into `~/.claude/agents/`
- Copy the house-style rule into `~/.claude/rules/`

Start a new Claude Code session after installing.

### What you get

- 27 skills available as `/skill-name` commands
- 26 specialist agents available as subagent types
- House-style rule auto-loaded into every conversation
- Agents auto-preload their skill dependencies via `skills:` frontmatter

### Update later

```bash
cd ~/Documents/GitHub/llm-skills
git pull
./scripts/install-claude.sh
```

## OpenClaw

### Prerequisites

- OpenClaw installed and onboarded (`openclaw onboard`)
- Gateway running (`openclaw gateway`)

### Install

```bash
git clone https://github.com/blakeox/llm-skills.git ~/Documents/GitHub/llm-skills
cd ~/Documents/GitHub/llm-skills
./scripts/install-openclaw.sh
```

Then add `extraDirs` to your `~/.openclaw/openclaw.json` under `skills.load`:

```json
{
  "skills": {
    "load": {
      "extraDirs": [
        "/Users/YOUR_USERNAME/Documents/GitHub/llm-skills/skills"
      ],
      "watch": true,
      "watchDebounceMs": 250
    }
  }
}
```

Restart the gateway:

```bash
openclaw gateway restart
```

### What you get

- 27 raw skills loaded via `extraDirs` (live — changes in the repo propagate automatically)
- 26 agent-as-skills installed to `~/.openclaw/skills/` (specialist roles as slash commands)
- Orchestrator skill (`/orchestrator`) routes to the right specialist(s)

### Optional: ACP bridge to Claude Code / Codex

Add ACP config to `openclaw.json` to let Ox spawn Claude Code or Codex sessions:

```json
{
  "acp": {
    "enabled": true,
    "dispatch": { "enabled": true },
    "backend": "acpx",
    "defaultAgent": "claude",
    "allowedAgents": ["pi", "claude", "codex", "opencode", "gemini", "kimi"],
    "maxConcurrentSessions": 8
  }
}
```

Install the acpx plugin:

```bash
openclaw plugins install acpx
openclaw config set plugins.entries.acpx.enabled true
openclaw config set plugins.entries.acpx.config.permissionMode approve-all
openclaw config set plugins.entries.acpx.config.nonInteractivePermissions deny
openclaw gateway restart
```

Verify with `/acp doctor` from any channel.

### Update later

```bash
cd ~/Documents/GitHub/llm-skills
git pull
./scripts/install-openclaw.sh
openclaw gateway restart
```

## Codex

```bash
git clone https://github.com/blakeox/llm-skills.git ~/Documents/GitHub/llm-skills
cd ~/Documents/GitHub/llm-skills
./scripts/install-codex.sh
./scripts/verify-codex-skills.sh
```

The installer validates the source bench and renders repository-owned copies into `~/.agents/skills/`, the current Codex user skill directory. It converts skill invocations to `$skill`, generates optional picker metadata, and protects existing unowned directories. Open a fresh session and use the skill picker to verify discovery.

### Migrate a previous Codex install

From the checkout that installed the original bundle, run:

```bash
./scripts/install-codex.sh --migrate-legacy
./scripts/verify-codex-skills.sh
```

The installer recognizes copies and symlinks owned by this checkout in `${CODEX_HOME:-$HOME/.codex}/skills`. After installing the new copies, it moves the recognized legacy entries to the printed backup directory outside the skill search path. Entries from another checkout or source stay in place. For rollback, move the newly installed bundle directories out of `~/.agents/skills/` and return the archived entries to their original skills directory.

To install into a specific project's trusted checkout, pass its skill directory to both scripts:

```bash
./scripts/install-codex-skills.sh /path/to/project/.agents/skills
./scripts/verify-codex-skills.sh /path/to/project/.agents/skills
```

Prefer a single copy of each skill name across user and project scopes. See [Codex skill locations](https://learn.chatgpt.com/docs/build-skills).

### Codex CLI and configuration

Use the [stable Codex CLI](https://github.com/openai/codex/releases/latest) and update it through the package manager that installed it. For an npm install, run `npm install -g @openai/codex@latest` and confirm the executable with `command -v codex` and `codex --version`.

For an interactive workstation, a good default in the top-level section of `~/.codex/config.toml` is:

```toml
sandbox_mode = "workspace-write"
approval_policy = "on-request"
```

These settings allow normal repository edits and allow you to review requests for writes outside the workspace. Edit the existing keys in place. Keep provider credentials and local MCP settings out of repository config. Use a trusted project's `.codex/config.toml` for project-specific overrides and keep its `AGENTS.md` focused on repository-specific commands and boundaries. The markdown in `codex/agents/` is reference material. Native custom agents use TOML definitions in `.codex/agents/` or `~/.codex/agents/`. See [Codex configuration](https://learn.chatgpt.com/docs/config-file/config-basic) and [subagents](https://developers.openai.com/codex/subagents).

### Provider skill migration

Version `0.10.0` consolidates provider-specific skill commands into `platform-ship`:

```text
$platform-ship AWS production release
$platform-ship Cloudflare Worker release
$platform-ship Apple App Store submission
```

Provider-specific agents remain available and route through the consolidated skill. Retired Codex directories are removed only when their repository ownership marker matches exactly.

### Update later

```bash
cd ~/Documents/GitHub/llm-skills
git pull
./scripts/install-codex.sh
./scripts/verify-codex-skills.sh
```

## Verify manually

```bash
# Copilot
ls ~/.copilot/skills

# Claude Code
ls ~/.claude/skills ~/.claude/agents ~/.claude/rules

# OpenClaw
ls ~/.openclaw/skills
# Raw skills load via extraDirs — check with /acp doctor or gateway logs

# Codex
ls ~/.agents/skills
```

## Notes

- The canonical published skill list lives in `skills/manifest.txt`.
- Skills are the shared vocabulary across all platforms.
- Agents are platform-specific wrappers that compose skills into specialist roles.
- The orchestrator (available on all platforms) routes tasks to the right specialist(s).
- `scripts/validate-skill-bench.py` rejects stale skill entrypoints, manifest drift, broken references, retired invocations, oversized entrypoints, and missing trigger cases.
