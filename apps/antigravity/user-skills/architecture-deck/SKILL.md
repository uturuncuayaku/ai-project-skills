---
name: architecture-deck
description: Inspects a codebase and generates an interactive, single-file HTML technical architecture slide deck plus a GitHub-native Mermaid companion doc.
---

# Architecture Deck Generator

When asked to generate an architecture presentation or technical deep-dive deck for the current repository:

## 1. Repository Audit (Do Not Skip)
Before writing any HTML or Markdown, inspect the actual codebase to extract factual data (no placeholders or generic guesses):
- **Scale & Stack:** Count files/lines of code by module/language, list core dependencies, build tools, and runtime targets.
- **Module Boundaries & Dependency Direction:** Map folders/packages and verify which layers depend on which.
- **Execution & Data Flow:** Trace the primary request lifecycle, frame loop, or state mutation pipeline step-by-step.
- **Contracts & Guardrails:** Extract linting rules, type safety constraints, auth/security boundaries (e.g., RBAC, OIDC, memory ownership), and test coverage/CI gates.
- **Real Engineering Tradeoffs:** Identify concrete bottlenecks, edge cases, or bug fixes documented in git history, tests, or comments (`Symptom -> Root Cause -> Fix`).

## 2. Output 1: Self-Contained HTML Slide Deck (`docs/architecture-deck.html`)
Generate a single, standalone `.html` file with embedded CSS and vanilla JS (zero external CDN dependencies so it works offline and on GitHub Pages):
- **Visual Aesthetic:** Deep dark background (`#0b0d10` or `#000000`), subtle bordered cards (`#14171d` with `1px solid #262b36`), crisp sans-serif UI text, and high-contrast monospace blocks for file paths, structs/schemas, and commands.
- **Navigation:** Left/Right arrow keys, Spacebar, on-screen Prev/Next controls, progress bar, and `Slide X / N` counter.
- **Slide Structure (12–18 high-density slides):**
  1. **Title & Executive Summary:** Project name, one-line mission, tech stack badges.
  2. **By The Numbers:** Lines of code breakdown, test count, endpoints/commands, key performance or bundle metrics.
  3. **System Architecture Map:** Inline SVG layered box diagram showing module sizes and strict dependency arrows.
  4. **Core Lifecycle / Request Pipeline:** Step-by-step horizontal or vertical flow (e.g., Auth -> Validation -> State Update -> Persistence -> Response).
  5. **Data Model & Serialization:** Key schemas, memory layouts, or state contracts with real code snippets from the repo.
  6. **Security, Ownership & Invariants:** Rules enforced across module boundaries.
  7. **Testing & Verification Pyramid:** Unit, integration, fuzz/E2E tests, and automated CI checks.
  8. **Engineering Postmortems:** 2–3 real bugs or performance optimizations solved in the codebase (`Symptom` / `Root Cause` / `Fix`).
  9. **Lessons & Next Architectural Steps:** Honest assessment of current bottlenecks and planned improvements.

## 3. Output 2: GitHub Companion (`docs/ARCHITECTURE.md`)
Generate a concise Markdown summary in `docs/ARCHITECTURE.md` containing:
- A link to the live GitHub Pages slide deck (`https://<user>.github.io/<repo>/architecture-deck.html`).
- Native `mermaid` diagrams (`graph TD` / `sequenceDiagram`) mirroring the module dependency map and main execution loop so it renders natively inside GitHub's UI.
