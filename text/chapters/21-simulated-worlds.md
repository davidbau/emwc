# Chapter 21: Simulated Worlds

A distributed service is partly a program and partly a weather system. Packets
arrive late, clocks move, disks fill, processes pause, leaders disappear, and
two operations reach shared state in an inconvenient order. Running more tests
against a quiet cluster exercises the program under one particularly pleasant
climate.

A simulation turns the weather into input.

The aim is not a small fake that returns canned answers. It is a controlled
implementation of the environment's contract: time, communication, storage,
scheduling, failure, and recovery. Production code runs inside that world. A
seed selects choices; a trace records them; the same world can be reconstructed
after a failure.

A deterministic simulator can turn a rare production failure into a replayable
test and exercise years of scheduled faults in hours. It is also a second
implementation of the environment and may omit behavior on which production
code depends.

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

A virtual network should be able to deliver, delay, duplicate, reorder, corrupt
where the real channel permits corruption, and drop messages. It should model
connection establishment and closure rather than treating a call as an
instantaneous function result. Partitions are changing connectivity relations,
not a Boolean `networkDown` flag.

A virtual store should distinguish a write returned to the caller from data
made durable. It can fail particular operations, reorder permitted writes,
truncate data, exhaust capacity, and restart from the durable prefix. The model
must follow the actual storage contract. Simulating disks as reliable maps
proves that code works with reliable maps.

Process control should pause, crash, restart, and replace nodes. Resource limits
can deny allocation or file descriptors. External services can return valid
errors, malformed responses, stale data, or delayed success. Each fault needs a
named injection point and a replayable choice.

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

The simulator can generate failures aggressively because repair is cheap. Kill
a process between every pair of storage operations. Delay the acknowledgment
that normally wins a race. Fill the disk during recovery. Compress a year of
lease renewals into seconds of execution. Rare in production does not mean low
value in test.

## Schedules are an input space

Shared-memory concurrency produces a similar world inside one process. Stress
testing hopes the operating-system scheduler eventually selects an unlucky
interleaving. CHESS replaced hope with a controlled scheduler. It repeatedly
ran a scenario, recorded scheduling choices, replayed prefixes, and explored
alternative enabled tasks. To contain the state explosion, it prioritized
schedules with few preemptions.[^ch20-chess]

The bound is an explicit compromise. “All schedules up to two preemptions” is a
reproducible claim. “We stressed it overnight” is a duration. Systematic search
also returns the precise schedule as a counterexample.

A single-threaded event simulator gets determinism by serializing events. That
does not test weak memory, data races, true parallel execution, or bugs in
thread-safe libraries. Use a scheduler tool or real multithreaded stress tests
for those claims. The simulated and physical regimes cover different state
spaces.

## FoundationDB: design for the test world

FoundationDB built deterministic simulation before building the database. The
same production logic can run as many simulated processes inside one physical
process, over virtual networks, disks, time, and failures. Random choices come
from a seeded source, so a failed run can be repeated. Workloads check database
properties while the simulation injects unusually frequent combinations of
machine, network, disk, and request-level faults.[^foundationdb]

This was an architectural constraint, not a test wrapper added later. Blocking
calls, uncontrolled threads, hidden randomness, and direct operating-system
effects would break the model. The cost was paid throughout the codebase in
exchange for fast exploration and diagnosis.

FoundationDB's own documentation pairs simulation with live performance and
hardware-based failure testing. The single-threaded simulator does not exercise
actual multithreaded behavior. Third-party components and physical devices may
have behavior the model lacks. This admission makes the simulation claim
stronger, not weaker: its boundary is known.

## Test the world itself

A simulator can make a broken system look perfect by omitting the failure that
breaks it. Maintain it as production infrastructure.

Run adapter conformance tests against both simulated and real implementations.
Capture real traces and ask whether the simulator can reproduce their allowed
orders and errors. Fault the simulator: confirm that disk failure really
prevents durability, a partition really blocks the selected links, and a crash
discards volatile state. Version the world with the system.

Then test outside. Jepsen-style campaigns operate real dedicated clusters,
drive concurrent histories, introduce faults through a separate nemesis, and
check outcomes against consistency models.[^jepsen] Hardware labs expose
filesystem, kernel, firmware, timing, and deployment facts no in-process model
contains. Production canaries reveal scale and workload assumptions. Findings
from each regime should become new simulator cases where the abstraction can
faithfully represent them.

## A simulator for machine-written systems

Without an LLM, a team might take years to accumulate enough code for hidden
environmental choices to dominate debugging. An agent can reach that condition
in days. Building a controlled world early keeps generated volume from turning
every failure into an unreproducible integration mystery.

Give the agent explicit boundaries:

1. production logic may access time, randomness, network, storage, and process
   control only through named effects;
2. both production and simulated adapters implement the same contract;
3. every simulation run emits its seed and choice trace;
4. workloads name their state coverage and invariants; and
5. a failing run must replay before repair begins.

Agents are effective at adding fault scenarios and workload actors because the
world supplies deterministic feedback. They are also tempted to repair a test
by making the simulated adapter friendlier. Review changes to the simulator,
invariants, and fault distribution separately from production changes. A patch
that narrows the world is a change to evidence.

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
