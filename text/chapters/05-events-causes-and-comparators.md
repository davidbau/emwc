# Chapter 5: Events, Causes, and Comparators

At 03:17 a service writes:

```text
Something went wrong processing request
```

It has a timestamp and severity, but no request, operation, entity, or
outcome. An agent can find the sentence in twelve code paths and invent a
story for each. The decisive facts never reached the log.

Useful traces record facts, causes, and the first disagreement between two
histories.
That sounds simple until we try to name an event. The name commits us to what
we believe happened, not merely what some function intended to do.

## An event states a fact

An event states a fact in the past tense: `payment.authorized` or
`monster.damage_applied`. A command such as `authorize_payment` does not say
anything happened. If a process crashes after logging “updating account,”
the line is not evidence that the update occurred.

The identities of event, entity, operation, and attempt answer different
questions. One payment produces many events. One event may be delivered
twice.

Typed fields preserve facts that prose blurs:
`defender_hp_before: 2, damage: 2, defender_hp_after: 0`. A test can check
that record, and a renderer can turn it into a sentence. The reverse
translation is unreliable.

When we see two records, these identities let us distinguish two operations
from two attempts or one duplicated delivery. Without them, the log has
already thrown the answer away.
If two services emit `order.completed` at different points, shared spelling
has obscured the system. An LLM can manufacture hundreds of event types in
an afternoon. Their catalog must remain small enough to read.

The catalog is part of our theory of the system. It should be possible for a
person to notice that two names make incompatible claims. We have to be able
to read the catalog as a whole.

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

Lamport recorded relationships directly. Event \(a\) happened before \(b\)
when one process performed them in that order, or when a message or chain
connected them.[^lamport] Unconnected events are concurrent. A logical clock
guarantees that \(a \rightarrow b\) implies \(C(a) < C(b)\), but the converse
is false. Sorting timestamps manufactures causality.

Imagine one token passing between two processes. Photograph the sender
before it sends and the receiver after it receives. The composite shows two
tokens. Reverse the timing and it shows none. Chandy and Lamport's snapshot
protocol constructs a cut without effects missing their causes and records
messages in flight.[^snapshot]

Neither photograph is the state the distributed system occupied. A database
dump at 10:00 and queue depth at 10:01 do not automatically make one state
either.

The causal edge is known when it is created and cannot always be inferred
later. Google's Dapper put trace propagation in shared RPC and threading
libraries instead of asking every service to cooperate. Under a thousand
lines of C++ instrumented nearly every production process.[^dapper] The
decisive choice was where propagation lived. If we record the edge at that
shared boundary, each application inherits it without remembering to log.

## The first disagreement

Final states can differ long after the responsible event. A useful diagnostic
names the first different claim. Before one step the executions agree. They
receive the same input and random values. Afterward entity 27 has `hp=11` in
the reference and `hp=12` in the candidate. By the final state, nearly
everything may differ.

In 1998 William McKeeman described differential testing of C compilers:
generate random programs, run several compilers, and treat disagreement as a
candidate bug.[^mckeeman] No compiler knew the right answer. A reducer deleted
statements and simplified constants while preserving the failure. Agreement
was only a provisional oracle because implementations can share a bug. It
still judged behavior without understanding the implementation.

The reducer often turned a large random program into a few-line report. That
small counterexample did more than locate a defect. It made the disagreement
intelligible to the person who had to decide which compiler was wrong.

Comparators work at boundaries both systems share. They align entities by
identity because the third object in one heap may not be third in another.
Normalization is where inconvenient bugs hide. Ignoring timestamps hides an
expiration error. We have to write down what the comparator ignores, because
each normalization changes the claim being tested.

The first observed disagreement may follow the first wrong instruction.
Enriching the trace inside that interval narrows the cause until the inputs
agree and the first computed fact does not. “Set `hp` to zero” reproduces one
result. “Apply rolled damage through the general combat path” describes the
mechanism that generalizes.

This is a much better place to ask an agent for an explanation. We can give
it the last equal state, the first unequal field, and the causes of both. The
question has become narrow enough to answer.

## Watching without changing

A log statement can make a race disappear by taking a lock or giving another
thread time to run. Jim Gray named this the Heisenbug. Of 132 production
software faults, only one failed again on retry.[^gray] Instrumentation is
code, and in a concurrent system a nanosecond changes who wins.

Every finite telemetry pipeline eventually fills. It must then block, drop,
overwrite, or sample.

A trace with a visible hole is incomplete evidence. A trace that hides the
hole is false assurance. The observer needs its own tests because its
failures do not change the program's answer. If the buffer filled, we need
that fact more than another ordinary record.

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
