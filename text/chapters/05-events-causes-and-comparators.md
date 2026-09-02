# Chapter 5: Events, Causes, and Comparators

At 03:17 a service writes:

```text
Something went wrong processing request
```

There is a timestamp and a severity, but no request identity, no operation,
no entity, no outcome. An agent can find the sentence in twelve code paths
and invent a plausible story for each. The decisive facts were discarded
before the first byte reached the log.

Observability, once we have decided what deserves a name, has three parts:
record events as facts, record what caused what, and compare two histories
to find where they first disagree.

## An event states a fact

Name events in the past tense: `payment.authorized`, `ledger.entry_posted`,
`monster.damage_applied`. Each name makes a claim that can be true or false.
`authorize_payment` is a command; it does not say whether anything happened.
`processing_payment` is an activity without a result. The distinction
prevents a common diagnostic error: a service logs “updating account” just
before a database call, the process crashes, and someone later reads the
line as evidence the update occurred.

An event needs an identity of its own, the identity of the entity it is
about, the identity of the operation it belongs to and of this attempt at
that operation, and a typed outcome with a reason code. One payment produces
many events; one event may be delivered twice; one operation may be
attempted three times. Without these distinctions, “I saw two events” cannot
be resolved into one occurrence delivered twice, two attempts at one
operation, or two operations. Fields with units beat prose. A record that
says `defender_hp_before: 2, damage: 2, defender_hp_after: 0` can be checked
by a test and compared by a comparator. A renderer can turn it into a
sentence for a person. The reverse translation is not reliable.

Choosing event names forces a team to decide what the system does. If two
services both emit `order.completed` and mean different points in the
process, shared spelling has made the system less observable, not more. An
LLM can manufacture hundreds of subtly different event types in an
afternoon. Keep the catalog small enough to read, and reject unknown names in
CI.

## A partial order is enough

Three machines record a purchase:

```text
10:00:00.031  payment worker: charge declined
10:00:00.044  front end: POST /buy
10:00:00.057  order service: payment job published
```

Sorted by time, the decline preceded the click. One clock was ahead, or
telemetry sat in a buffer. Once work crosses a queue or a thread pool, no
single clock explains the computation.

Lamport's answer was to record relationships directly. Event \(a\) happened
before \(b\) if they occur in one process in that order, if \(a\) sends a
message that \(b\) receives, or if a chain of such steps connects
them.[^lamport] Events connected by no chain are concurrent, and their
timestamps say nothing about which affected the other. The relation is a
partial order, and the temptation to complete it by sorting on timestamp
manufactures causality that the computation does not contain. A logical
clock assigns numbers so that \(a \rightarrow b\) implies \(C(a) < C(b)\).
The converse is false, and diagnoses that forget this are wrong.

The same idea says what a consistent picture of a whole system is. Imagine
one token passing between two processes. Photograph the sender before it
sends and the receiver after it receives, and the composite shows two
tokens; reverse the timing and it shows none. Neither is a state the system
ever occupied. Chandy and Lamport's snapshot protocol constructs a cut that
never includes an effect without its cause, and records messages in flight
as part of the state.[^snapshot] A database dump from 10:00 and a queue
depth from 10:01 are not automatically one state either.

In practice, the causal edge is known at the moment it is created. The
producer knows which operation caused it to enqueue. The RPC client knows
which request it sent. Record the edge there, because it cannot be inferred
later. Google's Dapper made this ordinary by putting trace propagation in a
handful of shared RPC and threading libraries rather than asking every
service to cooperate. Under a thousand lines of C++ instrumented nearly every
production process, at a sampling rate of one request in 1,024 that kept the
overhead inside measurement error.[^dapper] The decisive engineering
decision was where the propagation lived.

## The first disagreement

With events and edges in hand, we can compare two executions. A regression
test says that runs of 700,000 and 703,000 events produced different final
states. That is evidence of a bug and poor directions to it. By the end
nearly everything differs. The useful diagnostic is the earliest point at
which the two executions make a different claim: at step 913 they agree on
every observed fact; during step 914 they receive the same input and random
values; afterward entity 27 has `hp=11` in the reference and `hp=12` in the
candidate.

This idea is older than it looks. In 1998 William McKeeman described
differential testing of C compilers at Digital: generate random programs,
run several compilers on each, and treat disagreement as a candidate
bug.[^mckeeman] No compiler had to know the right answer. Agreement was a
provisional oracle. A reducer then tried twenty-three transformations,
deleting statements and simplifying constants, keeping each change that
preserved the failure, and spent ten thousand compilations to turn a
600-line program into a few-line report. The system found new compiler bugs
daily. Disagreement proves only that the systems are not equivalent under
the comparator. Two implementations can share a bug, and a reference has a
status rather than an aura. But it judges behavior without requiring the
judge to understand the implementation, which is exactly what a project full
of generated code needs.

Building the comparator means choosing where to compare and what counts as
the same. Compare at boundaries both systems share: after each input, at
each transaction commit, after each simulation tick. Align entities by
stable identity, never by position, because the third object in one heap
need not be the third in another. Then normalize only what the project has
declared irrelevant, and write down each such declaration. Normalization is
where inconvenient bugs go to hide. If timestamps are ignored, a one-day
expiration error becomes invisible. If lists are sorted, an ordering
guarantee disappears. If floats get a wide tolerance, drift is accepted.

The first observed disagreement is not necessarily the first wrong
instruction. A wrong cached value can sit unobserved for twenty steps. Treat
it as a narrowing, then enrich the trace inside the interval: compare the
inputs to the transition, then the intermediate events, then the outputs,
until the causal inputs agree and the first computed fact does not. That is
a controlled refinement of observation, not a request to log everything.
Give an agent the last equal checkpoint, the differing field, and the causal
predecessors, and ask it to explain the reference transition and the
candidate transition separately before it proposes a change. “Set `hp` to
zero” reproduces one result. “Apply rolled damage through the general combat
path” describes the mechanism that generalizes.

## Watching without changing

Add one log statement to a race and the race disappears. The statement takes
a lock, allocates, and gives another thread time to run. Jim Gray named this
the Heisenbug in a 1985 Tandem report and found that of 132 production
software faults, only one failed again on retry.[^gray] There is no quantum
mystery. Instrumentation is code, and in a concurrent system a nanosecond
changes who wins.

We cannot fix this by refusing to observe. We can bound the observer. Every
finite pipeline eventually meets a rate it cannot sustain, and then it must
block the producer, drop the newest record, overwrite the oldest, or sample.
There is no neutral choice, so make it explicitly per class of evidence, and
above all count the loss. A trace with a hole is incomplete evidence. A trace
that hides the hole is false assurance, and an agent reading it will
confidently report that no receive occurred when the record was simply
dropped. Application correctness must never depend on telemetry succeeding,
and the instrumentation deserves its own tests, because its failures do not
change the program's answer and so escape every other test.

## Source notes

[^lamport]: Leslie Lamport, [“Time, Clocks, and the Ordering of Events in a
    Distributed
    System”](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/),
    *Communications of the ACM* 21(7), 1978.

[^snapshot]: K. Mani Chandy and Leslie Lamport, [“Distributed Snapshots:
    Determining Global States of Distributed
    Systems”](https://lamport.azurewebsites.net/pubs/chandy.pdf), *ACM
    Transactions on Computer Systems* 3(1), 1985.

[^dapper]: Benjamin H. Sigelman et al., [“Dapper, a Large-Scale Distributed
    Systems Tracing
    Infrastructure”](https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/),
    Google Technical Report, 2010.

[^mckeeman]: William M. McKeeman, [“Differential Testing for
    Software”](https://www.cs.tufts.edu/comp/150FP/archive/bill-mckeeman/DifferentailTesting.pdf),
    *Digital Technical Journal* 10(1), 1998.

[^gray]: Jim Gray, [“Why Do Computers Stop and What Can Be Done About
    It?”](https://www.andrew.cmu.edu/course/15-440-sp15/assets/READINGS/gray1985.pdf),
    Tandem Technical Report 85.7, 1985.
