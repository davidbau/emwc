# Chapter 21: Simulated Worlds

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

Simulation explores worlds we can describe. The next chapter starts from worlds
that actually occurred: production traffic, contest sessions, incident traces,
and user actions. We will replay them, then mutate them without discarding their
real structure.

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
