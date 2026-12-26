---
name: composable-agent-web
description: >-
  Audit, refactor, and architect static and component-driven websites so they
  are maximally composable, decoupled ("marble" architecture), and machine-readable
  for AI agents and LLMs. Use when asked to audit a website's CSS/HTML
  architecture, tokenize styles, eliminate cascade coupling, modularize pages
  into reusable components, or optimize a site's semantic HTML, data attributes,
  and Schema.org JSON-LD for AI-agent readability.
---

# Composable Agent-Readable Web Architecture

Follow these four phases **in strict order** when auditing, refactoring, or architecting a website. Do not skip phases or begin editing source files before completing Phase 1.

---

## Phase 1: Full-Site Structural & Token Audit (Read-Only First)

**HARD RULE:** Do **not** create, edit, or delete any website files during Phase 1. Perform a read-only inspection first and output the audit report.

1. **Inventory All Assets**
   - List every HTML page, HTML partial/template, CSS stylesheet, and JS module in the project.
   - Map which CSS and JS files are loaded by each page.

2. **Detect CSS Anti-Patterns**
   - **Duplicated Declarations:** Identify repeated property/value blocks across files or rulesets (e.g., identical card shadows, button resets, flex layouts).
   - **Magic Numbers:** Flag all hardcoded literal values outside `:root` tokens:
     - Colors (`#hex`, `rgb()`, `rgba()`, `hsl()`, named colors)
     - Spacing & sizing (`px`, `rem`, `em` margins, paddings, gaps)
     - `z-index` integers
     - Font sizes, line heights, and font families
     - `border-radius` values and `box-shadow` definitions
     - Transition/animation durations and easings
   - **Tightly Coupled Selector Chains:** Flag deep descendant selectors (e.g., `.page-a .card div > p`), page-prefixed overrides (e.g., `.about-page .badge`), ID selectors in CSS (`#hero`), and `!important` usage.

3. **Audit Semantic & Agent Readability Gaps**
   - Flag `<div>` / `<span>` soup where semantic HTML5 elements belong.
   - Flag missing or multiple `<h1>` tags, skipped heading levels, JS-only rendered critical content, missing `alt`/`aria-label`, and missing JSON-LD metadata.

4. **Output the Audit Report**
   - Present the findings using [audit-report-template.md](./references/audit-report-template.md) before modifying any file. Wait for user confirmation if refactoring an existing production site, or proceed to Phase 2 if the user already authorized the full refactor.

---

## Phase 2: CSS Tokenization & Decoupled Architecture

1. **Single Source-of-Truth Token Layer**
   - Extract all visual primitives into a single `:root` stylesheet (`tokens.css` or `variables.css`), loaded **first** on every page.
   - Cover all six primitive categories: **color**, **typography**, **spacing scale**, **borders & radii**, **shadows & elevation (`z-index`)**, and **motion**.
   - Use [tokens-template.css](./references/tokens-template.css) as the baseline structure.
   - **Rule:** Zero hardcoded visual primitives in component or layout stylesheets—every value must reference a `var(--...)` token.

2. **Flat, Low-Specificity Component Styles ("Marbles")**
   - Style each component as an isolated unit using either **BEM** (`.card__title`) or **`[data-component="..."]` blocks** (`[data-component="card"] [data-part="title"]`).
   - Keep selector specificity flat (single class or attribute selector; max depth 2).
   - Every component must be drop-in portable: moving a card, badge, nav, or section ("marble") to any page must produce identical rendering without cascade collisions.

3. **Ban Page-Specific Overrides**
   - **FORBIDDEN:** `.home-page .project-card { ... }` or `#about .btn { ... }`.
   - **REQUIRED:** Use explicit modifier attributes (`[data-component="project-card"][data-variant="compact"]`) or component-scoped CSS custom property overrides (`style="--card-bg: var(--color-surface-alt)"` or a modifier class setting `--card-bg`).

---

## Phase 3: Composable HTML & "Marble" Isolation

1. **Decompose Monolithic Pages**
   - Break large pages into self-contained, single-responsibility HTML modules/partials (e.g., site header/nav, hero, project card, timeline item, skill matrix, interactive demo, footer).
   - Each module must own its markup, its semantic boundary, and its `data-component` / `data-entity` identity.

2. **Semantic Boundaries & Explicit Hooks**
   - Wrap every module in the appropriate semantic landmark or sectioning element (`<article>`, `<section>`, `<nav>`, `<aside>`, `<header>`, `<footer>`)—never a bare `<div>`.
   - Attach explicit hooks on the root element of every module:
     - `data-component="<component-name>"` (styling & JS behavior boundary)
     - `data-entity="<domain-entity>"` (machine-readable data boundary, e.g., `project`, `experience`, `skill-group`, `navigation`)
   - Reference [marble-component-template.html](./references/marble-component-template.html) for a complete, annotated example.

---

## Phase 4: AI-Agent & LLM Readability Optimization

1. **Strict Semantic HTML5 Hierarchy**
   - Exactly **one `<h1>`** per page.
   - Logical heading progression (`<h2>` → `<h3>` → `<h4>`) with no skipped levels.
   - Use `<time datetime="YYYY-MM-DD">` (or `YYYY-MM`) for all dates and durations.
   - Use `<dl>` / `<dt>` / `<dd>` for key-value specifications (e.g., Role, Stack, Status, Year).
   - Use `<ul>` / `<ol>` for all collections and lists—never stacked `<div>`s.

2. **Structured `data-*` Extraction Hooks**
   - Annotate interactive and domain units (projects, jobs, demos, links) with structured `data-*` attributes so an LLM or DOM parser can extract facts directly without fragile regex:
     - Projects/Software: `data-entity="project"`, `data-role="..."`, `data-stack="ts,react,node"`, `data-status="production|archived|wip"`, `data-repo="https://..."`
     - Timeline/Experience: `data-entity="experience"`, `data-org="..."`, `data-role="..."`, `data-start="YYYY-MM"`, `data-end="YYYY-MM|present"`

3. **Schema.org JSON-LD Metadata**
   - Embed valid `<script type="application/ld+json">` metadata on **every page** using Schema.org types (`WebSite`, `Person`, `SoftwareSourceCode`, `CreativeWork`).
   - Use the templates in [json-ld-templates.md](./references/json-ld-templates.md).

4. **Static Content & Accessibility Parity**
   - **No JS-Only Critical Content:** All primary text, headings, links, and metadata must exist in the static HTML document (progressive enhancement only; never hide core content behind client-side JS hydration).
   - Pair every `<img>` with concise, descriptive `alt` text (or `alt=""` for purely decorative images) and every icon-only `<button>`, `<a>`, or `<svg>` control with an explicit `aria-label`.

---

## Mandatory Verification Checklist

Run these checks after completing Phases 2–4 and report the exact results:

- [ ] **Zero Broken Asset Paths:** Every `href`, `src`, and `poster` resolves to an existing file or valid URL.
- [ ] **Zero Duplicate IDs:** No `id="..."` value appears more than once on any single HTML page.
- [ ] **Valid JSON-LD:** Every `<script type="application/ld+json">` block parses cleanly as valid JSON and includes `@context` and `@type`.
- [ ] **Full CSS Token Coverage:** Grep component/layout CSS for raw `#hex`, `rgb(`, `hsl(`, or hardcoded `z-index` / `px` spacing outside `tokens.css`—confirm zero un-tokenized magic numbers remain.
- [ ] **No Page-Specific Component Overrides:** Confirm zero selectors chain a page class/ID onto a shared `[data-component]` or BEM block.
- [ ] **Semantic & Heading Integrity:** Confirm single `<h1>` per page, no skipped heading levels, `<time datetime>` on dates, and `alt` / `aria-label` on visual controls.
