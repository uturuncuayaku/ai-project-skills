# Site Structural & Token Audit Report

> **Status:** Read-Only Audit (No files modified)
> **Target:** `<project-root>`

## 1. Asset Inventory

| File Path | Type | Loaded By / Depends On | Notes |
| :--- | :--- | :--- | :--- |
| `index.html` | HTML Page | `styles.css`, `app.js` | Monolithic; contains inline sections |
| `styles.css` | Stylesheet | — | Mixes tokens, layout, and page overrides |

## 2. CSS Anti-Patterns

### 2.1 Magic Numbers Found
- **Colors:** `<count>` hardcoded values (e.g., `#1a1a1a` in `styles.css:42`, `rgba(...)` in `styles.css:88`)
- **Spacing & Sizing:** `<count>` hardcoded values (e.g., `padding: 24px` in `styles.css:105`)
- **Typography:** `<count>` hardcoded font sizes / families
- **Radii / Shadows / Z-Index / Motion:** `<count>` hardcoded values

### 2.2 Tightly Coupled Selectors & Page Overrides
- `file:line` — `<selector>` (Reason: deep descendant chain / page-specific override / ID selector / `!important`)

### 2.3 Duplicated CSS Declarations
- `<pattern>` duplicated across `<file1:line>` and `<file2:line>`

## 3. HTML & Agent-Readability Gaps

- **Heading Hierarchy:** `<pass/fail — e.g., multiple <h1> tags or skipped h2 -> h4>`
- **Semantic Elements:** `<list of <div> soup areas that should be <article>, <nav>, <dl>, <ul>, <time>>`
- **Structured `data-*` Hooks:** `<missing on project cards / timeline items>`
- **Schema.org JSON-LD:** `<present / missing / invalid>`
- **Static Content & A11y:** `<JS-only content, missing alt/aria-label, duplicate IDs, broken paths>`

## 4. Marble Decomposition Plan

| Proposed Marble (`data-component`) | Semantic Wrapper | `data-entity` | Source Location(s) |
| :--- | :--- | :--- | :--- |
| `site-nav` | `<nav>` | `navigation` | `index.html:12-35` |
| `project-card` | `<article>` | `project` | `index.html:80-140` |
| `timeline-item` | `<article>` | `experience` | `index.html:150-210` |
