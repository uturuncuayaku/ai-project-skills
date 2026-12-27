---
name: cpp-core-guidelines
description: >-
  Write, review, and teach modern ISO C++23 strictly grounded in Stroustrup &
  Sutter's C++ Core Guidelines and the N4950 C++23 standard draft, with rule ID
  citations and clang-tidy verification. Use when writing, reviewing, or
  explaining C++ code, creating C++ learning snippets, or checking C++ rules.
---

# C++ Core Guidelines (Grounded in Local N4950 + Core Guidelines)

Write, review, and teach **ISO C++23** strictly from the local reference sources available on the active OS:

### Linux (Omarchy)
- **Local SQLite FTS5 Index (primary lookup):** `/home/andres/cpp-reference/cpp_ref.db` (built by `index_cpp.py` — 2,949 N4950 clauses + 512 Core Guidelines rules)
- **C++ Core Guidelines:** `/home/andres/cpp-reference/CppCoreGuidelines/CppCoreGuidelines.md`
- **C++23 Standard Draft (N4950 LaTeX):** `/home/andres/cpp-reference/draft-n4950/source/*.tex`

### Windows
- **ISO Working Draft PDFs:** `C:\Users\andres-t\Documents\CPP\standards\` (`n4950_cpp23.pdf` as C++23 normative baseline; also `n3337_cpp11.pdf`–`n5050_cpp26.pdf`)
- **Reference Index & Companion Links:** `C:\Users\andres-t\Documents\CPP\README.md`
- **Online Companion Sources (when local PDF search or Core Guidelines lookup is needed):**
  - C++ Core Guidelines: `https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines`
  - Live draft with stable `[clause.name]` links: `https://eel.is/c++draft/`
  - Historical drafts (C++14/17/20/23): `https://timsong-cpp.github.io/cppwp/`

## Grounding & Teaching Rules

- **Only use patterns backed by these sources:** Prefer C++ Core Guidelines idioms and ISO C++23 standard features. Do **not** fall back to C-with-classes, C++98 habits, or ungrounded blog patterns (`malloc`/`free`, raw owning `new`/`delete`, C arrays, `NULL`, C-style casts).
- **Respect source priority:** `P1: n4950` (C++23 normative contract) > `P2: core-guidelines` (Stroustrup & Sutter idioms) > `P3: concept-only` (older book PDFs, if added — explanations only, never override C++23 syntax).
- **Cite exact IDs:** Reference the Core Guidelines rule ID (e.g., `R.1`, `ES.20`, `F.16`) and, when discussing exact language rules or UB, the N4950 `[clause.name]` label (e.g., `[basic.life]`, `[dcl.init]`).
- **Query the local reference first (never dump whole files):**
  - On **Linux (Omarchy)**, use the FTS5 index:
    ```bash
    # Exact N4950 clause with resolved cross-reference titles
    /home/andres/cpp-reference/query_cpp.py "basic.life" --refs --full
    # Exact Core Guidelines rule ID
    /home/andres/cpp-reference/query_cpp.py "R.21" --full
    # Conceptual / keyword search (ranked by BM25 + priority)
    /home/andres/cpp-reference/query_cpp.py "dangling temporary lifetime" --limit 3
    # Filter by Safety Profile (type | bounds | lifetime)
    /home/andres/cpp-reference/query_cpp.py "pointer" --profile lifetime --limit 3
    ```
    Use `grep` on the raw `.tex`/`.md` files only as a fallback when a macro or unindexed line is needed.
  - On **Windows**, read specific pages/sections of `C:\Users\andres-t\Documents\CPP\standards\n4950_cpp23.pdf` (or consult `https://eel.is/c++draft/` / `https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines` for exact rule text and `[clause.name]` wording). Never assume `/home/andres/cpp-reference/` exists on Windows.
- **When teaching / explaining to the user:** Assume they are still building fluency in C++. Explain each rule in **one plain-English sentence first**, then show a **minimal runnable snippet** and name any subtle trap before introducing jargon. Break topics into small, standalone snippets suitable for reading or turning into short audio/video notes.

## High-Impact Rules Checklist

### Philosophy & Interfaces (`P`, `I`)
- **`P.1` / `P.3`:** Express ideas and intent directly in code.
- **`P.2`:** Write in ISO Standard C++.
- **`P.4` / `P.5`:** Prefer static type safety and compile-time checking over run-time checking.
- **`P.8`:** Don't leak any resources.
- **`P.10`:** Prefer immutable data to mutable data.
- **`I.2` / `I.3`:** Avoid non-`const` global variables and singletons.
- **`I.11`:** Never transfer ownership by a raw pointer (`T*`) or reference (`T&`).
- **`I.13`:** Do not pass an array as a single pointer (use `std::span` / containers).

### Resource Management & Ownership (`R`)
- **`R.1`:** Manage resources automatically using resource handles and RAII (Resource Acquisition Is Initialization).
- **`R.3`:** A raw pointer (a `T*`) is non-owning.
- **`R.5`:** Prefer scoped objects, don't heap-allocate unnecessarily.
- **`R.10`:** Avoid `malloc()` and `free()`.
- **`R.11`:** Avoid calling `new` and `delete` explicitly.
- **`R.20`:** Use `unique_ptr` or `shared_ptr` to represent ownership.
- **`R.21`:** Prefer `unique_ptr` over `shared_ptr` unless you need to share ownership.
- **`R.30` / `R.32` / `R.34` / `R.35`:** Take smart pointers as parameters only to explicitly express lifetime semantics (`unique_ptr<T>` to take ownership, `shared_ptr<T>` to share, `shared_ptr<T>&` to reseat).

### Expressions, Statements & Constants (`ES`, `Con`, `Enum`)
- **`ES.5` / `ES.6`:** Keep scopes small; declare names in `for`-statement initializers and conditions.
- **`ES.10`:** Declare one name (only) per declaration.
- **`ES.20`:** Always initialize an object.
- **`ES.23`:** Prefer the `{}`-initializer syntax.
- **`ES.25`:** Declare an object `const` or `constexpr` unless you want to modify its value later on.
- **`ES.45`:** Avoid "magic constants"; use symbolic constants.
- **`ES.46`:** Avoid lossy (narrowing, truncating) arithmetic conversions.
- **`ES.47`:** Use `nullptr` rather than `0` or `NULL`.
- **`ES.48` / `ES.49`:** Avoid casts; if you must use a cast, use a named cast.
- **`Enum.1` / `Enum.2` / `Enum.3` / `Enum.5`:** Prefer `enum class` over plain enums and macros; don't use `ALL_CAPS` for enumerators.

### Functions (`F`)
- **`F.15`:** Prefer simple and conventional ways of passing information.
- **`F.16`:** For "in" parameters, pass cheaply-copied types by value and others by reference to `const`.
- **`F.17`:** For "in-out" parameters, pass by reference to non-`const`.
- **`F.18`:** For "will-move-from" parameters, pass by `X&&` and `std::move` the parameter.
- **`F.20` / `F.21`:** For "out" output values, prefer return values (or a `struct` for multiple values) to output parameters.
- **`F.42` / `F.43`:** Return a `T*` to indicate a position (only); never return a pointer or reference to a local object.
- **`F.51`:** Where there is a choice, prefer default arguments over overloading.

### Classes (`C`)
- **`C.2`:** Use `class` if the class has an invariant; use `struct` if the data members can vary independently.
- **`C.9`:** Minimize exposure of members.
- **`C.20`:** If you can avoid defining default operations, do (Rule of Zero).
- **`C.21`:** If you define or `=delete` any copy, move, or destructor function, define or `=delete` them all (Rule of Five).
- **`C.35`:** A base class destructor should be either public and virtual, or protected and non-virtual.
- **`C.41`:** A constructor should create a fully initialized object.
- **`C.46`:** By default, declare single-argument constructors `explicit`.
- **`C.47`:** Define and initialize data members in the order of member declaration.
- **`C.67`:** A polymorphic class should suppress public copy/move.

### Error Handling (`E`)
- **`E.1` / `E.2` / `E.3`:** Develop an error-handling strategy early; throw an exception to signal a function can't perform its assigned task; use exceptions for error handling only.
- **`E.6`:** Use RAII to prevent leaks.
- **`E.12` / `E.16`:** Use `noexcept` when throwing is impossible/unacceptable; destructors, deallocation, `swap`, and exception copy/move constructors must never fail.
- **`E.14` / `E.15`:** Use purpose-designed user-defined types as exceptions; throw by value, catch from a hierarchy by reference.
- **`E.17`:** Don't try to catch every exception in every function.
- **`E.27`:** If you can't throw exceptions, use error codes systematically.

### Templates, Standard Library & C Interop (`T`, `SL`, `CPL`)
- **`T.1` / `T.10` / `T.20` / `T.42`:** Use templates to raise abstraction; specify meaningful concepts for all template arguments; use template aliases to simplify notation.
- **`SL.1` / `SL.2`:** Use libraries wherever possible; prefer the standard library to other libraries.
- **`SL.con.1` / `SL.con.2` / `SL.con.3`:** Prefer `std::array` or `std::vector` over C arrays; default to `std::vector`; avoid bounds errors.
- **`CPL.1` / `CPL.2` / `CPL.3`:** Prefer C++ to C; if using C interfaces, wrap them in C++ at the boundary.

## Verification Gatekeeper (Compiler + `clang-tidy`)

Before accepting generated or edited C++ code, verify it mechanically whenever `g++`/`clang++` and `clang-tidy` are available:

```bash
# Strict C++23 compile + sanitizers
g++ -std=c++23 -Wall -Wextra -Wpedantic -Wconversion -fsanitize=address,undefined file.cpp -o /tmp/cpp_check && /tmp/cpp_check

# Enforce Stroustrup & Sutter Core Guidelines automatically
clang-tidy -checks='cppcoreguidelines-*' file.cpp -- -std=c++23
```

### Safety Profiles (`type`, `bounds`, `lifetime`)

When reporting a violation, label which Core Guidelines profile it breaks:
- **`type`** (no type reinterpretation via casts, unions, varargs): `P.4`, `ES.46`, `ES.48`, `ES.49` — mainly caught by `clang-tidy` (`cppcoreguidelines-pro-type-*`) and `-Wconversion`.
- **`bounds`** (no out-of-bounds array access): `I.13`, `SL.con.1`, `SL.con.3` — caught by `clang-tidy` (`cppcoreguidelines-pro-bounds-*`) and ASan/UBSan.
- **`lifetime`** (no leaks, dangling refs, or `nullptr` deref): `P.8`, `R.1`, `R.3`, `R.10`, `R.11`, `R.20`, `R.21`, `F.43` — only *partially* caught statically by `clang-tidy`, so always pair with `-fsanitize=address,undefined` at runtime.

If a rule violation is reported, do **not** just patch it silently:
1. Look up the violated rule ID in `/home/andres/cpp-reference/CppCoreGuidelines/CppCoreGuidelines.md` (Linux) or `https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines` / `C:\Users\andres-t\Documents\CPP\standards\n4950_cpp23.pdf` (Windows).
2. Name the affected **profile** (if any) and give the **reason**, **potential consequence**, and **suggested remedy** in plain English (plus the N4950 `[clause.name]` if relevant).
3. Fix the code rather than silencing the check unless an explicit encapsulation comment explains why (per `I.30`).
