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

Time can now accelerate, stop at a boundary, or order simultaneous events.
A library that reads the operating-system clock exposes an unrecorded input.
A virtual network delays, duplicates, reorders, and drops. A virtual disk
distinguishes a returned write from a durable one and can restart from the
durable prefix. Workload actors inhabit this world, while invariants check
the result after each event.

Once we make these effects explicit, failure stops being a surprise we hope
to encounter. It becomes another input we can choose, save, and replay. The
production and simulated worlds can then meet at the same effect boundaries.

## Schedules are an input space

Concurrency has the same input space inside one process. Microsoft's CHESS
interposed on synchronization APIs, ran one enabled thread at a time, and
replayed prefixes while changing the next choice.[^chess]

A test had hung once in months of nightly stress. CHESS found its deadlock
after 6,737 schedules and twenty seconds. One worker registered for a task,
another began cancellation, and the first consumed work that cancellation
assumed would remain.

The saved schedule replayed the failure immediately. “All schedules up to
two preemptions” is a claim. “We stressed it overnight” is a duration.

CHESS found 25 new bugs in the reported applications. Months of ordinary
stress testing had missed 21 of them. The difference was control of the
schedule, not simply more execution.

## Design for the test world

FoundationDB built its simulator before its database.[^fdb] The Flow runtime
runs an entire cluster with production database logic in one thread. Network,
disk, time, and process failure are virtual. Every choice comes from a seed.

One workload stores keys in a ring, changes a key and its successor, and
checks the invariant around the ring. One fault, called swizzle-clog,
disables selected network links and restores them in another order. These
small programs produce histories a quiet cluster will almost never show us.
Virtual time and frequent failures have made roughly a trillion CPU-hours of
simulated testing possible.

Simulation constrained the architecture. Blocking calls, uncontrolled
threads, hidden randomness, and direct operating-system effects would break
replay. When faults exposed two ZooKeeper defects, the team replaced it with
their own Paxos implementation and tested it against the same histories.

The single-threaded world cannot test physical parallelism or omitted
causes. Jepsen instead runs clients against a real cluster while another
process cuts links and pauses nodes.[^jepsen] It records each operation and
checks the history against the stated consistency model. Real failures can
then improve the simulator.

## Import a world by recording it

Replay corpora preserve disorderly user histories. Shadow execution imports
current production inputs without giving the candidate authority over the
result.

GitHub used its Scientist library while replacing merge code. It ran old and
new paths, returned only the old result, and compared outcomes and timing.
Four days found two serious defects in the old code and three performance
problems in the new. Tens of millions of trials preceded the switch.[^scientist]
A shadow still needs redirected effects so it cannot charge a card or acquire
a lease.

This arrangement lets us learn from production inputs without letting the
candidate decide production outcomes. The old path remains authoritative
until the evidence supports a change. Shadowing separates exploration from
authority.

## Put an explorer inside the world

A generator chooses before execution. A testing agent can act after seeing
state, which helps when an interesting state takes many valid steps. Reaching
a late NetHack dungeon requires navigation, inventory, and combat.

The explorer and oracle have different jobs. An agent chooses actions from a
semantic observation. Independent invariants and comparators judge the
history. A failure survives as its initial state, actions, seed, and failing
observation, reduced to an ordinary replay.

In NetHack, an explorer may take many sensible turns to reach the interesting
room. Once it finds a failure, we should no longer need that explorer to see
it again. Every result of a simulation is conditional on the world model and the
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
