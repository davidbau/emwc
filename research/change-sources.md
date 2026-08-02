# Change research map

## Chapter 26: Small Steps and Hard Gates

- Martin Fowler, “Continuous Integration” and the original 2000 version:
  frequent integration into a shared mainline, with every integration verified
  by an automated build, makes integration errors visible quickly.
  <https://martinfowler.com/articles/continuousIntegration.html>
- Git documentation, `git bisect`: binary search between revisions that do and
  do not exhibit a reproducible property. Its usefulness depends on testable
  intermediate revisions.
  <https://git-scm.com/docs/git-bisect>
- Danilo Sato, “Parallel Change” (2014): expand, migrate, and contract breaks a
  backward-incompatible interface change into compatible phases.
  <https://martinfowler.com/bliki/ParallelChange.html>
- Alec Warner et al., “Canarying Releases,” *The Site Reliability Workbook*:
  define canarying as partial, time-limited deployment and evaluation; staged
  exposure buys production evidence at bounded cost and requires explicit
  evaluation, integration, population, duration, and rollback.
  <https://sre.google/workbook/canarying-releases/>
- U.S. SEC, *In the Matter of Knight Capital Americas LLC*, Release No. 70694
  (2013): deployment missed one of eight servers, leaving dormant Power Peg
  code under a repurposed flag; no second review, inadequate deployment and
  pre-trade controls, ignored error messages, more than four million orders and
  a loss over $460 million in 45 minutes.
  <https://www.sec.gov/litigation/admin/2013/34-70694.pdf>

## Chapter 27: Structure for Checkability

- D. L. Parnas, “On the Criteria To Be Used in Decomposing Systems into
  Modules” (CACM, 1972): compare decomposition by processing steps with
  decomposition around hidden design decisions; modules should conceal likely
  changes and permit comprehension one module at a time.
  <https://doi.org/10.1145/361598.361623>
- Alistair Cockburn, “Hexagonal Architecture” (2005): ports describe purposeful
  conversations and adapters bind them to technologies, allowing the same
  application to be driven by users, batch systems, or tests and isolated from
  databases and devices. The original article also warns that drawn layers do
  not enforce boundaries.
  <https://alistair.cockburn.us/hexagonal-architecture>
- SQLite, “The SQLite OS Interface or VFS”: the operating-system boundary
  covers files, locks, time, randomness, and sleep; production VFSes provide
  portability while test shims trace calls, verify journal-write ordering, and
  simulate disk faults and full files.
  <https://www.sqlite.org/vfs.html>
- Jingyu Zhou et al., “FoundationDB: A Distributed Unbundled Transactional Key
  Value Store” (SIGMOD 2021): FoundationDB was built around deterministic
  boundaries for network, disk, time, and randomness so real database code can
  run with workloads and fault injection in one process. Documents both the
  power and limits of the simulation boundary.
  <https://doi.org/10.1145/3448016.3457559>

## Chapter 28: Changing the Theory

- Meir M. Lehman, “Programs, Life Cycles, and Laws of Software Evolution”
  (Proceedings of the IEEE, 1980): distinguishes programs embedded in and
  judged by a real-world activity from closed formal programs; describes
  continuing change, complexity growth unless actively reduced, and feedback
  in long-lived software evolution. Claims are empirical and scoped rather
  than universal laws of source code.
  <https://gwern.net/doc/cs/1980-lehman.pdf>
- Peter Naur, “Programming as Theory Building” (1985): the primary product of
  programming is a theory held by programmers that explains how the problem
  maps to execution and supports intelligent modification; text and
  documentation alone do not transfer it.
  <https://gwern.net/doc/cs/algorithm/1985-naur.pdf>
- Martin Fowler, “Original Strangler Fig Application” (2004): gradual legacy
  displacement can deliver value and gather evidence before final removal,
  reducing the cutover risk of a wholesale rewrite.
  <https://martinfowler.com/bliki/OriginalStranglerFigApplication.html>
- Celal Ziftci et al., “Migrating Code At Scale With LLMs At Google” (FSE
  2025): location discovery, categorized references, cheap-to-expensive
  validation, human investigation, code-owner acceptance, and slow rollout for
  large migrations. Reports 39 identifier migrations, 595 changes, 306
  reviewers, and explicit limitations of the case study.
  <https://arxiv.org/abs/2504.09691>
- Jingyu Zhou et al., “FoundationDB” (SIGMOD 2021): deterministic simulation
  enabled ambitious ground-up rewrites of major subsystems while retaining an
  executable contract and failure environment.
  <https://doi.org/10.1145/3448016.3457559>
- David Bau, “The Teleport Contest,” especially “Why I Restarted the Project”:
  after workaround concepts contaminated over 200,000 lines, the restart
  discarded implementation only after distilling debugging discoveries,
  architectural decisions, conventions, tests, and the central game-loop
  ordering lesson.
  <https://mazesofmenace.ai/announcement/>
