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

Run the installer script pointing to your target project:

```bash
./scripts/install-to-project.sh /path/to/my-project
```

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
