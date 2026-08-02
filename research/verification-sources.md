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

Research pending.

## Chapter 15: Rules That Cross the Codebase

Research pending.

## Chapter 16: Contracts, Models, and Proof

Research pending.
