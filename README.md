# Roadmap Skill

A zero-dependency skill, delivered as a **Claude Code plugin marketplace** and also installable into **Codex**, **AGY**, and **Grok**, that turns any repository's `ROADMAP.md` into a live, dependency-sorted Kanban board with parallel multi-CLI execution, a built-in codebase auditor, and a dedicated git commit review workspace.

**Contents:** [Install](#install) · [Upgrade](#upgrade) · [Uninstall](#uninstall) · [Prerequisites & `doctor`](#prerequisites--doctor) · [CLI usage](#cli-usage) · [Repository layout](#repository-layout) · [Testing](#testing) · [CI](#continuous-integration)

## Features

- **Live Local Kanban Board & Dependency Map** — **Columns**, **By Epic**, and interactive pan/zoom **Dependency Map** served from a lightweight per-repo local HTTP server (`127.0.0.1:47950+`), with color-coded category pills (**Bug** red, **Feature** orange, **Security** blue) and dark/light themes.
- **Dedicated Run Commits Workspace (`/commits`)** — Inspect accumulated commits and diffs per ticket run with **All / Unmerged** rail filtering, **Commits | Files Changed** tabs, a vertical git timeline, lazy-loaded unified diffs, one-click **Merge to Main**, and bidirectional links between every ticket and its commits.
- **Parallel Ticket Execution (1–4 Worktrees)** — Run up to 4 independent tickets concurrently in isolated `.roadmap/worktrees/<ID>` checkouts on `roadmap/<id>` branches, with a cross-process `.roadmap/merge.lock` serializing merges and `ROADMAP.md` updates plus targeted `finish --id <ID>`.
- **Auto-Start 3-Stage Pipeline (`Planner → Builder → Tester`)** — Auto-detects installed CLIs (`claude`, `codex`, `agy`, `grok`) and their available models/effort levels, with per-stage pickers, opt-in **Plan Approval**, **UI Mockup First**, and **Auto-Commit & Push** toggles.
- **Standalone Codebase Audit (`Audit Repo`)** — Runs read-only repo audits via SSE with explicit scope chips (**Bugs & Security**, **Refactoring**, **Features & Gaps**), compact 1-line expandable findings, master **Select all**, and one-click promotion into `ROADMAP.md` tickets.
- **Jira-Style Ticket Modal & SSE Live Console** — 2-column detail modal with status controls, per-ticket comments fed directly back into agent prompts, required `--reason`/`--resolve` notes on Blocked tickets, and real-time color-coded streaming console logs.
- **100% Portable, Zero Dependencies, No Database** — Python 3.13+ standard library only (`scripts/roadmap.py` thin CLI entrypoint + modular `scripts/roadmap_pkg/`), backed purely by `ROADMAP.md`, Git, and atomic `.roadmap/*.json` files.
- **Guided Setup (`doctor`)** — Detects your OS, Linux distro, and package manager, checks Python, git, and agent CLIs, and prints the exact Homebrew / apt / dnf / pacman / zypper / apk / WinGet / Scoop / Chocolatey commands for anything missing (opt-in `--fix` installs them).

## How It Builds & Organizes Your Roadmap

Whether you are starting a **greenfield** repo or adopting `/roadmap` in a **brownfield** project:

1. **Reads Existing Docs & Git History** — Scans `README.md`, `PRD.md`, `docs/`, ADRs, `TODO`s, existing `ROADMAP.md` (if present), and recent `git log` commits so completed work is preserved as Done and remaining work is captured accurately.
2. **Extracts Explicit Dependencies (`[depends: ID]`)** — Links every task to its upstream prerequisites (for example, `APP-101` schema → `APP-102` auth → `APP-201` workspaces → `APP-202` billing).
3. **Topologically Sorts into Dev Order (`#1..#N`)** — Resolves the dependency graph so foundations always precede features that build on them, flags unmet prerequisites (`After APP-202`), and automatically identifies the next unblocked **Ready** tickets for **Auto-Start**.
4. **Populates All Board Views Automatically** — Renders **Columns**, **By Epic**, **Dependency Map**, and **Run Commits (`/commits`)** directly from `ROADMAP.md` and Git with zero manual board maintenance.

## Example Prompts (User Journey)

Once installed, open your coding CLI (`claude`, `codex`, `agy`, or `grok`) inside any repository and invoke the skill: `/roadmap:roadmap` in Claude Code (plugin skills are namespaced as `/<plugin>:<skill>`; Claude also picks the skill automatically when you ask about your roadmap), or `/roadmap` in the other CLIs:

**1. Brownfield repo (adopt from existing docs & git history):**
```text
/roadmap Scan our README, docs/PRD.md, and git history to create ROADMAP.md with completed work marked done, remaining work organized into epics with [depends: ID] links, and open the live Kanban board.
```

**2. Greenfield project (plan from a rough idea):**
```text
/roadmap We're building a SaaS invoicing app (Next.js + Postgres + Stripe). Break the MVP into epics and stories in strict development order with explicit dependencies, tag UI screens [UI: HTML Mockup First], and launch the board.
```

**3. Audit your codebase and promote findings into tickets:**
1. Click **Audit Repo** in the board toolbar, choose scope (**Bugs & Security**, **Refactoring**, **Features & Gaps**) and depth (**Quick** or **Deep**), and stream the read-only audit live.
2. Expand any finding to inspect impact and code, check the ones you want (or click **Select all**), and click **Add Selected to ROADMAP.md**.

**4. Hands-free parallel execution with Auto-Start:**
1. Click **Agents** in the board toolbar to assign **Planner** (`claude`), **Builder** (`codex`), and **Tester** (`agy`), keep **Git Worktree Isolation** ON, and set **Max Parallel Tickets** (`1`–`4`).
2. Flip **Auto-Start** ON — the scheduler fills up to your parallel limit, streams live progress per ticket, pauses only on explicit approval gates, and lets you inspect every accumulated commit and diff in **Commits (`/commits`)** before or after merging.

## Previews & Mockups

All previews below use sample `acme-app` data and render directly on GitHub as animated vector SVGs:

### Live Kanban Board
<img src="docs/mockups/kanban-board-preview.svg" alt="Kanban Board Preview" width="100%" />

### Dedicated Run Commits & Diffs (`/commits`)
<img src="docs/mockups/run-commits-mockup.svg" alt="Run Commits Workspace Preview" width="100%" />

### Standalone Codebase Audit & Compact Findings Importer
<img src="docs/mockups/audit-findings-mockup.svg" alt="Standalone Codebase Audit Findings Preview" width="100%" />

### Interactive Dependency Map
<img src="docs/mockups/dependency-map-mockup.svg" alt="Dependency Map Preview" width="100%" />

### Agent Pipeline Roles (`Planner → Builder → Tester`) & Git Worktree Isolation
<img src="docs/mockups/agent-roles-mockup.svg" alt="Agent Roles Configuration" width="100%" />

### SSE Live Streaming Console
<img src="docs/mockups/live-console-mockup.svg" alt="Live Streaming Console" width="100%" />

## Install

### Claude Code (plugin marketplace — recommended)

This repository is a Claude Code **plugin marketplace** (`roadmap-marketplace`) that publishes one plugin, `roadmap`.

**Inside Claude Code:**

```text
/plugin marketplace add pacphi/roadmap
/plugin install roadmap@roadmap-marketplace
```

Then run `/reload-plugins` (or restart Claude Code). The skill is available as `/roadmap:roadmap`.

**From a terminal (Linux, macOS, Windows):**

```bash
claude plugin marketplace add pacphi/roadmap
```

```bash
claude plugin install roadmap@roadmap-marketplace
```

Options:

- `--scope user` (default) installs for you in every project; `--scope project` records the plugin in the repo's `.claude/settings.json` so teammates are prompted to install it; `--scope local` applies to this checkout only.
- To install a specific branch or tag: `claude plugin marketplace add pacphi/roadmap#v1.0.0`.
- From a local clone (for development): `claude plugin marketplace add ./path/to/roadmap`.

Verify:

```bash
claude plugin list
```

### Codex, AGY / Antigravity, and Grok (script installers)

These CLIs have no plugin marketplace, so the installers copy (or symlink) the standalone skill directory, `plugins/roadmap/skills/roadmap`, into each CLI that is detected (`~/.codex/skills`, `~/.agents/skills`, `~/.gemini/antigravity-cli/skills`, `~/.grok/skills`). If the `claude` CLI is on your PATH, the installers also register the marketplace and install the plugin for Claude Code (pass `--no-claude-plugin` / `-NoClaudePlugin` to copy the skill into `~/.claude/skills` instead).

**Linux & macOS:**

```bash
git clone https://github.com/pacphi/roadmap.git
```

```bash
cd roadmap && ./install.sh
```

**Windows (PowerShell 7 or Windows PowerShell 5.1):**

```powershell
git clone https://github.com/pacphi/roadmap.git
cd roadmap
.\install.ps1
```

Installer options:

| | Linux / macOS (`install.sh`) | Windows (`install.ps1`) |
|---|---|---|
| Copy instead of symlink | `--copy` | always copies |
| Install into specific skill roots only | `--targets DIR1,DIR2` | `-Targets "DIR1,DIR2"` |
| Skip the Claude Code plugin step | `--no-claude-plugin` | `-NoClaudePlugin` |
| Install even without Python 3.13+ | `--skip-python-check` | `-SkipPythonCheck` |
| Uninstall | `--uninstall` | `-Uninstall` |

Both installers stop before changing anything if Python 3.13+ is not on your PATH (see [Supported versions](#supported-versions)), and finish by running `roadmap.py doctor` so you can see right away if anything else is missing.

## Upgrade

### Claude Code plugin

Refresh the marketplace, then update the plugin:

```bash
claude plugin marketplace update roadmap-marketplace
```

```bash
claude plugin update roadmap@roadmap-marketplace
```

Restart Claude Code (or run `/reload-plugins`) to load the new version. Inside Claude Code you can do the same from `/plugin` → **Marketplaces** → `roadmap-marketplace` → **Update**. Enable auto-update for the marketplace there if you want new releases picked up at startup.

Your boards are unaffected by upgrades: per-repo state lives in each repository's `.roadmap/` directory, and settings live in your user state directory, never inside the plugin's install folder.

### Codex, AGY, Grok

- **Symlink installs** (the default on Linux/macOS) follow your clone, so `git pull` in the clone is the whole upgrade.
- **Copy installs** (`--copy`, and always on Windows): `git pull`, then run the installer again (`./install.sh --copy` or `.\install.ps1`); it replaces the old copy.

## Uninstall

### Claude Code plugin

```bash
claude plugin uninstall roadmap@roadmap-marketplace
```

To also forget the marketplace:

```bash
claude plugin marketplace remove roadmap-marketplace
```

(Inside Claude Code: `/plugin uninstall roadmap@roadmap-marketplace` and `/plugin marketplace remove roadmap-marketplace`.) If you installed with `--scope project`, add `--scope project` to the uninstall command, or remove the entry from `.claude/settings.json`.

### Codex, AGY, Grok (and the Claude Code plugin, if the installer added it)

```bash
./install.sh --uninstall
```

```powershell
.\install.ps1 -Uninstall
```

The installers never delete the source clone. To remove all traces from a project, delete its `.roadmap/` directory (it is git-ignored automatically).

## Supported versions

We support the three newest Python and Node.js release lines that are still in upstream support (not end-of-life). The minimums are enforced, not just recommended:

| Runtime | Supported | Minimum | Needed for |
|---|---|---|---|
| Python | 3.13, 3.14, 3.15 | **Python 3.13+** | Running the skill (`roadmap.py`) and the Python test suites |
| git | 2.20 or newer | git 2.20+ | Worktrees, history, and the commits view |
| Node.js | 22, 24, 26 | **Node.js 22+** | Optional: installing agent CLIs with npm, the Claude Code CLI, and the Playwright UI tests |

Where each minimum is enforced:

| Check | What happens below the minimum | Override |
|---|---|---|
| `roadmap.py` runtime guard | Every command except `doctor` exits with code 1 and `requires Python 3.13+ (found X.Y.Z)`, before reading any file | `ROADMAP_SKIP_PYTHON_CHECK=1` (unsupported; for experiments only) |
| `roadmap.py doctor` | Reports Python, git, or Node below the minimum as a failed check and prints the upgrade command for your package manager; exits 1 if Python or git is too old | — |
| `install.sh` | Stops with exit code 1 before cloning or copying anything if no `python3`/`python` 3.13+ is on `PATH` (uninstall never checks) | `--skip-python-check` |
| `install.ps1` | Same, probing `python`, `python3`, and `py -3` (the Microsoft Store `python` alias is detected and skipped) | `-SkipPythonCheck` |
| `tests/ui` (`npm ci`) | `engines: {"node": ">=22"}` with `engine-strict=true` in `tests/ui/.npmrc` makes npm fail with `EBADENGINE` | — |
| `tests/ui/playwright.config.ts` | Throws before any test runs on Node < 22 (covers `npx playwright test` without `npm ci`) | — |
| CI | Tests run on Python 3.13, 3.14, 3.15; install and UI jobs on Node.js 22, 24, 26; on Ubuntu, macOS, and Windows | — |

`tests/test_version_policy.py` fails if any of these places drifts from the others. When a new release line ships: bump `MIN_PYTHON` / `MIN_NODE` in `scripts/roadmap_pkg/doctor.py` and `MIN_PYTHON` in `scripts/roadmap.py`, the installers' minimums, `tests/ui/package.json` `engines` and `MIN_NODE_MAJOR` in `playwright.config.ts`, the CI matrices, `.python-version` / `.nvmrc`, and `target-version` in `pyproject.toml`. The test tells you which one you missed.

## Prerequisites & `doctor`

The skill needs **Python 3.13+** and **git 2.20+** (see [Supported versions](#supported-versions)). Auto-Start, Run Ticket, and Audit Repo also need at least one agent CLI (`claude`, `codex`, `agy`, or `grok`). Check a machine with:

```bash
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py doctor
```

`doctor` detects the operating system (and Linux distribution), finds the package manager, checks each prerequisite, and prints the exact commands to install what is missing:

| Platform | Package manager used |
|---|---|
| macOS | Homebrew (prints the Homebrew bootstrap command if `brew` is missing) |
| Debian, Ubuntu, Mint | apt |
| Fedora, RHEL, Rocky, Alma, Amazon Linux | dnf (falls back to yum) |
| Arch, Manjaro | pacman |
| openSUSE, SLES | zypper |
| Alpine | apk |
| Windows | WinGet, then Scoop, then Chocolatey |

Agent CLIs are installed with their official installers or npm (for example `npm install -g @anthropic-ai/claude-code`).

Flags: `--json` for machine-readable output; `--fix` to run the recommended package-manager commands (it asks before each one, and skips everything when there is no terminal); `--fix --yes` to run them without prompting. `doctor` never runs `curl | bash` bootstrap scripts for you, and on Linux it uses `sudo`. In Claude Code you can simply ask "check whether I have everything /roadmap needs".

## CLI Usage

The skill drives everything through one script. From a clone, it lives at `plugins/roadmap/skills/roadmap/scripts/roadmap.py`; in an installed plugin, the skill refers to it as `${CLAUDE_SKILL_DIR}/scripts/roadmap.py`.

```bash
# Check prerequisites and get OS-specific install commands
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py doctor

# Show dependency-sorted checklist & open live Kanban board
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py board --open ROADMAP.md

# Configure Planner / Builder / Tester CLIs, worktree isolation, parallel limit (1-4), and auto-push
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py agents \
  --planner claude --builder codex --tester agy \
  --worktrees on --max-parallel 3 --auto-push off ROADMAP.md

# Enable Auto-Start (fills up to max-parallel unblocked tickets)
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py auto-start on ROADMAP.md

# Mark a specific ticket Done with deliverables (auto-merges worktree under merge.lock & starts next)
python3 plugins/roadmap/skills/roadmap/scripts/roadmap.py finish \
  --id APP-202 \
  --summary "Implemented webhook idempotency guard" \
  --detail "Added unique webhook_events index and replay check" \
  --detail "Verified via unit and integration tests" \
  ROADMAP.md
```

On Windows, use `py -3` or `python` in place of `python3`.

## Repository Layout

```text
.claude-plugin/marketplace.json        # marketplace "roadmap-marketplace" (lists the plugin below)
plugins/roadmap/
  .claude-plugin/plugin.json           # plugin manifest (name, version, author, license)
  skills/roadmap/                      # the skill (also what install.sh / install.ps1 copy)
    SKILL.md, WORKFLOW.md              # agent instructions
    scripts/roadmap.py                 # thin CLI entrypoint
    scripts/roadmap_pkg/               # stdlib-only implementation (see Architecture)
    scripts/*_template.html            # board, commits, and analytics UIs
    audit/                             # bundled read-only audit sub-skill
  evals/                               # LLM-graded skill evals for `claude plugin eval`
install.sh, install.ps1                # installers for Codex / AGY / Grok (+ Claude plugin delegation)
tests/                                 # Python test suites (stdlib unittest)
tests/ui/                              # Playwright UI tests
```

## Architecture

Zero external packages and no database: `scripts/roadmap.py` is a thin CLI entrypoint delegating to focused Python stdlib modules (all paths below are relative to `plugins/roadmap/skills/roadmap/`):

- `scripts/roadmap.py` — Thin CLI entrypoint and compatibility facade
- `scripts/roadmap_pkg/parser.py` — `ROADMAP.md` parser, topological sort, and status updates
- `scripts/roadmap_pkg/storage.py` — Atomic file writes, `.roadmap/merge.lock`, config, and history
- `scripts/roadmap_pkg/git_ops.py` — Git worktree lifecycle, serialized merge, and opt-in auto-push
- `scripts/roadmap_pkg/commits.py` — Live `git log` / `git show` commit listing, diff parsing, and board summary
- `scripts/roadmap_pkg/cli_models.py` — Installed CLI detection, dynamic model discovery, and command builders
- `scripts/roadmap_pkg/runner.py` — Multi-stage ticket pipeline, comments, mockups, and approval gates
- `scripts/roadmap_pkg/audit.py` — Standalone read-only audit runner, markdown parser, and ROADMAP importer
- `scripts/roadmap_pkg/server.py` — Local Kanban + SSE + `/commits` HTTP server
- `scripts/roadmap_pkg/analytics.py` — Velocity, burndown, epic, and churn analytics for `/analytics`
- `scripts/roadmap_pkg/doctor.py` — Prerequisite detection and OS-aware install recommendations
- `scripts/board_template.html`, `scripts/commits_template.html`, `scripts/analytics_template.html` — Self-contained UI templates

## Testing

All Python suites use the standard library's `unittest` (no install needed). From the repository root:

```bash
python3 -m unittest discover -s tests -v
```

| Suite | What it covers |
|---|---|
| `tests/test_roadmap.py` | Unit and integration tests of the parser, runner, worktrees, HTTP server, audits, and commits |
| `tests/test_scenarios.py` | End-to-end CLI journeys in real git repos; 250 seeded random dependency graphs (property tests of the dev-order sort); format preservation; a full Planner → Builder → Tester run with a deterministic fake agent inside a git worktree |
| `tests/test_skill_contract.py` | Every `roadmap.py …` command shown in SKILL.md, WORKFLOW.md, and README must parse with the real CLI; prose rules (blocked needs `--reason`/`--resolve`, `Question:` lines, gate tags) are backed by code |
| `tests/test_plugin_manifest.py` | Marketplace and plugin manifests, skill frontmatter, portable paths, links; runs `claude plugin validate --strict` when `claude` is installed |
| `tests/test_install.py` | Install checks: real `claude plugin` install, upgrade, project scope, and uninstall in an isolated home; `install.sh` (copy, symlink, detection, Claude delegation, piped install, Python 3.13+ gate); `install.ps1` (Windows and PowerShell 7 on Linux/macOS). Each install is smoke-tested by running the installed script |
| `tests/test_doctor.py` | Platform and distro detection, package-manager choice, and recommendations for macOS, Windows, and seven Linux families; Python/git/Node minimums; `--fix` confirmation behaviour |
| `tests/test_version_policy.py` | Python 3.13+ and Node.js 22+ minimums agree across the runtime guard, `doctor`, both installers, `tests/ui`, `pyproject.toml`, and the CI matrices |
| `tests/test_evals.py` | Structure of the LLM eval suite; every grader regex is checked against matching and non-matching tool calls; scaffolds build working repos |

**UI tests (Playwright).** Requires Node.js 22+ (22, 24, or 26; `npm ci` refuses older versions) and Python 3.13+:

```bash
cd tests/ui && npm ci && npx playwright install --with-deps chromium && npx playwright test
```

Each test starts its own throwaway git repository and board server, then checks the Kanban columns, dev-order badges, KPIs, search and filters, theme persistence, By Epic and Dependency Map views, the ticket modal (keyboard access, blocking, comments), Auto-Start persistence, the Agents and Audit dialogs, `/commits` diffs, `/analytics`, the server's security checks (Host, token, Origin, and Content-Type), an axe-core WCAG scan, and a phone-sized viewport.

**Skill evals (LLM-graded).** `plugins/roadmap/evals/` holds `claude plugin eval` cases. Each one checks how an agent uses the skill: status mode stays read-only, blocking goes through the script with a reason and resolution, `doctor` gives advice without installing anything, dependency order is respected, and a greenfield ROADMAP.md is planned with correct `[depends:]` links. These cases make real model calls (Linux/macOS, needs `bubblewrap` and `socat` on Linux):

```bash
cd plugins/roadmap && claude plugin eval . --trust-plugin --scaffold --allow-tools "Bash(python3 *)" "Bash(git *)" Edit Write --no-publish
```

## Continuous Integration

`.github/workflows/ci.yml` runs on every push and pull request:

- **Lint:** actionlint, ruff, byte-compilation, shell syntax, and a parse check of the embedded board JavaScript.
- **Plugin:** `claude plugin validate --strict` for the marketplace and the plugin.
- **Tests:** all Python suites on Ubuntu, macOS, and Windows × Python 3.13, 3.14, and 3.15, with coverage.
- **Install check:** on Ubuntu, macOS, and Windows × Node.js 22, 24, and 26 (the Claude Code CLI runs on Node), installs from the GitHub marketplace and the local checkout, smoke-tests the installed copy, upgrades, uninstalls, and runs `install.sh` / `install.ps1` (including under Windows PowerShell 5.1).
- **UI:** the Playwright suite on Ubuntu, macOS, and Windows × Node.js 22, 24, and 26.

`.github/workflows/skill-evals.yml` runs the LLM evals weekly and on demand, when an `ANTHROPIC_API_KEY` repository secret is set. Dependabot (`.github/dependabot.yml`) keeps the GitHub Actions, the Playwright toolchain, and the Python dev tools up to date. **Version policy:** see [Supported versions](#supported-versions) (currently Python 3.13, 3.14, and 3.15, and Node.js 22, 24, and 26). Single-version jobs (lint, plugin validation) use the newest line from `.python-version` and `.nvmrc`. When a new line is released, add it to the CI matrices and those files, and drop the oldest.

## License

MIT
