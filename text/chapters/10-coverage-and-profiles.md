# Chapter 10: Coverage and Profiles

Run this test:

```python
def test_transfer():
    transfer(alice, bob, 100)
```

It may execute every line of `transfer`. It checks nothing. If the function
is empty, the test still passes.

Coverage measures where an execution went, not whether anyone would notice
a wrong result. A dashboard turns the question into 87 percent, and soon
generated tests visit lines for the sake of visiting them. An unexecuted
statement cannot have been tested by this run.

Execution is necessary for a dynamic test to see a defect and nowhere near
sufficient. This makes coverage a useful negative fact. It can tell us where
the run did not go, but it cannot tell us what the assertions would have
noticed there.

## Which structure did we cover?

Statement coverage asks whether each statement ran. Branch coverage asks
whether each conditional went both ways. For

```c
if (authorized && balance >= amount) transfer();
```

one unauthorized request satisfies statement coverage. Branch coverage
needs both outcomes. Condition coverage varies each operand. Modified
condition/decision coverage shows that each operand can change the result.
Ten independent branches already give 1,024 paths.

Code is not the only map. Structural coverage cannot reveal a missing
requirement with no code. A matrix of specification states, protocol
failures, configurations, and schema versions can be more honest than a
percentage. Which map we choose depends on the claim. If we care about
recovery, a line visited only on the happy path is not the unit that matters.

## Test the test by breaking the program

The empty transfer test has a subtler cousin:

```python
transfer(alice, bob, 100)
assert response.status == 200
```

The update code is covered, and a wrong balance does not affect the status.
The question that matters is: if this line were wrong, which assertion
would fail?

Mutation testing introduces a small defect, such as replacing `<` with `<=`
or deleting a call. If no test fails, the suite cannot see the change or the
mutation preserved behavior.[^mutation] Mutation supplies the counterfactual
that coverage lacks. It catches machine-generated tests that mirror the
implementation while checking little. A surviving mutant names the blind
spot.

Now we can ask a precise question: which input and assertion distinguish the
mutant from the original? The answer tests the test rather than adding
another visit to the same line. The task has a boundary.

## What 100 percent costs

SQLite has maintained 100 percent branch and MC/DC coverage of its core since
2009.[^sqlite] Four independent harnesses also fuzz SQL and database files. A
replacement allocator fails each successive allocation. A virtual file
system does the same for I/O, then runs an integrity check.

Crash tests damage unsynchronized writes and require each transaction to
commit or roll back whole. The suite runs on both instrumented and delivery
builds. The 100 percent names one layer of this system. The number is
impressive because the surrounding tests give it meaning. By itself, 100
percent would still accept our empty `transfer` function.

## A profile is weighted coverage

A profile projects execution onto program structure. A sampling profiler
records stacks periodically. A flame graph uses width for samples and height
for call depth. A wide frame is a hypothesis, not a verdict.

Wall time and CPU time answer different questions. Waiting on a lock costs
little CPU while dominating latency. Google-Wide Profiling sampled random
machines for short intervals. It reached nearly every fleet application at
less than 0.01 percent overhead and made neglected costs visible.[^gwp]

These maps propose the next experiment. An uncovered line, unvisited protocol
state, or surviving mutant names a blind spot. A profile attached to an exact
workload can test a prediction about a change. None says how to repair the
program.

## Source notes

[^mutation]: Yue Jia and Mark Harman, [“An Analysis and Survey of the
    Development of Mutation Testing”](https://doi.org/10.1109/TSE.2010.62),
    *IEEE Transactions on Software Engineering* 37(5), 2011.

[^sqlite]: SQLite, [“How SQLite Is Tested”](https://www.sqlite.org/testing.html).

[^gwp]: Gang Ren et al., [“Google-Wide Profiling: A Continuous Profiling
    Infrastructure for Data
    Centers”](https://research.google/pubs/google-wide-profiling-a-continuous-profiling-infrastructure-for-data-centers/),
    *IEEE Micro* 30(4), 2010.
