# Testing research map

## Chapter 17: The Oracle

- Elaine Weyuker, “On Testing Non-Testable Programs” (The Computer Journal,
  1982): challenges the routine assumption that a tester can know whether an
  observed output is correct; defines programs as non-testable when no oracle
  exists or deciding correctness is extraordinarily expensive; proposes partial
  checks and pseudo-oracles.
  <https://doi.org/10.1093/comjnl/25.4.465>
- Earl Barr, Mark Harman, Phil McMinn, Muzammil Shahbaz, and Shin Yoo, “The
  Oracle Problem in Software Testing: A Survey” (TSE, 2015): comprehensive
  taxonomy of specified, derived, implicit, and human oracles, including
  metamorphic relations, models, contracts, and multiple implementations.
  <https://discovery.ucl.ac.uk/id/eprint/1471263/>
- William McKeeman, “Differential Testing for Software” (Digital Technical
  Journal, 1998): uses agreement among independent comparable implementations
  as a practical pseudo-oracle, with compiler testing as the central case.
  <https://www.cs.tufts.edu/comp/150FP/archive/bill-mckeeman/DifferentailTesting.pdf>
- T. Y. Chen et al., “Metamorphic Testing: A Review of Challenges and
  Opportunities” (ACM Computing Surveys, 2018): tests relationships among
  multiple executions when the exact answer to one execution is unavailable.
  <https://doi.org/10.1145/3143561>

## Chapter 18: Coverage and the Quality of a Test

- Marko Ivanković, Goran Petrović, René Just, and Gordon Fraser, “Code Coverage
  at Google” (ESEC/FSE 2019): coverage computed for roughly one billion lines
  daily in seven languages, made actionable at the changeset and code-review
  level; includes adoption and developer survey evidence.
  <https://research.google/pubs/code-coverage-at-google/>
- SQLite, “How SQLite Is Tested”: official description of statement, branch,
  and MC/DC coverage; 100% branch and MC/DC for the core in an as-deployed
  configuration, alongside four independent harnesses, fault injection,
  fuzzing, assertions, and mutation testing. It explicitly calls full coverage
  laborious and not generally cost-effective.
  <https://www.sqlite.org/testing.html>
- David Schuler and Andreas Zeller, “Assessing Oracle Quality with Checked
  Coverage” (ICST 2011): distinguishes code executed by a test from code whose
  effects can reach a check, motivating assertion/checked coverage.
  <https://www.st.cs.uni-saarland.de/publications/details/schuler-icst-2011/>
- Yue Jia and Mark Harman, “An Analysis and Survey of the Development of
  Mutation Testing” (TSE, 2011): fault-based assessment by making small
  syntactic mutations and asking whether the suite detects them; covers
  equivalent-mutant and cost problems.
  <https://doi.org/10.1109/TSE.2010.62>

## Chapter 19: Generators, Fuzzers, and Solvers

- Koen Claessen and John Hughes, “QuickCheck: A Lightweight Tool for Random
  Testing of Haskell Programs” (ICFP 2000): executable properties, composable
  random generators, classification of generated data, and the origin of the
  modern property-based testing style.
  <https://doi.org/10.1145/351240.351266>
- Michal Zalewski, *American Fuzzy Lop* documentation: coverage-guided mutation
  of a seed corpus, compact execution feedback, queue curation, deterministic
  stages and randomized havoc; primary implementation account.
  <https://github.com/google/AFL>
- Cristian Cadar, Daniel Dunbar, and Dawson Engler, “KLEE: Unassisted and
  Automatic Generation of High-Coverage Tests for Complex Systems Programs”
  (OSDI 2008): symbolic execution and constraint solving over 452 programs;
  generated high-coverage tests and found Coreutils defects.
  <https://www.usenix.org/conference/osdi-08/presentation/klee-unassisted-and-automatic-generation-high-coverage-tests-complex>
- Xuejun Yang, Yang Chen, Eric Eide, and John Regehr, “Finding and
  Understanding Bugs in C Compilers” (PLDI 2011): Csmith generated valid C
  programs while avoiding undefined and unspecified behavior, then used
  differential testing; reported more than 325 previously unknown compiler bugs
  over three years.
  <https://users.cs.utah.edu/~regehr/papers/pldi11-preprint.pdf>

## Chapter 20: Simulated Worlds

- FoundationDB, “Simulation and Testing,” plus Zhou et al., “FoundationDB: A
  Distributed Unbundled Transactional Key Value Store” (SIGMOD 2021): the
  database was designed with a deterministic, single-process simulation of
  networks, disks, processes, workloads, failures, and recovery; paired with
  live performance and hardware failure testing because the simulation omits
  real parallelism and physical behavior.
  <https://apple.github.io/foundationdb/testing.html>
  <https://www.foundationdb.org/files/fdb-paper.pdf>
- Madan Musuvathi, Shaz Qadeer, and Thomas Ball, “CHESS: A Systematic Testing
  Tool for Concurrent Software” (MSR-TR-2007-149): replaces uncontrolled
  scheduling with a deterministic scheduler, repeatedly replays a scenario,
  and systematically explores schedules, prioritizing small preemption bounds.
  <https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/tr-2007-149.pdf>
- Jepsen, project and research-ethics descriptions: executes workloads against
  real dedicated clusters, introduces faults through a nemesis, and checks
  histories against a model. Included as the necessary external complement to
  simulation, and as an example of precise public claims.
  <https://jepsen.io/>
  <https://jepsen.io/analyses/ethics>

## Chapter 21: Replaying and Expanding Real Use

- David Bau, “The Teleport Contest” and the contest specification: deterministic
  sessions capture seed and keystrokes from reference NetHack, then compare
  PRNG events and 80-by-24 terminal screens step by step; public and held-out
  sessions distinguish iteration evidence from evaluation evidence.
  <https://mazesofmenace.ai/announcement/>
  <https://mazesofmenace.ai/>
- Vicent Martí, “Move Fast and Fix Things” (GitHub, 2016): production shadow
  comparison with Scientist during a libgit2 merge migration; control output
  served to users, candidate executed without authority, tens of millions of
  comparisons, mismatch and tail-latency analysis before cutover.
  <https://github.blog/engineering/move-fast/>
- Rui Qian et al., “Record and Replay of Online Traffic for Microservices with
  Automatic Mocking Point Identification” (ICSE SEIP, 2022): industrial account
  of why request values alone are insufficient for replay when microservices
  depend on complex online environments; static analysis identifies dependency
  mocking points.
  <https://conf.researchr.org/details/icse-2022/icse-2022-seip---software-engineering-in-practice/7/Record-and-Replay-of-Online-Traffic-for-Microservices-with-Automatic-Mocking-Point-Id>

## Chapter 22: Measuring Time and Space

- Tomas Kalibera and Richard Jones, “Rigorous Benchmarking in Reasonable Time”
  (ISMM 2013): hierarchical sources of variation, pilot measurements,
  repetitions allocated at the right levels, and effect-size confidence
  intervals rather than unqualified means.
  <https://kar.kent.ac.uk/33611/>
- Todd Mytkowicz, Amer Diwan, Matthias Hauswirth, and Peter Sweeney, “Producing
  Wrong Data Without Doing Anything Obviously Wrong!” (ASPLOS 2009): showed
  contradictory performance conclusions caused by environment size, link
  order, and memory layout; recommends randomization and causal analysis.
  <https://doi.org/10.1145/1508244.1508275>
- Jeffrey Dean and Luiz André Barroso, “The Tail at Scale” (CACM, 2013): fanout
  makes rare component latency common at user level; motivates percentile
  distributions and tail-tolerant design rather than average-only reporting.
  <https://research.google/pubs/the-tail-at-scale/>
- Gang Ren et al., “Google-Wide Profiling: A Continuous Profiling
  Infrastructure for Data Centers” (IEEE Micro, 2010): low-overhead sampled
  profiling across production applications and machines, aggregated for stable
  fleet-scale evidence.
  <https://research.google/pubs/google-wide-profiling-a-continuous-profiling-infrastructure-for-data-centers/>

## Chapter 23: Agents That Test

- Mark Utting, Alexander Pretschner, and Bruno Legeard, “A Taxonomy of
  Model-Based Testing Approaches” (STVR, 2012; technical report 2006):
  distinguishes models of system and environment, offline and online test
  generation, selection criteria, execution, and conformance relations.
  <https://hdl.handle.net/10289/81>
- Ke Mao, Mark Harman, and Yue Jia, “Sapienz: Multi-objective Automated Testing
  for Android Applications” (ISSTA 2016): search over action sequences to
  maximize coverage and fault revelation while minimizing sequence length;
  reported 558 previously unknown crashes across 1,000 popular apps.
  <https://discovery.ucl.ac.uk/id/eprint/1508043/>
- Meta, “Sapienz: Intelligent Automated Software Testing at Scale” (2018):
  production deployment on the Facebook Android app, designing and executing
  tens of thousands of test cases daily, with reusable motif actions and tests.
  <https://engineering.fb.com/2018/05/02/developer-tools/sapienz-intelligent-automated-software-testing-at-scale/>
- Heinrich Küttler et al., “The NetHack Learning Environment” (NeurIPS 2020):
  establishes NetHack as a fast but complex environment for long-horizon
  exploration, planning, skill acquisition, and generalization.
  <https://proceedings.neurips.cc/paper/2020/hash/569ff987c643b4bedf504efda8f786c2-Abstract.html>
- David Bau, Mazes of Menace self-play design and implementation (local repo
  inspected at commit `de4b679`): screen-only perception, persistent map and
  status memory, priority-based decisions, deterministic agent RNG, separate C
  and JS adapters, trace capture and stress-testing roles. The exploration notes
  document metric and target-selection failures as well as successful cases.
  <https://github.com/davidbau/mazesofmenace/blob/main/selfplay/SELFPLAY_DESIGN.md>
