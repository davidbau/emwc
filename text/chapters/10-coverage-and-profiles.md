# Chapter 10: Coverage and Profiles

Run this test:

```python
def test_transfer():
    transfer(alice, bob, 100)
```

It may execute every line of `transfer`. It checks nothing. If the function
is empty, the test still passes.

Coverage measures where an execution went, not whether anyone would notice
a wrong result. This is easy to say and surprisingly hard to keep hold of. A
dashboard turns the question into 87 percent, the number becomes a gate, and
soon generated tests are visiting lines for the sake of visiting them.

Coverage is nonetheless valuable, as evidence of absence. An unexecuted
statement cannot have been tested by this run. Execution is necessary for a
dynamic test to observe a defect and nowhere near sufficient.

## Which structure did we cover?

Statement coverage asks whether each statement ran. Branch coverage asks
whether each conditional went both ways. For

```c
if (authorized && balance >= amount) transfer();
```

one unauthorized request satisfies statement coverage; branch coverage needs
the decision to be both true and false; condition coverage needs each
operand to vary; and modified condition/decision coverage (MC/DC) requires
each condition to be shown to change the outcome on its own. Path coverage
asks about whole routes through the function and quickly becomes
impossible: ten independent branches give 1,024 paths, and a loop gives
arbitrarily many.

Code is not the only map. Structural coverage begins from the implementation
and cannot reveal a missing requirement for which no code exists. A project
should also know which specification states and transitions its tests reach,
which protocol failures and recoveries, which configurations and schema
versions. A matrix is often more honest than a percentage. The uncovered
cell says what kind of generator is missing.

## Test the test by breaking the program

The empty transfer test has a subtler cousin:

```python
transfer(alice, bob, 100)
assert response.status == 200
```

The update code is covered, and a wrong balance does not affect the status.
The question that matters is: if this line were wrong, which assertion
would fail?

Mutation testing asks it mechanically. Introduce a small defect, replacing
`<` with `<=`, deleting a call, negating a condition, and run the suite. If
a test fails, it killed the mutant. If none does, either the suite cannot
tell the difference or the mutation preserved behavior.[^mutation] Mutation
supplies the counterfactual that coverage lacks. Not every mutant deserves a
test; some are equivalent to the original, and indiscriminate mutation is
expensive. But it is particularly effective against machine-generated tests,
which tend to mirror the implementation and inflate line coverage. A
surviving mutant gives the agent concrete work: find an input and an oracle
that distinguish this change, or explain why the change is equivalent. Do
not let the same agent weaken the production code so that mutants become
easier to kill.

## What 100 percent costs

SQLite has maintained 100 percent branch and MC/DC coverage of its core
since 2009, under a proprietary test harness.[^sqlite] Coverage is one layer
of a larger system. Four independently developed harnesses fuzz SQL and
database files. For out-of-memory testing, a replacement allocator fails
allocation 1, then 2, and so on until the operation succeeds, once with a
single failure and once with every later allocation also failing. A virtual
file system fails successive I/O operations and then runs an integrity
check. Crash tests reorder or damage unsynchronized writes and require each
transaction to be wholly committed or rolled back. And the coverage is
measured on an instrumented build, after which the suite is rerun on the
delivery build, which has exposed both undefined behavior and compiler bugs.
The 100 percent names one artifact and one configuration inside that
system. Copy the accounting, not necessarily the threshold.

## A profile is weighted coverage

A benchmark says whether a workload met a promise. A profile projects the
execution onto program structure to show where a resource accumulated. A
sampling profiler interrupts the program periodically and records the stack;
a flame graph draws the aggregate, with width for samples and height for
call depth. It is not a timeline, and a wide frame is a hypothesis rather
than a verdict.

Wall time and CPU time answer different questions; waiting on a lock costs
almost no CPU while dominating latency. Allocation and retained memory are
different again. Google-Wide Profiling sampled random machines for short
intervals and reached nearly every application in the fleet at less than
0.01 percent overhead, and its value was not that one sample was
authoritative but that neglected cost centers became visible.[^gwp]

The right way to use any of these maps is as the next experiment. When an
agent finishes a change, do not ask for “tests with good coverage.” Ask which
behaviors need evidence, which oracle would fail for each plausible wrong
behavior, which regions remain uncovered and why, and which mutant shows the
tests are sensitive. Give it the raw profile and the exact workload, and
require a prediction of how the profile will change before it edits the
code. The uncovered line, the unvisited protocol state, and the surviving
mutant all state a blind spot. They do not say how to reach it.

## Source notes

[^mutation]: Yue Jia and Mark Harman, [“An Analysis and Survey of the
    Development of Mutation Testing”](https://doi.org/10.1109/TSE.2010.62),
    *IEEE Transactions on Software Engineering* 37(5), 2011.

[^sqlite]: SQLite, [“How SQLite Is Tested”](https://www.sqlite.org/testing.html).

[^gwp]: Gang Ren et al., [“Google-Wide Profiling: A Continuous Profiling
    Infrastructure for Data
    Centers”](https://research.google/pubs/google-wide-profiling-a-continuous-profiling-infrastructure-for-data-centers/),
    *IEEE Micro* 30(4), 2010.
