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

- Patrick Cousot and Radhia Cousot, “Abstract Interpretation: A Unified Lattice
  Model for Static Analysis of Programs by Construction or Approximation of
  Fixpoints” (POPL 1977): the foundational account of abstract execution over
  an approximate domain and computation of fixed points.
  <https://www.di.ens.fr/~cousot/COUSOTpapers/POPL77.shtml>
- GitHub, *CodeQL data flow documentation*: distinguishes AST, control flow,
  value-preserving data flow, and taint propagation; global analysis models
  calls and fields with explicit sources, sinks, barriers, and library summaries.
  The docs also state the practical problems: unavailable library code, runtime
  dispatch, aliasing, graph size, and cost.
  <https://codeql.github.com/docs/writing-codeql-queries/about-data-flow-analysis/>
- Peter O'Hearn et al., “Finding inter-procedural bugs at scale with Infer
  static analyzer” (Meta, 2017): examples from DuckDuckGo and OpenSSL and
  deployment claims from millions of lines with thousands of changes daily;
  emphasizes function summaries and incremental interprocedural analysis.
  <https://engineering.fb.com/2017/09/06/android/finding-inter-procedural-bugs-at-scale-with-infer-static-analyzer/>
- Cristiano Calcagno et al., “Moving Fast with Software Verification” (NASA
  Formal Methods, 2015): primary paper on integrating Infer's compositional
  analysis into Facebook's fast code-review workflow.
  <https://doi.org/10.1007/978-3-319-17524-9_1>
- Caitlin Sadowski et al., “Tricorder: Building a Program Analysis Ecosystem”
  (ICSE 2015): analysis at Google as a product and ecosystem; reported roughly
  93,000 results per day, maintained by a small platform team with analyzers
  contributed across the company, feedback and automatic fixes in workflow.
  <https://research.google/pubs/tricorder-building-a-program-analysis-ecosystem/>
- Leo Pruijt et al., “The Accuracy of Dependency Analysis in Static
  Architecture Compliance Checking” (SPE 2017): architectural conformance
  checks depend on the accuracy of the extracted dependency model; evaluation
  of ten tools is useful evidence against treating import rules as trivial.
  <https://doi.org/10.1002/spe.2421>

## Chapter 16: Contracts, Models, and Proof

- C. A. R. Hoare, “An Axiomatic Basis for Computer Programming” (CACM,
  1969): axioms and inference rules for proving program properties; origin of
  the precondition-command-postcondition presentation used in the chapter.
  <https://doi.org/10.1145/363235.363259>
- Niki Vazou, Eric Seidel, and Ranjit Jhala, “LiquidHaskell: Experience with
  Refinement Types in the Real World” (Haskell Symposium, 2014): combines
  refinement types and SMT solving; evaluated properties over more than 10,000
  lines from existing Haskell libraries.
  <https://doi.org/10.1145/2633357.2633366>
- Chris Newcombe et al., “Use of Formal Methods at Amazon Web Services”
  (2014; CACM version 2015): AWS engineers used TLA+ specifications and model
  checking for difficult distributed-system designs; reports both subtle bugs
  found and the limits of trying to verify implementation code directly.
  <https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf>
- Gerwin Klein et al., “Comprehensive Formal Verification of an OS
  Microkernel” (TOCS, 2014): an evolving machine-checked chain for seL4 from
  high-level safety/security claims through functional correctness and, for
  supported configurations, C-to-binary correspondence. Explicitly discusses
  assumptions and maintenance.
  <https://trustworthy.systems/publications/nicta_full_text/7371.pdf>
- seL4 Foundation, “What the Proofs Assume”: official explanation of the
  theorem boundary, including hardware, boot code, DMA, and physical-fault
  assumptions; useful corrective to the phrase “proved correct.”
  <https://sel4.systems/Verification/assumptions.html>
- CompCert manual, “A formally verified compiler”: states the actual semantic
  preservation theorem and enumerates unverified stages such as preprocessing,
  assembling, and linking. A model example of publishing a trusted boundary.
  <https://compcert.org/man/manual001.html>
