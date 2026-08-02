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

Research pending.

## Chapter 20: Simulated Worlds

Research pending.

## Chapter 21: Replaying and Expanding Real Use

Research pending.

## Chapter 22: Measuring Time and Space

Research pending.

## Chapter 23: Agents That Test

Research pending.
