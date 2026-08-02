# Verification research map

Sources and claims for Part IV. This file records the evidence behind the
chapter notes; it is not intended to be a finished bibliography.

## Chapter 13: Static Checking

- Stephen C. Johnson, *Lint, a C Program Checker* (Bell Laboratories, 1978):
  the original tool checked types more strictly than contemporary C compilers,
  checked consistency across files, and optionally reported portable, wasteful,
  or error-prone but legal constructions. Johnson explicitly distinguishes
  facts a checker cannot discover from facts it can conservatively approximate.
  <https://www.silicon-russia.com/wp-content/uploads/2019/02/lint_1978_stephen_johnson.pdf>
- Edward Aftandilian, Raluca Sauciuc, Siddharth Priya, and Sundaresan
  Krishnan, “Building Useful Program Analysis Tools Using an Extensible Java
  Compiler” (SCAM 2012): Google built project-specific analyses on javac's
  parser, AST, symbol table, type attribution, and flow phases. Error Prone
  chose low-false-positive findings, presented them as compiler errors, attached
  suggested fixes, repaired the existing codebase, and then enabled the rule to
  prevent recurrence. The paper also describes ratcheting dependency checks on
  compliant targets before the whole repository was clean.
  <https://research.google/pubs/building-useful-program-analysis-tools-using-an-extensible-java-compiler/>
- Clang project, *Clang-Tidy documentation*: current example of a pluggable
  checker that consumes the compiler's compilation database and exposes named,
  configurable checks and fixes. It also illustrates that the analyzer depends
  on code being valid enough for the compiler front end to understand.
  <https://clang.llvm.org/extra/clang-tidy/index.html>
- ESLint, *Custom Rules*: a JavaScript rule is an AST visitor; rules can also
  receive code-path events, report a precise node, and supply suggestions or
  fixes. Useful as the accessible implementation example for students.
  <https://eslint.org/docs/latest/extend/custom-rules>

## Chapter 14: Types, Effects, and Ownership

- Robin Milner, “A Theory of Type Polymorphism in Programming” (JCSS, 1978):
  formal type discipline, compile-time Algorithm W, and the soundness claim
  that accepted well-typed programs do not “go wrong” in the formal semantics.
  This is a foundation for explaining both the leverage and the deliberately
  limited meaning of type soundness.
  <https://doi.org/10.1016/0022-0000(78)90014-4>
- Daan Leijen, “Koka: Programming with Row Polymorphic Effect Types” (MSR,
  2013/2014): makes potential side effects apparent in a function's type and
  infers polymorphic effect rows; gives semantic guarantees such as absence of
  unhandled exceptions when the exception effect is absent.
  <https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/koka-effects-2013.pdf>
- Steve Klabnik, Carol Nichols, Chris Krycho, and the Rust community, *The Rust
  Programming Language*, chapter 4: ownership, moves, borrowing, and compile-time
  prevention of dangling references; official practical account of the Rust
  ownership discipline.
  <https://doc.rust-lang.org/stable/book/ch04-01-what-is-ownership.html>
- Rust Project, `Drop` documentation: destructors connect lexical/value
  lifetime to cleanup of memory, file descriptors, sockets, and other resources.
  <https://doc.rust-lang.org/stable/core/ops/trait.Drop.html>
- typescript-eslint, `no-floating-promises`: type-aware rule requiring a
  promise-like statement to be awaited, returned, rejection-handled, aggregated,
  or explicitly voided. The documentation correctly warns that `void` records
  intent but does not change runtime behavior or handle rejection.
  <https://typescript-eslint.io/rules/no-floating-promises/>
- Jukka Lehtosalo, “Our journey to type checking 4 million lines of Python”
  (Dropbox, 2019): gradual adoption of mypy through incremental checking,
  strictness ratchets, coverage reports, code-owner work, stubs and plugins;
  importantly documents `Any` and unchecked modules as precision holes.
  <https://dropbox.tech/application/our-journey-to-type-checking-4-million-lines-of-python>
- Google Security Blog, “Eliminating Memory Safety Vulnerabilities at the
  Source” (2024): Android's reported share of memory-safety vulnerabilities
  fell from 76% to 24% over six years as new development shifted toward
  memory-safe languages. Use as an industrial result with the explicit caveat
  that the language shift is not the only changing variable.
  <https://security.googleblog.com/2024/09/eliminating-memory-safety-vulnerabilities-Android.html>

## Chapter 15: Rules That Cross the Codebase

Research pending.

## Chapter 16: Contracts, Models, and Proof

Research pending.
