# Chapter 7: Causality and Consistent Stories

Suppose a customer clicks **Buy**, a front end sends a request to an order
service, and the order service publishes a job for a payment worker. The three
machines record these events:

```text
10:00:00.031  payment worker: charge declined
10:00:00.044  front end: POST /buy
10:00:00.057  order service: payment job published
```

Sorted by time, the decline preceded the click. The worker's clock was ahead,
the front end's behind, or telemetry waited in a buffer. Once work crosses an
RPC, queue, subprocess, or thread-pool boundary, no single clock may explain
the computation. Yet we still need to know which request created a job, which
configuration it saw, and whether a retry followed a timeout.

The cure is to record relationships directly. Time tells us when an observation
was made. Causal structure tells us what could have led to what.

## A partial order is enough

Leslie Lamport gave the basic relation a deliberately ordinary name: *happened
before*.[^ch06-lamport] For events \(a\) and \(b\), write \(a \rightarrow b\) when:

1. both occur in one process and that process performs \(a\) before \(b\);
2. \(a\) sends a message and \(b\) receives that message; or
3. some chain of these relations connects \(a\) to \(b\).

The third rule is transitivity. If a request caused a job and the job caused a
charge, the request happened before the charge even though the front end and
payment worker never communicated directly.

If neither \(a \rightarrow b\) nor \(b \rightarrow a\), the two events are
concurrent. They may occur at different readings of a clock. They may even have
occurred at different apparent times by a large margin. The computation
contains no path by which either could have affected the other.

The relation is a partial order: it leaves event pairs without a causal path
unordered. That absence is not missing timestamp data; the computation
contains no evidence that either event influenced the other.

Programmers often find an unordered history uncomfortable and manufacture a
total order by sorting on timestamp, host name, process ID, or event ID. A total
order is useful when replicas must make the same decision. It is not evidence
that one event caused another. Lamport's logical clock assigns numbers so that

\[
a \rightarrow b \quad\Longrightarrow\quad C(a) < C(b).
\]

The converse is not true. Two unrelated events can receive different logical
times. A tie breaker can extend the partial order to a total order, but the new
ordering between concurrent events is a convention.

This distinction prevents bad diagnoses. If a cache eviction has logical time
41 and a database timeout has logical time 42, we may not conclude that the
eviction caused the timeout. If the timeout carries the eviction event as an
ancestor, we can say it was in the timeout's causal past. We will still need
domain evidence to say how it mattered.

Vector clocks carry more information than a single Lamport counter. Each
participant records what it knows of the others' progress. Comparing the
vectors can distinguish causal precedence from concurrency. That power costs
space and requires a useful definition of participant membership, so vector
clocks are not a field to add casually to every production event. In many
systems, explicit message, parent, and operation identities give the causal
edges we need more directly.[^vector]

Wall clocks remain useful. They let us correlate an execution with a customer
report, a deployment, or a power failure. A monotonic clock on one machine is
usually the right instrument for elapsed time. Synchronized physical clocks
can estimate latency across machines if their uncertainty is bounded. None of
these uses turns a wall-clock sort into proof of causation.

## Record the edges you already know

At every asynchronous boundary, one part of the program knows an edge that may
be impossible to infer later. The producer knows which operation caused it to
enqueue a message. The RPC client knows which request it sent. The executor
knows which callback was submitted. Preserve the relationship at that point.

A minimal causal record needs stable identities:

```text
trace_id       the larger activity being followed
span_id        this unit of work
parent_id      the unit that directly started this one, when there is one
event_id       this particular occurrence
operation_id   the logical operation across retries
attempt_id     this physical attempt
local_seq      order within one reliable event source
```

These fields answer different questions. A trace groups a distributed
activity. A parent edge describes control flow. An operation survives a retry;
an attempt does not. A local sequence establishes order without trusting a
wall clock. An event ID lets a collector recognize duplicate delivery.

For an RPC, record client send, server receive, server send, and client receive
under the same call identity. For a queue, record publish, broker acceptance
when observable, delivery, acknowledgement, rejection, and redelivery. Do not
reuse one event identity for these distinct occurrences. For a process launch,
connect the launch request to the child's start record and record the artifact
identity and arguments from Chapter 4.

A parent-child tree is not always the right shape. A batch job may combine one
hundred messages. A message may be derived from two upstream records. A fan-out
creates many children; a fan-in joins several branches. Forcing these histories
into a single-parent tree discards influences or invents a privileged parent.
Use causal links to represent the other contributing contexts. Modern tracing
systems support this distinction, although their visual interfaces sometimes
still prefer trees.[^otel-messaging]

Retries deserve special care. Consider a payment request that times out and is
retried:

```text
operation p-73
  attempt p-73/1  remote outcome unknown
  attempt p-73/2  succeeded
```

If the operation and attempt identities are collapsed, two attempts look like
two purchases or one request delivered twice. If the timeout is recorded as a
failure rather than an unknown remote outcome, the history asserts more than
the caller observed. A useful trace preserves uncertainty instead of repairing
the story after the fact.

## A consistent global state

Sometimes a trace of one request is not enough. We want to know whether a
distributed computation has terminated, whether a deadlock exists, whether
work is stranded in a channel, or whether a checkpoint contains a complete
state. No process can simply read the whole system at one instant. There may be
no shared clock, and stopping every participant may be impossible.

K. Mani Chandy and Lamport turned this into a precise problem in 1985.[^snapshot]
A global state consists not only of every process's local state, but also of the
state of the communication channels: the messages that have been sent but not
yet received.

That last part is easy to omit. Imagine one token circulating between two
processes. Photograph the sender before it sends and the receiver after it
receives, and the composite picture contains two tokens. Reverse the unlucky
timing and it contains none. Neither picture is a reachable state of a system
that conserves one token.

A consistent cut through the event history never includes an effect without
its cause. If the cut includes receipt of a message, it must include its send.
It may include a send without the receive; then the message belongs to the
recorded channel state, in transit.

The Chandy–Lamport algorithm constructs such a snapshot while the application
keeps running. An initiator records its local state and sends a marker on its
outgoing channels. When a process first receives a marker, it records its local
state and sends markers onward. It records messages arriving on the other
incoming channels until their markers arrive; those messages are the channel
state across the cut.

The original presentation assumes error-free FIFO channels and finite message
delay.[^snapshot] Real systems may not provide those conditions. The lesson is
not to paste the marker algorithm onto any queue. The lesson is that a global
observation needs a protocol and a stated system model. If a channel can
reorder, duplicate, or lose messages, the snapshot mechanism must account for
those behaviors with sequence numbers, acknowledgements, durable positions, or
a different algorithm.

The snapshot protocol specifies exactly which composite histories can
represent a consistent global state. The same discipline applies to an incident
bundle assembled for an engineer or an LLM agent. A database dump from 10:00,
a queue depth from 10:01, and a service log from 10:02 do not automatically
describe one possible system state. Before drawing an invariant across them,
ask what connects their cuts through the computation.

## Dapper: causality as shared infrastructure

The Dapper tracing system at Google shows how these ideas become ordinary
engineering practice at large scale.[^dapper] A single web search could involve
thousands of machines and many services owned by different teams. An engineer
looking at overall latency might not even know every service that participated,
much less understand its internals.

Dapper represented an activity as a tree of spans connected by parent IDs and
a shared 64-bit trace ID. One span usually represented one RPC and contained
the client-send, server-receive, server-send, and client-receive annotations;
thus the common span itself contained records from two machines. Applications
could add bounded text or key-value annotations, but could not crowd the four
structural facts out of the record.[^dapper]

Its decisive engineering choice was where context propagation lived. Google
put it in a small set of common RPC, threading, and control-flow libraries. An
RPC transmitted the trace and span IDs. The callback library captured the
creator's thread-local trace context and restored it on whichever worker later
ran the callback.

This placement made tracing close to transparent. In 2010 the runtime
instrumentation was under 1,000 lines of C++ and 800 lines of Java, plus about
500 lines for annotations. Google estimated that nearly every production
process could be traced; only 40 C++ and 33 Java applications, among thousands,
needed manual propagation. A daemon installed in the standard server image
pulled local span logs into regional Bigtable repositories, where one row held
one trace and columns held its spans.[^dapper]

Dapper also had to stay on. Tracing every web-search request increased mean
latency by 16.3 percent in the paper's experiment; sampling one request in
1,024 put latency and throughput changes inside measurement error. A complete
sampled trace was kept or dropped by hashing its trace ID. Each stored span
averaged 426 bytes, and collection consumed less than 0.01 percent of Google's
production network traffic. Dapper recorded RPC method names but no payloads;
application owners had to opt in to any sensitive annotation.[^dapper]

The resulting graph supported questions that clocks and per-process logs could
not. A critical-path analyzer for Universal Search showed that momentary
network degradation appeared on the critical path of most slow traces and
exposed expensive interactions between services owned by different teams.
Dapper also inferred live service dependencies and traced application-level
causes of inter-cluster traffic. Its clock-skew correction relied on the causal
facts already present: client send precedes server receive; server send precedes
client receive.[^dapper]

The modern W3C Trace Context standard generalizes one part of this practice for
HTTP. Its `traceparent` field carries a trace ID, parent ID, and flags;
`tracestate` carries vendor-specific state under interoperability and size
rules.[^trace-context] OpenTelemetry supplies APIs and conventions that carry
context across processes and associate traces, logs, and metrics.[^otel-context]
These standards remove needless disagreement about the envelope. They do not
choose the domain events, repair a missing queue boundary, or decide which
causal links matter to your invariant.

## Build a causal observation contract

Tracing installed without a question becomes another high-volume data source.
Start from the claims the project must be able to investigate. For example:

- every completed payment attempt descends from one authenticated request;
- no attempt uses configuration older than the operation that created it;
- every delivered job corresponds to a recorded publication or an explicit
  administrative injection;
- an operation that reports success has a causal path to a durable commit;
- a release job builds only artifacts descended from its reviewed source and
  dependency manifest.

Then decide which boundaries must preserve context for those queries. HTTP
middleware may cover synchronous calls but miss scheduled work. Thread-local
context may cross ordinary callbacks but disappear in a custom executor. A
queue library may propagate one parent when a consumer actually combines a
batch. List the gaps as unsupported evidence, not as minor instrumentation
bugs.

Test propagation like any other contract. In an integration test, send a known
trace context through every supported transport and assert that the receiver
records the expected relationship. Exercise retries, cancellation, timeout,
fan-out, fan-in, batching, dead-letter queues, and service restarts. Have the
collector detect receives with no matching send and unexpected new roots inside
a traced operation. A trace continuity metric can expose new uninstrumented
libraries, though the metric itself needs a denominator defined independently
of the trace system.

Keep local sequence numbers where one source can assign them cheaply. Preserve
raw event identities through collection and transformation. Record telemetry
drops and sampling decisions. A missing span must remain distinguishable from a
span that never occurred.

The platform team should own propagation libraries, wire formats, and
collectors; domain teams own span and event meanings; security owners decide
what crosses a trust boundary. When retrofitting a system, begin at a valuable
entry point, instrument its common transports, measure continuity, and bridge
legacy correlation IDs. Do not claim end-to-end causality beyond the measured
path.

## Give the agent the graph

An LLM can compose a fluent but unsupported story from adjacent timestamps.
Give it structure, not merely more log text.

Instead, retrieve the causal neighborhood of the failure:

```text
target event
  direct predecessors
  operation and all attempts
  messages sent and received
  configuration and artifact ancestors
  linked fan-in contexts
  known gaps and sampled branches
```

Ask graph questions before interpretive ones. Which event enabled this work?
Which outgoing message has no observed receiver? Which receive has no recorded
send? Where did the operation fork? Did the successful attempt descend from
the configuration change? Only after the evidence establishes the history
should the model explain why that history produced the result.

A coding agent can add propagation wrappers, schema bindings, and causal
queries. Boundary tests, a project-owned event catalog, and independent trace
queries keep its convention from becoming self-certifying.

The payoff is not a prettier waterfall diagram. It is a history whose claims
survive scrutiny. Once two implementations can emit histories with stable
identities and causal edges, the comparison can stop asking, “Why did these
executions end differently?” and ask, “What is the first event at which their
causal stories disagree?”

Chapter 8 develops the comparator that locates that first causal disagreement.

## Notes

[^ch06-lamport]: Leslie Lamport, [“Time, Clocks, and the Ordering of Events in a Distributed System”](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/), *Communications of the ACM* 21, no. 7 (1978), 558–565. Lamport's retrospective note on that page is also unusually helpful about causality, total order, and the paper's state-machine argument.

[^vector]: Colin J. Fidge, [“Timestamps in Message-Passing Systems That Preserve the Partial Ordering”](https://fileadmin.cs.lth.se/cs/Personal/Amr_Ergawy/dist-algos-papers/4.pdf), *Proceedings of the 11th Australian Computer Science Conference* (1988), 56–66. Friedemann Mattern developed the same central idea independently.

[^snapshot]: K. Mani Chandy and Leslie Lamport, [“Distributed Snapshots: Determining Global States of Distributed Systems”](https://lamport.azurewebsites.net/pubs/chandy.pdf), *ACM Transactions on Computer Systems* 3, no. 1 (1985), 63–75.

[^dapper]: Benjamin H. Sigelman et al., [“Dapper, a Large-Scale Distributed Systems Tracing Infrastructure”](https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/), Google Technical Report dapper-2010-1 (2010).

[^trace-context]: W3C, [*Trace Context*](https://www.w3.org/TR/trace-context/), Recommendation.

[^otel-context]: OpenTelemetry, [“Context propagation”](https://opentelemetry.io/docs/concepts/context-propagation/).

[^otel-messaging]: OpenTelemetry, [“Semantic conventions for messaging spans”](https://opentelemetry.io/docs/specs/semconv/messaging/messaging-spans/). Messaging traces use span links for relationships that do not fit ordinary parent-child nesting, including batch and asynchronous processing patterns.
