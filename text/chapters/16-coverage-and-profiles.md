# Chapter 16: Coverage and Profiles

Run this test:

```python
def test_transfer():
    transfer(alice, bob, 100)
```

It may execute every line in `transfer`. It checks nothing. If the function is
empty, the test still passes.

Coverage measures where an execution went, not whether anyone would notice a
wrong result. This distinction is easy to repeat and surprisingly hard to keep
in practice. A dashboard turns a complicated question into 87 percent, the
number becomes a gate, and soon generated tests are visiting lines for the sake
of visiting them.

Coverage is valuable evidence of absence: an unexecuted statement could not
have been tested by this run. Execution is necessary for a dynamic test to
observe a defect. It is nowhere near sufficient.

A profile asks a related question with weights. Instead of marking that a
structure was reached, it estimates how much time, allocation, memory, I/O, or
another resource accumulated there. Coverage and profiles are maps of
executions. Neither is a verdict, and neither explains its own pattern.

## Which structure did we cover?

“Code coverage” names several different measurements.

**Statement coverage** records whether each executable statement ran. It finds
large untouched regions cheaply. It does not require either outcome of a
conditional.

**Branch coverage** records whether each control-flow branch took each
direction. For

```c
if (authorized && balance >= amount) transfer();
```

statement coverage can be satisfied by one unauthorized request. Branch
coverage needs the decision both true and false, but may still leave one of the
two conditions fixed.

**Condition coverage** asks whether individual Boolean conditions have taken
both values. **Modified condition/decision coverage** goes further: each
condition must be shown to affect the decision independently while other
conditions are held appropriately fixed. MC/DC is used where evidence about
decision logic justifies the extra test design effort.

**Path coverage** asks whether complete control-flow paths were exercised. It
quickly becomes impossible. Ten independent branches can yield 1,024 paths. A
loop admits arbitrarily many. Real programs also have calls, exceptions,
callbacks, and schedules. Any practical path metric chooses a bound or an
abstraction.

The measurement unit matters too. Source statements, compiler branches, and
machine instructions do not correspond one-to-one. Optimizers transform the
artifact; generated code and exceptional edges may be omitted; feature flags
select different programs. A coverage report is meaningful only with its build,
instrumentation, configuration, test selection, and exclusions.

## Code is not the only map

Structural coverage begins from the implementation. It cannot reveal a missing
requirement for which no code exists.

A system should also track coverage over other maps:

- requirements and acceptance criteria;
- public API operations and error classes;
- states and transitions from the specification;
- protocol messages, retries, failures, and recovery modes;
- supported platforms, configurations, schemas, and versions;
- risk categories and previously observed fault classes; and
- domain combinations selected by engineers.

These are not all percentages. A matrix is often more honest. Which storage
engines have been tested under crash recovery? Which authentication methods
have been combined with account recovery? Which NetHack actions and dungeon
states occur in the session corpus? The uncovered cell tells us what kind of
generator or fixture is missing.

Coverage is most useful when tied to a hypothesis. “This change adds a timeout
path; show me tests that enter it, expire it, race it against success, and
observe cleanup.” A global number can hide all four omissions.

## Did the observation reach a check?

The empty transfer test exposes the gap between execution and judgment. A less
obvious version contains an assertion unrelated to the changed state:

```python
transfer(alice, bob, 100)
assert response.status == 200
```

The account-update code is covered, but a wrong balance may not influence the
status. Researchers have called the stronger measure *checked coverage*: which
executed statements can affect a value actually checked by an oracle.[^checked]
The exact analysis is difficult, but the question is practical: if this line
were wrong, which assertion would fail?

Audit tests from the assertion backward. Confirm that important effects flow to
the check. Watch for mocks that absorb calls without recording arguments,
snapshots with broad ignored fields, comparisons that normalize away the
defect, and exception tests that accept any exception rather than the required
one.

Assertion density is no substitute. Ten assertions derived from the same wrong
intermediate value provide one line of evidence. A good test usually has a
small number of claims tied directly to its purpose, plus global invariants that
catch collateral damage.

## Test the test by breaking the program

Mutation testing evaluates a suite by introducing small defects: replace `<`
with `<=`, delete a call, negate a condition, change a returned constant, or
remove an exception. If the tests fail, they *kill* the mutant. If they pass,
either the suite cannot distinguish the change or the mutation preserved
behavior.[^mutation]

Mutation supplies the counterfactual that coverage lacks. We know the code ran;
would the test notice if it did the wrong thing?

Not every mutant deserves a test. `x + 0` and `x` may be equivalent; defensive
or unreachable code may create unkillable cases; indiscriminate mutation is
expensive. Use operators that represent plausible faults in the language and
domain. Sample changes or target modified and critical code. Inspect surviving
mutants by category rather than chasing a perfect score.

Mutation is particularly effective against machine-generated tests. An agent
can produce tests that mirror the current implementation and inflate line
coverage. A mutation campaign asks those tests to disagree with altered
implementations. Surviving mutants give the agent concrete work: find an input
and oracle that distinguish this change, or explain why the change is
equivalent.

Do not let the repair agent weaken production code so mutants become easier to
kill, or modify the mutation configuration to exclude inconvenient regions.
The judge and producer need separate ownership.

## SQLite: what 100 percent actually costs

SQLite has maintained 100 percent branch and MC/DC coverage for its core under
the proprietary TH3 harness since 2009.[^sqlite] The stronger MC/DC claim means
each condition in a compound decision is shown independently to change its
outcome; `testcase()` markers expose bit-vector conditions ordinary branch
instrumentation would miss.

Coverage is only one layer. Four independently developed harnesses fuzz SQL and
database files, exercise boundaries, and inject failures. For out-of-memory
tests, a replacement allocator fails allocation 1, then 2, and so on until the
operation succeeds, once with a single failure and once with every later
allocation also failing. An analogous virtual file system fails successive I/O
operations, then runs `PRAGMA integrity_check`. Crash tests reorder or damage
writes not yet synchronized and require the transaction to be wholly committed
or rolled back.[^sqlite]

SQLite measures coverage on an instrumented build, calls that run a test of the
test suite, then recompiles with delivery options and reruns the tests. Different
outputs have exposed undefined behavior and compiler defects. Thus 100 percent
names one artifact and configuration inside a larger assurance system, not a
certificate. Copy the accounting, not necessarily the threshold.

## Coverage in a giant repository

At repository scale, collecting coverage can itself be a distributed-systems
problem. Google's published system computed coverage for about a billion lines
of code daily across seven languages. Its central product decision was to show
coverage on changesets during review, where an engineer could act on uncovered
new lines, rather than offer only a remote organization-wide percentage.[^google]

Change coverage is useful but incomplete. A modified condition can expose an
old branch. A new caller can make old error handling reachable. A deletion can
remove the only assertion for unchanged code. Combine local change information
with periodic whole-system views and risk-based suites.

Coverage data has operating costs: instrumented builds, storage, test-to-code
mapping, merged reports, flaky executions, and confusing generated files.
Assign an owner and an age. Yesterday's green report for a different binary is
not today's evidence.

## A profile is weighted coverage

A benchmark says that a workload met or missed an end-to-end promise. A
profile projects that execution onto program structures to show where a
resource accumulated.

A sampling CPU profiler interrupts the program periodically and records its
stack. Aggregating the stacks estimates the distribution of on-CPU work with
far less disturbance than tracing every call. A flame graph renders that
distribution: width represents samples, while vertical position represents
call-stack ancestry. It is not a timeline. A wide frame is a place to form a
hypothesis, not proof that the function is wasteful.

Wall-time and off-CPU profiles answer different questions. Waiting for a lock,
disk, timer, or service consumes little CPU while dominating request latency.
Allocation profiles measure bytes created; heap profiles measure objects still
live or retained; peak resident memory includes effects neither view fully
explains. A program can allocate furiously while retaining little, or allocate
once and leak everything. “Memory usage” is not one measurement.

Production profiles reveal workloads a laboratory misses. Google-Wide
Profiling randomly selected machines and sampled hardware counters, kernel
activity, and stacks for short intervals. Collectors stopped if failures
crossed a threshold, and symbolization happened off-host. Sampling across both
machines and time eventually reached nearly every application at less than
0.01 percent aggregate overhead.[^gwp] The scale did not make one sample
authoritative; it made neglected cost centers visible.

Interpret every profile with its artifact, workload, sampling mechanism, and
denominator. A frame containing 30 percent of samples may have become cheaper
while the rest of the program became much cheaper still. A line correlated
with cache misses may not cause them. Compare profiles after a controlled
change, then design an experiment that can isolate the proposed cause.

## Turn a map into the next experiment

When an agent finishes a change, do not ask merely for “tests with good
coverage.” Ask it to produce a coverage argument:

1. Which new or changed behaviors require evidence?
2. Which requirements, states, branches, failures, and configurations exercise
   them?
3. What oracle would fail for each plausible wrong behavior?
4. Which relevant regions remain uncovered, and why?
5. Which mutation or deliberate fault demonstrates that the tests are
   sensitive?

Use coverage reports to direct attention, not to generate filler. An uncovered
line may reveal a missing test, dead code, an infeasible branch, or a design
that hides too many responsibilities in one function. Each conclusion suggests
a different repair.

For a profile, ask the corresponding questions: which workload created this
distribution, which cost is consequential, which stack or wait explains the
budget, and what controlled change would distinguish the hypothesis from its
alternatives? Give an agent the raw profile and exact workload, not a screenshot
of the widest frame. Require it to predict how the profile and end-to-end
benchmark should change before it edits the code.

The uncovered line, unvisited protocol state, surviving mutant, and unsampled
production path all state a blind spot. They do not say how to reach it.
Chapter 17 makes the world itself programmable so the project can construct
the missing histories.

## Notes

[^checked]: David Schuler and Andreas Zeller, “Assessing Oracle Quality with
    Checked Coverage,” *ICST 2011*,
    <https://www.st.cs.uni-saarland.de/publications/details/schuler-icst-2011/>.

[^mutation]: Yue Jia and Mark Harman, “An Analysis and Survey of the
    Development of Mutation Testing,” *IEEE Transactions on Software
    Engineering* 37, no. 5 (2011), pp. 649–678,
    <https://doi.org/10.1109/TSE.2010.62>.

[^sqlite]: SQLite, “How SQLite Is Tested,”
    <https://www.sqlite.org/testing.html>.

[^google]: Marko Ivanković, Goran Petrović, René Just, and Gordon Fraser, “Code
    Coverage at Google,” *ESEC/FSE 2019*, pp. 955–963,
    <https://research.google/pubs/code-coverage-at-google/>.

[^gwp]: Gang Ren et al., “Google-Wide Profiling: A Continuous Profiling
    Infrastructure for Data Centers,” *IEEE Micro* 30, no. 4 (2010), pp.
    65–79,
    <https://research.google/pubs/google-wide-profiling-a-continuous-profiling-infrastructure-for-data-centers/>.
