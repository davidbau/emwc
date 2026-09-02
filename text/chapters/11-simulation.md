# Chapter 11: Simulation

A distributed service depends on packets arriving late, clocks drifting,
disks filling, processes pausing, and concurrent operations reaching shared
state in different orders. Running more tests against a quiet cluster
exercises one benign ordering again and again. A simulation makes the
environment's choices into inputs.

## The virtual clock

Wall-clock testing spends most of its time waiting. A retry policy with
delays of one, two, four, and eight minutes takes fifteen minutes to
observe. A virtual clock advances to the next scheduled event:

```text
while events remain:
    event = earliest_event()
    now = event.time
    run(event)
    check_invariants()
```

This permits accelerated time, exact boundary tests, and deliberate
orderings of simultaneous events. It also exposes a design flaw whenever a
library quietly reads the operating-system clock, because every escape from
virtual time is an unrecorded input.

The same move applies to the rest of the environment. A virtual network
delivers, delays, duplicates, reorders, and drops. A virtual disk
distinguishes a returned write from a durable one, and can restart from the
durable prefix. Process control pauses, kills, and replaces nodes. Every
fault needs a named injection point at an effect boundary that the
production implementation already crosses, never a scattering of `if
random_failure()` through business logic. A world without inhabitants tests
nothing, so workload actors create accounts, rotate leaders, and play the
game, and invariants are checked after every event: acknowledged data is
never lost, committed transactions have a legal serialization, at most one
owner holds a lease.

## Schedules are an input space

Shared-memory concurrency has the same input space inside one process.
Stress testing waits for the operating system to pick an unlucky
interleaving. Microsoft's CHESS interposed on the synchronization APIs, ran
one enabled thread at a time, and replayed execution prefixes while
systematically changing the next choice, searching schedules with few forced
preemptions first.[^chess]

One concurrency-runtime test had hung once in months of nightly stress runs.
CHESS found the deadlock after 6,737 schedules and about twenty seconds: one
worker registered to receive a task and was preempted; a second began
cancellation and was preempted before recording it; the first then consumed
work the cancellation protocol assumed would remain. The saved schedule
reproduced the failure immediately. Across the reported applications CHESS
found 25 new bugs, 21 of which months of stress testing had never shown.
“All schedules up to two preemptions” is a reproducible claim. “We stressed
it overnight” is only a duration.

## Design for the test world

FoundationDB built its simulator before it built its database.[^fdb] The
Flow runtime runs an entire cluster, using the production database logic, as
actors in one single-threaded process. Network, disk, time, and process
failure are virtual, and every random choice comes from a seed, so the same
run reconstructs the same event order. The workloads are small executable
specifications: one stores keys in a ring, repeatedly changes a key and its
successor, and checks the invariant around the whole ring. A fault called
swizzle-clog disables a subset of network links one at a time and restores
them in another random order. The project reports on the order of a trillion
CPU-hours of accumulated simulated testing, possible because virtual time
skips the waiting and failures happen far more often than in a data center.

Simulation constrained the architecture. Blocking calls, uncontrolled
threads, hidden randomness, and direct operating-system effects would break
replay, so the code does not contain them. The same constraint bought a
second benefit: when fault injection exposed two independent defects in
ZooKeeper, the team replaced it with their own Paxos implementation and
tested the replacement against the same randomized histories, and no
production defect in the replacement had been reported a decade later.

The single-threaded world cannot test real parallelism, third-party
components, or physical devices. A simulator can hide a defect by omitting
its cause, so version the world with the system, run the same conformance
tests against the simulated and real adapters, and test outside the model
too. Jepsen runs clients against a real cluster while a separate process
cuts links and pauses nodes, records every operation, and asks whether the
resulting history is allowed by the stated consistency model.[^jepsen]
Findings from the real world should become simulator cases whenever the
abstraction can represent them.

## Import a world by recording it

Engineers invent orderly scenarios. Users open old documents, lose
connectivity mid-operation, and encounter data written by earlier versions.
A replay corpus keeps those histories as test worlds, and shadow execution
imports current production inputs without giving the candidate authority
over the result.

GitHub used this while replacing its merge implementation. Its Scientist
library ran the old code and the new candidate on each request, returned only
the old result, and recorded whether they agreed and how long each took. The
team started with one percent of merges. Four days of comparison found two
serious defects in the old implementation and three performance problems in
the new one. After tens of millions of trials, every request ran through
both paths for a day without a mismatch before the switch.[^scientist]
Discarding a return value does not make effects harmless. A shadow must not
charge a card or acquire a lease, so effects are redirected and the extra
load is bounded.

## Put an explorer inside the world

A generator chooses a case before execution. A testing agent chooses the
next action after seeing the state, which makes it useful for games,
consoles, and long workflows whose interesting states require many valid
steps. Reaching a late dungeon in NetHack takes navigation, inventory
management, combat, and recovery from earlier mistakes.

Separate the explorer from the oracle. The agent receives a semantic
observation and a set of permitted actions; the world supplies consequences;
independently maintained invariants and comparators decide whether the
history is acceptable. If the agent both acts and declares success,
eloquent play-by-play replaces testing. And preserve the journey rather than
the agent's memory of it: the initial state, the actions, the seed, and the
failing observation, minimized until it is an ordinary replay that no longer
needs the explorer that found it.

Every result of a simulation is conditional on the world model and the
oracle. That is a limit and also the point. The environment stops being an
excuse and becomes an experimental object.

## Source notes

[^chess]: Madan Musuvathi, Shaz Qadeer, and Thomas Ball, [“CHESS: A
    Systematic Testing Tool for Concurrent
    Software”](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/tr-2007-149.pdf),
    Microsoft Research Technical Report MSR-TR-2007-149.

[^fdb]: Jingyu Zhou et al., [“FoundationDB: A Distributed Unbundled
    Transactional Key Value
    Store”](https://www.foundationdb.org/files/fdb-paper.pdf), SIGMOD 2021;
    FoundationDB, [“Simulation and
    Testing”](https://apple.github.io/foundationdb/testing.html).

[^jepsen]: Jepsen, [“Distributed Systems Safety Research”](https://jepsen.io/).

[^scientist]: Jesse Toth, [“Scientist: Measure Twice, Cut Over
    Once”](https://github.blog/engineering/scientist/), GitHub Engineering,
    2015.
