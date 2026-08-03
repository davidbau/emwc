# Chapter 17: Simulation

A distributed service depends on packets arriving late, clocks moving, disks
filling, processes pausing, leaders disappearing, and concurrent operations
reaching shared state in different orders. Running more tests against a quiet
cluster repeatedly exercises one benign ordering. A simulation makes those
environmental choices into inputs.

The simulator implements the environment's contract—time, communication,
storage, scheduling, failure, and recovery—around production code. A seed
selects choices and a trace records them. This can turn a rare failure into a
replayable test and compress years of faults into hours, but the simulated
environment may omit behavior on which production depends.

Simulation has two directions. It can construct worlds from a model, or import
a world that actually occurred and make it repeat. An adaptive testing agent
can then act inside either world. All three uses depend on the same boundary:
the world supplies states and consequences, a policy selects actions, and an
oracle judges the resulting history.

## The virtual clock

Wall-clock testing spends most of its time waiting. A retry policy with delays
of one, two, four, and eight minutes takes fifteen minutes to observe. A virtual
clock advances immediately to the next scheduled event.

Code under test must obtain time and timers through a replaceable interface. A
simulator maintains an event queue ordered by virtual time and a deterministic
tie-breaker:

```text
while events remain:
    event = earliest_event()
    now = event.time
    run(event)
    check_invariants()
```

This permits accelerated time, exact boundary tests, and deliberate orderings
of simultaneous events. It also exposes a design flaw when some library quietly
reads the operating-system clock. Every escape from virtual time is an
unrecorded input.

Wall clocks and monotonic clocks have different contracts. Calendar time can
jump because of synchronization or administrative change. Monotonic duration
should not. Simulate both. Include clock skew between nodes if the protocol can
observe it, but do not invent impossible behavior merely because the simulator
makes it easy.

## Networks, disks, and processes

A virtual network delivers, delays, duplicates, reorders, and drops messages,
and corrupts them only where the real channel permits. It models connection
establishment and closure; a partition changes connectivity among particular
nodes rather than setting one `networkDown` flag.

A virtual store distinguishes a returned write from a durable write. It can
fail operations, reorder permitted writes, truncate data, exhaust capacity, and
restart from the durable prefix. A reliable-map simulation proves only that the
code works with reliable maps.

Process control pauses, crashes, restarts, and replaces nodes. Resource limits
deny allocations or file descriptors. External services return errors, stale or
malformed data, and delayed success. Every fault needs a named injection point
and replayable choice.

Do not scatter test-only `if random_failure()` calls through business code.
Place choices at effect boundaries whose production implementations already
perform network, storage, clock, scheduling, and process operations. The
simulator and real adapter should satisfy the same interface and conformance
tests.

## Workloads and invariants

A world without inhabitants tests nothing. Workload actors create accounts,
read and write records, rotate leaders, join and leave groups, or play a game.
They maintain enough model state to generate meaningful next actions and judge
global properties.

Check invariants frequently, ideally after every quiescent event:

- acknowledged data is never lost under the promised failure bound;
- committed transactions have a legal serialization;
- money or inventory is conserved;
- at most one owner holds an exclusive lease;
- no live task has lost its parent or failure channel; and
- eventually due work completes when the environment becomes fair.

Safety failures usually have a finite bad prefix. Progress requires a fairness
model: if the simulator may drop every message forever, no protocol can promise
delivery. State the environment assumption next to the liveness oracle.

Generate failures aggressively: kill a process between storage operations,
delay the acknowledgment that normally wins a race, fill the disk during
recovery, or compress a year of lease renewals into seconds. Rare production
events are often the most valuable test cases.

## Schedules are an input space

Shared-memory concurrency produces a similar input space inside one process.
Stress testing waits for the operating-system scheduler to select an unlucky
interleaving. Microsoft's CHESS interposed on synchronization and threading
APIs, ran one enabled thread at a time, and replayed execution prefixes while
systematically changing the next scheduling choice. *Preemption bounding*
searched executions with few forced context switches first.[^ch20-chess]

One Microsoft concurrency-runtime test had hung once in months of nightly
stress runs. CHESS found the deadlock after 6,737 schedules and just over twenty
seconds: one worker registered to receive a task and was preempted; a second
worker began cancellation but was preempted before recording that fact; the
first worker then consumed work that the cancellation protocol assumed would
remain. The saved schedule reproduced the failure immediately. Across the
reported applications, CHESS found 25 previously unknown bugs; 21 had never
appeared in months of stress testing.

“All schedules up to two preemptions” is a reproducible bounded claim; “we
stressed it overnight” is only a duration.

A single-threaded event simulator gets determinism by serializing events. That
does not test weak memory, data races, true parallel execution, or bugs in
thread-safe libraries. Use a scheduler tool or real multithreaded stress tests
for those claims. The simulated and physical regimes cover different state
spaces.

## FoundationDB: design for the test world

FoundationDB built deterministic simulation with the database. Its Flow actor
runtime can execute a complete cluster, using the production database logic,
as actors in one single-threaded process. Virtual implementations replace
network, disks, time, and process failure; every random choice comes from a
seed, so the same run reconstructs the same event order.[^foundationdb]

The workloads are small executable specifications. A transaction-isolation
test stores keys in a cycle, repeatedly changes one key and its successor, and
checks the invariant around the whole ring. A fault called *swizzle-clog*
chooses a subset of machines, disables their network links one at a time, then
restores the links in another random order. FoundationDB reports tens of
thousands of simulated tests nightly and roughly a trillion CPU-hours of
accumulated simulated testing. The unusual scale is possible because virtual
time skips waits and failures occur far more often than they do in a data
center.

Simulation constrained the architecture: blocking calls, uncontrolled threads,
hidden randomness, and direct operating-system effects would break replay.
FoundationDB therefore supplements it with live performance and hardware fault
tests. The single-threaded world cannot test real parallelism, third-party
components, or physical devices.

## Test the world itself

A simulator can hide a defect by omitting its cause. Run adapter conformance
tests against simulated and real implementations; compare real traces with the
simulator's allowed orders and errors; and verify that injected disk failure,
partitions, and crashes really remove the promised capabilities. Version the
world with the system.

Then test outside. A Jepsen test runs clients against a dedicated real cluster
while an independent *nemesis* cuts links, pauses processes, changes clocks, or
applies another named fault. It records every invocation and completion as a
history. A checker then asks whether that history belongs to the set allowed by
a stated consistency model—for example, whether all completed transactions can
be placed in one serial order consistent with their observations.[^jepsen]
Jepsen publishes the harness with each analysis because a finite experiment
can miss histories and the harness itself can be wrong. Hardware labs expose
filesystem, kernel, firmware, timing, and deployment behavior no in-process
model contains. Production canaries expose scale and workload assumptions.
Findings from each regime should become simulator cases whenever the abstraction
can represent them faithfully.

## Import a world by recording it

Engineers invent orderly scenarios. Users open old documents, change settings
mid-operation, lose connectivity, retry, and encounter data written by earlier
versions. A replay corpus preserves those histories as test worlds.

Choose a boundary around the component. Record ordered actions, initial state,
configuration, consequential clock and scheduling choices, dependency
responses, identities that connect sessions, the artifact, and the observations
the oracle will judge. Capturing only an HTTP request is not replay if the
answer depended on a database, cache, feature assignment, and three downstream
services.

A replay has four possible outcomes: exact agreement, an accepted difference
under a declared normalizer, a behavioral disagreement, or failure to recreate
the world. The fourth is a failure of evidence, not a product pass or failure.
A harness that silently calls a live dependency has stopped replaying and begun
operating.

Shadow execution imports current production inputs without giving the candidate
authority over the result. GitHub used this technique while replacing its
repository merge implementation. Its Scientist library ran the old control and
the libgit2 candidate, returned only the control result, and recorded equality
and duration. The team began with one percent of merge requests; four days of
comparison found two serious defects in the old implementation as well as three
performance problems in the candidate. After tens of millions of trials, all
requests ran through both paths for 24 hours without a mismatch or slow
candidate before the switch.[^scientist]

Discarding a return value does not make effects harmless. A shadow must not
charge a card, send an email, consume a queue item, or acquire a lease. Redirect
effects to isolated stores, compare plans before execution, bound the extra
load, and provide a kill switch.

Recorded histories can seed new ones. Move values to boundaries, insert delay,
duplicate a retry, fail a dependency call, delete or substitute an action, or
splice a suffix onto a compatible semantic state. Preserve causal
preconditions, then minimize any disagreement back to the smallest replayable
history. Production traces carry production privacy obligations; collection,
sanitization, access, retention, and deletion are part of the simulator's
design.

## Put an adaptive explorer inside the world

A generator usually chooses a case before execution. A testing agent chooses
the next action after seeing the current state. This makes it useful for games,
administrative consoles, protocols, and long workflows whose interesting states
require many valid steps.

Separate explorer from oracle. The agent receives a semantic observation and a
set of permitted actions; the world supplies consequences; independently
maintained invariants and comparators decide whether the history is acceptable.
If the agent both acts and declares success, eloquent play-by-play replaces
testing.

NetHack exposes the long-horizon problem. Reaching a late dungeon state may
require navigation, inventory management, combat, prompts, and recovery from
earlier mistakes. A useful testing agent therefore needs reusable skills and
goals such as reaching an uncovered action-state pair, exercising an inventory
transition, or reproducing a recorded prefix and departing from it. A raw
terminal screen is a poor observation; stable entity identities, inventory,
status, available actions, and recent semantic events make the world legible.

Preserve the journey, not the agent's memory of it. Store the initial state,
actions, seeds, world version, observations, and oracle failure. Delete
irrelevant steps while retaining validity. The minimized journey becomes an
ordinary replay that no longer requires the explorer which found it.

## A simulator for machine-written systems

An agent can generate enough code in days for hidden environmental choices to
dominate debugging. Build the controlled world before that volume arrives.

Give the agent explicit boundaries:

1. production logic may access time, randomness, network, storage, and process
   control only through named effects;
2. both production and simulated adapters implement the same contract;
3. every simulation run emits its seed and choice trace;
4. workloads name their state coverage and invariants; and
5. a failing run must replay before repair begins.

Agents can add fault scenarios cheaply because the world supplies deterministic
feedback. Review changes to the simulator, invariants, and fault distribution
separately from production changes: making an adapter friendlier changes the
evidence.

Simulation turns the environment from an excuse into an experimental object.
It can repeat one observed history, search many constructed histories, and let
an adaptive explorer find paths no person thought to write. Its limit is
equally important: every result is conditional on the world model and oracle.

The next part changes the kind of evidence. Tests inspect selected executions.
Verification turns parts of the specification into obligations over every
admitted artifact.

## Notes

[^ch20-chess]: Madan Musuvathi, Shaz Qadeer, and Thomas Ball, “CHESS: A Systematic
    Testing Tool for Concurrent Software,” Microsoft Research Technical Report
    MSR-TR-2007-149,
    <https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/tr-2007-149.pdf>.

[^foundationdb]: FoundationDB, “Simulation and Testing,”
    <https://apple.github.io/foundationdb/testing.html>; Jingyu Zhou et al.,
    “FoundationDB: A Distributed Unbundled Transactional Key Value Store,”
    *SIGMOD 2021*, <https://www.foundationdb.org/files/fdb-paper.pdf>.

[^jepsen]: Jepsen, “Distributed Systems Safety Research,”
    <https://jepsen.io/>; “Research Ethics,”
    <https://jepsen.io/analyses/ethics>.

[^scientist]: Jesse Toth, “Scientist: Measure Twice, Cut Over Once,” GitHub
    Engineering, December 7, 2015,
    <https://github.blog/engineering/scientist/>; GitHub,
    <https://github.com/github/scientist>.
