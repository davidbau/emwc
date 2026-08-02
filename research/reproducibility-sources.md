# Sources for the reproducibility part

Working source map for Chapters 2–4, beginning with
[`text/chapters/02-reproducibility.md`](../text/chapters/02-reproducibility.md).

The original combined draft was split so the foundational claim, control and
replay mechanisms, and artifact/build identity can each carry a coherent
narrative.

## Conceptual foundations

| Source | Contribution to the chapter |
|---|---|
| Leslie Lamport, [“A High-Level View of TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html) and [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html) | Programs and concurrent systems as state machines; behaviors as sequences of states; nondeterminism as multiple permitted next states; safety and invariance |
| C. A. R. Hoare, [“An Axiomatic Basis for Computer Programming”](https://doi.org/10.1145/363235.363259) | Program properties expressed using preconditions, postconditions, and invariants |
| Fred B. Schneider, [“Implementing Fault-Tolerant Services Using the State Machine Approach”](https://www.cs.cornell.edu/fbs/publications/SMSurvey.pdf) | Deterministic state machines as the basis of replicated fault-tolerant services |
| Leslie Lamport, [“Time, Clocks, and the Ordering of Events in a Distributed System”](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/) | Observable causal order rather than assumed global physical time |
| National Academies, [*Reproducibility and Replicability in Science*](https://doi.org/10.17226/25303) | Computational reproducibility terminology; artifacts, inputs, methods, and environments; reproducibility does not imply correctness |

## Foundational case study

| Source | Contribution to Chapter 2 |
|---|---|
| Nancy Leveson and Clark Turner, [“An Investigation of the Therac-25 Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf) | Inability to reproduce accident reports was mistaken for evidence of impossibility; a timing-sensitive input sequence eventually made one failure repeatable; also establishes the limits of reproducibility without observability, independent interlocks, incident communication, and system safety work |

## Debugging, replay, and exploration

| Source | Contribution to the chapter |
|---|---|
| Andreas Zeller, [*Why Programs Fail*](https://shop.elsevier.com/books/why-programs-fail/zeller/978-1-55860-866-5), Chapter 4 | Closest textbook precedent; reproducing data, interaction, communication, time, randomness, environments, schedules, physical influences, and observer effects |
| Musuvathi, Qadeer, and Ball, [CHESS](https://www.microsoft.com/en-us/research/publication/chess-a-systematic-testing-tool-for-concurrent-software/) | Controlled schedule exploration plus consistent replay of erroneous schedules |
| O'Callahan et al., [`rr`](https://arxiv.org/abs/1610.02144) | Practical recording of nondeterministic events and deterministic replay of a real user-space execution |
| Claessen and Hughes, [QuickCheck](https://www.cis.upenn.edu/~bcpierce/courses/552-2008/resources/icfp-quickcheck.pdf) | Random generation becomes durable, shrinkable counterexamples to stated properties |
| Luo et al., [“An Empirical Analysis of Flaky Tests”](https://mir.cs.uiuc.edu/~marinov/publications/LuoETAL14FlakyTestsAnalysis.pdf) | Empirical taxonomy including asynchronous waits, concurrency, test-order dependencies, resource leaks, networking, time, and randomness |

## Main case study

| Source | Contribution to the chapter |
|---|---|
| FoundationDB, [“Simulation and Testing”](https://apple.github.io/foundationdb/testing.html) | Deterministic single-threaded simulation of a cluster, controlled fault injection, invariant-based workloads, repeatability, scale of simulation testing |
| FoundationDB, [“Client Testing”](https://apple.github.io/foundationdb/client-testing.html) | Seeded simulation, Buggify, and the limitation that the single-threaded simulator does not test actual multithreaded behavior |
| Zhou et al., [FoundationDB SIGMOD paper](https://www.foundationdb.org/files/fdb-paper.pdf) | Architecture and limits of the simulation boundary, including third-party dependencies and performance behavior |

## Running LLM-era case

| Source | Contribution to Chapter 3 |
|---|---|
| David Bau, [“The Teleport Contest”](https://mazesofmenace.ai/announcement/) | Exact C-to-JavaScript replay by seed and keystroke; comparison of RNG consumption and terminal screens; the `async`/`await` failure and the agent-created “sparse boundary frame” explanation |
| [Teleport Coding Challenge](https://mazesofmenace.ai/) | Current contest definition, public and held-out session structure, per-step screen and PRNG parity, and the maintainability pressure introduced by a later target |

## Builds, numerical execution, and ML systems

| Source | Contribution to the chapter |
|---|---|
| Reproducible Builds, [definition](https://reproducible-builds.org/docs/definition/) | Same declared source, build instructions, and environment produce bit-identical artifacts |
| Lamb and Zacchiroli, [“Reproducible Builds”](https://arxiv.org/abs/2104.06020) | Debian experience and supply-chain integrity motivation |
| Reproducible Builds, [`SOURCE_DATE_EPOCH`](https://reproducible-builds.org/docs/source-date-epoch/) and [tools](https://reproducible-builds.org/tools/) | Concrete treatment of timestamps; `reprotest`, `diffoscope`, independent rebuilders, normalization, and environment variation |
| Ken Thompson, [“Reflections on Trusting Trust”](https://doi.org/10.1145/358198.358210), and David A. Wheeler, [diverse double-compiling](https://arxiv.org/abs/1004.5548) | The compiled artifact can contain behavior absent from the reviewed source; independent construction is evidence about the source-to-binary link, subject to an explicit trust base |
| Dolstra, de Jonge, and Visser, [“Nix: A Safe and Policy-Free System for Software Deployment”](https://www.usenix.org/conference/lisa-04/nix-safe-and-policy-free-system-software-deployment), and the [Nix store model](https://nix.dev/manual/nix/stable/store/) | Build and deployment as functional derivations over explicit inputs; immutable paths, dependency closures, side-by-side variants, and rollback |
| Bazel, [“Hermeticity”](https://bazel.build/basics/hermeticity) and [remote caching](https://bazel.build/remote/caching) | Actions with declared inputs, tools, commands, environment, and outputs; sandboxing and remote execution as tests of whether the declaration is honest |
| Dinah McNutt, Google SRE, [“Release Engineering”](https://sre.google/sre-book/release-engineering/) | Hermetic builds and repeatable releases at organizational scale |
| SLSA, [provenance specification](https://slsa.dev/spec/v1.2/provenance) | Verifiable claims about where, when, and how an artifact was produced; complementary to independent reproducibility rather than a synonym for it |
| David Goldberg, [“What Every Computer Scientist Should Know About Floating-Point Arithmetic”](https://docs.oracle.com/cd/E19957-01/806-3568/ncg_goldberg.html) | Floating-point rounding and the significance of evaluation order and implementation choices |
| PyTorch, [“Reproducibility”](https://docs.pytorch.org/docs/stable/notes/randomness) | Seeds, deterministic algorithms, hardware/platform variation, and the performance cost of determinism |
| Sculley et al., [“Hidden Technical Debt in Machine Learning Systems”](https://papers.neurips.cc/paper/5656-hidden-technical-debt-in-machine-learning-systems.pdf) | Learned models depend on an extensive ordinary-software envelope involving data, configuration, monitoring, consumers, and feedback loops |
| Breck et al., [“The ML Test Score”](https://research.google/pubs/the-ml-test-score-a-rubric-for-ml-production-readiness-and-technical-debt-reduction/) | Concrete tests and monitoring needed to place difficult-to-specify prediction behavior into a production system |

## Terminology

The literature does not use *repeatability*, *replicability*, and
*reproducibility* consistently.

- The [National Academies](https://www.nationalacademies.org/read/25303/chapter/3)
  uses *computational reproducibility* for consistent results from the same
  data, code, methods, and analysis conditions.
- [NIST measurement terminology](https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-d1-terminology)
  uses *repeatability* for agreement under the same measurement conditions and
  *reproducibility* for agreement under changed conditions.
- The chapter declares its own software-specific definition rather than
  attempting to settle the cross-disciplinary terminology.

## Candidate sidebars not yet used

- The SEC's
  [Knight Capital order](https://www.sec.gov/files/litigation/admin/2013/34-70694.pdf):
  inconsistent deployment, dormant code, missing automated risk limits, and
  inadequate response to machine-generated evidence.
- TigerBeetle's
  [architecture notes](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/ARCHITECTURE.md):
  a more recent deterministic-simulation design directly inspired by
  FoundationDB.
