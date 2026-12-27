# AI Project Skills (`ai-project-skills`)

> Universal, framework-agnostic AI agent skills, rules, and governance runbooks compliant with the **Anthropic Skill Standard** and **Google Antigravity**.

---

## 🎯 Purpose & Philosophy

As AI-assisted software engineering matures, developers encounter two major failure modes:
1. **Context Regurgitation:** Agents repeatedly re-summarize past conversations, causing context bloat, slow generation, and token fatigue.
2. **Knowledge Silos:** Specialized procedures (e.g. error logging workflows, pre-commit security audits, focus guards) are reinvented or forgotten across different repositories.

**`ai-project-skills`** serves as a **Central Skills Hub**—a standalone repository holding reusable agent behaviors that can be imported into any software project, regardless of language or framework.

---

## 🏛️ Architecture: The "Hub-and-Spoke" Git Model

When managing AI agent skills across multiple Git repositories, teams often struggle with where skills should live:

### ❌ The Anti-Pattern: Skills on an Isolated Feature Branch
If skills live on a side-branch (e.g., `agent-skills`), you hit immediate friction:
- When you checkout `main` or another feature branch, your skills disappear.
- Merging the skills branch into `main` can pollute commit history with tooling edits.
- Skills cannot easily be shared with other codebases.

###  The Solution: The Hub-and-Spoke Pattern

```
                       ┌─────────────────────────┐
                       │    ai-project-skills    │  (This Central Hub)
                       │  Universal Agent Skills │
                       └────────────┬────────────┘
                                    │
               ┌────────────────────┴────────────────────┐
               │ ./scripts/install-to-project.sh         │
               ▼                                         ▼
   ┌───────────────────────┐                 ┌───────────────────────┐
   │ Project A (e.g. Web)  │                 │ Project B (e.g. CLI)  │
   │ .agents/ on `main`    │                 │ .agents/ on `main`    │
   ├───────────────────────┤                 ├───────────────────────┤
   │ • session-focus-router│                 │ • session-focus-router│
   │ • error-logger        │                 │ • error-logger        │
   │ + Project-specific    │                 │ + Project-specific    │
   │   (Next.js / Keycloak)│                 │   (Go / Rust / gRPC)  │
   └───────────────────────┘                 └───────────────────────┘
```

1. **Central Hub (`ai-project-skills`):** Maintains generic, cross-cutting skills that apply to any project (context control, security checklists, error logging).
2. **Project Repositories:** Generic skills are copied into `.agents/` on the project's **`main` / `master` branch**! Because every new feature branch is branched off `main`, **all branches automatically inherit the entire agent skill set from day one**.
3. **Project-Specific Skills:** Any skill that relies on a specific tech stack (e.g., Keycloak OIDC, Prisma migrations, Docker Compose) lives directly inside that project's `.agents/skills/`.

---

## 📦 Included Universal Skills

| Skill | Directory | Purpose |
| :--- | :--- | :--- |
| **`session-focus-router`** | [`skills/session-focus-router/`](./skills/session-focus-router/SKILL.md) | Enforces 3-line delta state headers, suppresses unrequested recaps, and gates executive reports behind explicit keywords. |
| **`error-logger`** | [`skills/error-logger/`](./skills/error-logger/SKILL.md) | Standardizes engineering incident logging into `ERRORS_AND_TROUBLESHOOTING.md` using the Error → Cause → Fix taxonomy. |
| **`pre-commit-security-audit`** | [`skills/pre-commit-security-audit/`](./skills/pre-commit-security-audit/SKILL.md) | Automated pre-commit bash script checking for private key staging, secret leaks, and unpinned network ports. |

---

## 📜 Included Always-On Rules

| Rule | File | Purpose |
| :--- | :--- | :--- |
| **`active-focus`** | [`rules/active-focus.md`](./rules/active-focus.md) | Universal rule preventing conversational regurgitation and enforcing link-based context referencing. |
| **`error-logging`** | [`rules/error-logging.md`](./rules/error-logging.md) | Mandates that any resolved runtime or build failure be permanently recorded for team learning. |

---

## 🚀 How to Install into Any Project

Run the installer script for your OS pointing to your target project:

**Linux / macOS (Bash):**
```bash
./scripts/install-to-project.sh /path/to/my-project
```

**Windows (PowerShell):**
```powershell
.\scripts\install-to-project.ps1 -TargetDir "C:\path\to\my-project"
```
*(Preserves existing project-specific files in `.agents\skills\` and `.agents\rules\` by default; pass `-Force` to overwrite.)*

This safely creates:
```
my-project/
└── .agents/
    ├── rules/
    │   ├── active-focus.md
    │   └── error-logging.md
    └── skills/
        ├── session-focus-router/
        ├── error-logger/
        └── pre-commit-security-audit/
```

Commit this folder directly into your project's `main` branch:
```bash
cd /path/to/my-project
git add .agents/
git commit -m "chore(agents): bootstrap universal AI agent skills and governance rules"
```

---

## 🗂️ Full OS Skills Archive (Organized by App & Project)

All AI skills collected from this machine are archived below in dedicated folders by app or project name (preserving `skills/` and `rules/` for `scripts/install-to-project.sh`).

| Source / Folder | Count | Included Skills |
| :--- | :---: | :--- |
| **Universal Core (`skills/`)** | 3 | `error-logger`, `pre-commit-security-audit`, `session-focus-router` |
| **Antigravity — Custom User Skills (`apps/antigravity/user-skills/`)** | 10 | `adversarial-design-review`, `architecture-deck`, `bounded-subprocess-execution`, `code-review`, `composable-agent-web`, `container-os-diagnostics`, `cpp-core-guidelines`, `nist-800-171-web-security`, `ts-file-headers`, `typescript-effectiveness` |
| **Antigravity — Built-in Skills (`apps/antigravity/builtin/`)** | 19 | `contrib-skills/document_deliverables`, `skills/agy-customizations`, `skills/antigravity_guide`, `skills/automation`, `skills/conversations`, `skills/generative_ui`, `skills/mcp-app-development`, `skills/migrate-agent-settings`, `skills/migrate-workflows`, `skills/native_swarm`, `skills/native_swarm_coordination`, `skills/native_swarm_sizing`, `skills/permissioned-github`, `skills/plugin`, `skills/run-workflow`, `skills/swarm_monitor`, `skills/swarm_narrator`, `skills/swarm_pane`, `skills/ui-plugin-navigation` |
| **Antigravity — Plugin: `chrome-devtools-plugin`** | 7 | `a11y-debugging`, `chrome-devtools`, `cookie-debugging`, `debug-optimize-lcp`, `inspect-in-devtools`, `memory-leak-debugging`, `troubleshooting` |
| **Antigravity — Plugin: `gdrive`** | 1 | `gdrive` |
| **Antigravity — Plugin: `google-antigravity-sdk`** | 1 | `google-antigravity-sdk` |
| **Antigravity — Plugin: `vercel-plugin`** | 50 | `access-protected-vercel-deployment`, `ai-gateway`, `ai-sdk`, `ai-sdk/upstream`, `auth`, `bootstrap`, `botid`, `build-agents`, `cdn-caching`, `chat-sdk`, `chat-sdk/upstream`, `client-side-security`, `create-a-backend`, `custom-metrics`, `daemons`, `deployments-cicd`, `domains`, `env-vars`, `eve`, `eve/upstream`, `flags-sdk`, `flags-sdk/upstream`, `is-agentic`, `is-agentic/upstream`, `knowledge-update`, `marketplace`, `microfrontends`, `offload-to-sandbox`, `queues`, `react-best-practices`, `react-best-practices/upstream`, `routing-middleware`, `runtime-cache`, `vercel-agent`, `vercel-cli`, `vercel-cli/upstream`, `vercel-connect`, `vercel-firewall`, `vercel-flags`, `vercel-flags/upstream`, `vercel-functions`, `vercel-sandbox`, `vercel-sandbox/upstream`, `vercel-schedules`, `vercel-services`, `vercel-storage`, `vercel-tracing`, `verification`, `workflow`, `workflow/upstream` |
| **Antigravity — Plugin: `zapier`** | 4 | `zapier-connect`, `zapier-detect-workflows`, `zapier-quickstart`, `zapier-status` |
| **Codex (`apps/codex/`)** | 6 | `imagegen`, `openai-docs`, `plugin-creator`, `review-agent`, `skill-creator`, `skill-installer` |
| **GitHub App (`apps/github-app/`)** | 14 | `af`, `agent-merge`, `agentfinder`, `automation-creator`, `automation-group-creator`, `codespace-browser-preview`, `connector-finder`, `create-canvas`, `github-agent-onboarding`, `impeccable`, `latex`, `orchestrate`, `pr-stack`, `regular-project-onboarding` |
| **Omarchy OS (`apps/omarchy/`)** | 7 | `omarchy`, `omarchy-contribute`, `omarchy-diagnose-crash`, `omarchy-make-app`, `omarchy-make-game`, `omarchy-make-plugin`, `omarchy-make-theme` |
| **Project: `ajaia-project` (`projects/ajaia-project/`)** | 5 | `ajaia-infra-invariants`, `error-logger`, `first-principles-auth-mentor`, `pre-commit-security-audit`, `session-focus-router` |
| **Project: `dosbox-staging` (`projects/dosbox-staging/`)** | 5 | `build-project`, `dosbox-expert`, `git-workflow`, `session-handoff`, `setup-dev-env` |
| **Project: `glass-tank` (`projects/glass-tank/`)** | 1 | `personal-site-architecture` |
| **Project: `glass-website` (`projects/glass-website/`)** | 2 | `marble-quality-check`, `personal-site-architecture` |
| **Project: `industrial-lab` (`projects/industrial-lab/`)** | 1 | `personal-site-architecture` |
| **Project: `ochre-bloom` (`projects/ochre-bloom/`)** | 1 | `personal-site-architecture` |
| **Project: `snhu-cs-465` (`projects/snhu-cs-465/`)** | 1 | `run` |
| **Project: `wireflow-systems` (`projects/wireflow-systems/`)** | 3 | `error-logger`, `wireflow-systems-architecture`, `wireflow-tile-sync` |

**Total archived `SKILL.md` entries:** 141

> **Notes on deduplication:**
> - `apps/antigravity/builtin/` includes one copy of the identical skills from `~/.gemini/antigravity/builtin/` and `~/.gemini/antigravity-cli/builtin/`.
> - `apps/omarchy/` dereferences the symlinks shared across `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.hermes/skills`, `~/.pi/agent/skills`, and `~/.gemini/config/skills`.
> - `apps/codex/` combines `~/.codex/skills/.system/` with `plugin-creator` recovered from `~/WindowsBackup/AI_brains/codex/skills/.system/`.
> - `apps/antigravity/user-skills/code-review` is identical to `~/research/agent-skill-verification/skill-v2/code-review`.
> - `projects/ajaia-project/` and `projects/wireflow-systems/` include their `.agents/rules/` folders alongside their skills.
