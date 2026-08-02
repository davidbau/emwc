# Chapter 19: Coverage and the Quality of a Test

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

SQLite maintains 100 percent branch and MC/DC coverage for its core under its
TH3 harness in an as-deployed configuration. Taken alone, this sounds like a
coverage fetish. The surrounding system shows otherwise.[^sqlite]

SQLite uses multiple independently developed test harnesses, millions of test
cases, fuzzing, out-of-memory and I/O-error injection, crash and power-loss
tests, boundary tests, runtime assertions, undefined-behavior checks, and
mutation testing. Special macros distinguish defensive conditions expected
always or never to occur; test builds assert the expectation rather than
deleting the defensive code to improve the number. The project describes full
coverage as laborious and argues that its cost is justified for a tiny,
extremely widely deployed database library that remembers past mistakes.

This is the right way to read 100 percent. It is one maintained claim inside an
assurance system, not a certificate. SQLite narrows the core and configuration
to which the number applies, preserves defensive behavior, and uses other
techniques for faults structural coverage cannot see.

Most applications should not copy the threshold. They should copy the
accounting. State which artifact is covered, at which structural level, under
which configurations, and why the remaining gaps are accepted.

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

## An agent-facing coverage review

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

Coverage says where our existing journeys went. The next chapter asks how to
create better journeys automatically: random generators that shrink failures,
fuzzers that learn from feedback, and solvers that manufacture inputs for a
specific path.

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
