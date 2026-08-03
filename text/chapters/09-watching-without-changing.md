# Chapter 9: Watching Without Changing

Add one log statement to a race and the race disappears.

The statement takes a lock in the logging library, allocates memory, fills a
buffer, or gives another thread time to run. The program that failed and the
program that explained the failure are no longer the same experiment.

Jim Gray's 1985 Tandem report made *Heisenbug* part of the systems vocabulary.
The paper was not chiefly about debugging: it asked why a commercial
fault-tolerant computer stopped and how it could recover. Gray called a
repeatable fault a *Bohrbug*. The faults left after reviews, testing, and long
production use were more often races, exhausted resources, lost interrupts,
and other rare conjunctions. Resetting the process and retrying changed enough
state that many disappeared; a debugger could do the same accidentally.[^gray]

Gray checked the claim against spooler logs from several dozen Tandem systems.
When a fail-fast spooler process stopped, its paired process retried the work.
Only one of 132 observed software faults failed again and qualified as a
Bohrbug. This was evidence for recovery by retry, not a prevalence estimate for
all software: the sample contained mature production code and faults detected
by that particular process-pair design.[^gray]

There is no quantum mystery here. Instrumentation is code. It executes on a
processor, occupies cache, allocates memory, writes bytes, competes for locks,
and sometimes sends network traffic. In a concurrent system, a nanosecond of
extra work can change which operation wins. In a real-time system, it can turn
a met deadline into a missed one. In a memory-sensitive system, the observation
buffer can cause the pressure we later blame on the application.

We cannot solve this by refusing to observe the system. Without evidence, the
rare failure remains a story. We need an observation design whose effects,
losses, and blind spots are bounded and visible.

## The probe is part of the experiment

Let an execution depend on program \(P\), acknowledged input \(I\), and hidden
choices \(H\). Earlier we described the observation \(O\) as a projection of
that execution. A real probe changes the program too:

\[
E' = (P + Q)(I, H'),
\]

where \(Q\) is the instrumentation. The new hidden choices \(H'\) may include a
different schedule caused by the probe itself.

The effect is easiest to see in a data race, but timing is only one route. A
probe can:

- serialize threads through a shared logger or atomic counter;
- change cache occupancy and memory layout;
- allocate, trigger garbage collection, or exhaust a pool;
- add disk and network contention;
- evaluate an expression with side effects;
- retain an object that would otherwise be freed;
- catch, suppress, or introduce an exception;
- expose secrets to a collector or a broader group of operators;
- turn a bounded operation into one that waits for telemetry.

“Logging is asynchronous” does not dispose of these effects. Enqueuing still
has a cost. The queue still fills. An exporter still consumes resources. At
shutdown or crash, buffered records may never leave the process.

The first rule is simple: application correctness must not depend on successful
telemetry. A payment must not commit because a tracing backend accepted a span,
and it must not fail merely because the backend is unavailable. Audit records
may legitimately be part of a business transaction, but then they are product
state with a durability contract, not best-effort observability.

## Decide what happens when the buffer fills

Every finite observation pipeline eventually meets an input rate it cannot
keep up with. At that point it must do one of a small number of things:

```text
block the producer
drop the new record
overwrite an old record
sample before recording
spill to another bounded store
fail the operation or process
```

There is no neutral choice. Blocking preserves the record while perturbing
latency and possibly creating deadlock. Dropping the newest event preserves the
lead-up to overload but may lose the failure. Overwriting the oldest preserves
recent aftermath but can erase its causes. Sampling reduces normal volume but
may omit the only rare execution we care about. Spilling moves the limit and
adds another failure mode.

The Linux kernel tracing ring buffer makes the choice explicit. It keeps a
separate page ring per CPU so ordinary writers do not contend across CPUs. An
interrupt may preempt a writer on the same CPU, but nested writers finish in
stack order—the interrupt's record commits before the interrupted writer
continues. A reader swaps a private page with a page in the ring. In
producer/consumer mode, a full buffer refuses new writes and loses recent
events; in overwrite mode, the writer advances the head and loses the oldest
events.[^ring] Lock freedom removes one source of perturbation. It does not
remove the capacity decision.

Choose this policy separately for classes of evidence. A short flight recorder
may overwrite old detail continuously and freeze when a trigger fires. A count
of dropped requests may be retained even when individual request records are
sampled. A compliance event may use a durable path and reject the business
operation if durability cannot be established. Write these consequences into
the observation contract.

Above all, count loss. Record queue capacity, high-water mark, dropped records,
export failures, retry exhaustion, last successful export, and collector lag on
an independent low-volume path. OpenTelemetry data models include dropped
attribute, event, and link counts for this reason.[^otel-drops] A trace with a
hole is incomplete evidence. A trace that hides the hole is false assurance.

## Sampling is a measurement design

Sampling is a rule about which claims the retained evidence can support, not
merely a storage setting.

A probability sample chosen at the root can estimate ordinary distributions if
the selection probability is known and the sample is representative. A
parent-based decision keeps a distributed trace coherent by propagating the
choice to descendants. OpenTelemetry separates recording from exporting and
specifies how sampling decisions travel in span context.[^otel-sampling]

But root sampling cannot know whether a request will later fail or become slow.
Tail sampling can keep traces based on their outcome, at the cost of buffering
enough of the trace until the decision can be made. Rule-based sampling can
retain all errors and a fraction of successes. Adaptive sampling can protect a
system during load, but then the rate of missing evidence is correlated with
the overload being investigated.

Preserve where the decision was made, the policy version and inclusion
probability, whether descendants followed it, and whether later limits dropped
part of a selected trace. State which classes bypass sampling.

Do not use a sampled trace population to state a rate unless its selection
process supports that calculation. “Seventy percent of retained traces failed”
may mean the tail sampler was configured to retain failures.

In deterministic tests, record every semantic event needed by the oracle. In
production, keep an inexpensive spine—outcome, causal identities, artifact
version, and loss counters—and enable detail selectively.

## Cardinality is a resource bound

A metric with labels is a family of time series. If `endpoint` has twenty
values and `status` has five, the combination may be manageable. Add `user_id`,
`request_id`, or an exception message and the number of series becomes
unbounded. Prometheus explicitly warns that every unique label combination
creates a new series and advises against high-cardinality values such as user
IDs and email addresses.[^prometheus]

Put bounded dimensions in metrics, per-operation identities in indexed events
and traces, and bulk payloads in a store with retention and access rules.

Review a telemetry schema with approximate arithmetic:

```text
events/operation × operations/second × bytes/event × retention
metric names × product of label cardinalities × replicas
selected traces/second × average spans/trace × bytes/span
```

This estimate reveals whether a field turns ten thousand series into ten
billion. Budget CPU, allocation, wire bytes, storage, and query fan-out, then
test peak and failure load.

## Dynamic instrumentation and the DTrace case

Permanent detailed probes are not the only design. DTrace, developed at Sun for
Solaris, named a probe by provider, module, function, and event. Its function
boundary provider could instrument entry and return for more than 25,000 kernel
functions on even a small system, but patched in those probes only when enabled.
Predicates and actions ran in the safe D language inside the kernel; per-CPU
buffers, associative-array aggregations, and speculative records reduced the
data sent to user space.[^dtrace]

The original paper follows an investigation on a 10-CPU Sun Ray server used by
about 170 people. A four-line aggregation attributed excessive cross-CPU calls
to the X servers. Successive probes connected them to thousands of `munmap`
calls, then pixmap allocation, then six instances of a desktop stock-ticker
applet that created and destroyed an X graphics context every ten milliseconds.
Stopping those six processes cut cross-CPU calls by 64 percent and system CPU
time by 27 percent. The applets themselves appeared cheap in a process monitor;
their work occurred in the X server and kernel.[^dtrace]

The case separates available probe points from continuous collection. A bounded
query such as “count calls by stack” aggregates near the source instead of
shipping every call to a database.

Dynamic probes still have an enabled cost. Some questions are too expensive.
Production safety requires limits on memory, execution, recursion, destructive
actions, and data access. A tool powerful enough to inspect arbitrary state is
also powerful enough to disclose arbitrary state.

Use three observation levels:

1. **Always-on evidence.** Small semantic events, health and loss counters,
   causal context, artifact identity, and a bounded flight recorder.
2. **Triggered detail.** Higher-frequency events or dynamic probes enabled for
   a service, operation class, or short interval under a budget.
3. **Laboratory instrumentation.** Exhaustive state dumps, schedule control,
   assertions, sanitizers, and profilers in a reproducible environment.

The levels should share event meanings where they overlap. Otherwise the
laboratory proves facts about an observation scheme that production does not
use.

## Privacy and security are semantic limits

Request bodies, prompts, source snippets, keys, and exception messages can
contain credentials, personal information, or customer code. Trace context can
itself correlate activity.

The W3C Trace Context recommendation treats this as part of the protocol. It
forbids personally identifiable information in `tracestate`, warns that trace
identities enable correlation, and recommends explicit trust boundaries and
defensive parsing of incoming headers.[^trace-privacy] A caller controls bytes
that enter many tracing systems; an attacker may use them for information
exposure, injection, storage amplification, or denial of service.

Classify fields in the schema and state which process, tenant, region, or company
boundaries they may cross. Opaque IDs can still identify people. Redact before
the trust boundary and test the redactor adversarially.

An LLM agent creates an additional consumer. Sending a trace to a model may
move data into a different retention, access, or contractual regime. Retrieval
tools should enforce field-level policy before context assembly, not rely on a
prompt telling the model to ignore a secret it has already received.

## Test the observer

Instrumentation usually escapes ordinary tests because its failures do not
change the application's result. That is exactly why it needs direct tests.

Build a synthetic execution with a known event graph. Check fields and links;
fill the buffer; kill a process without flushing; disconnect and slow the
collector; send an oversized attribute, malformed trace header, and unbounded
label. The application must remain within its own resource limits.

Compare instrumented and uninstrumented builds under one controlled workload,
reporting CPU, allocation, throughput, and latency distributions. For a race,
vary instrumentation under schedule control; changed failure frequency is
evidence about the experiment.

Plant sentinel events end to end. A collector that reports itself healthy but
silently loses one tenant, schema version, or service is not healthy. Reconcile
counts at boundaries: emitted, accepted, exported, ingested, indexed, and
expired. The counters should be cheap and should not all depend on the component
they are auditing.

## Do not let the agent log its way out

An agent can turn successive hypotheses into object dumps on hot paths,
request IDs in metrics, and a race hidden by logging overhead.

Give it a schema and budget. For each probe require the question, rate, privacy
class, overload behavior, and removal or promotion plan. Expire temporary
probes.

When the agent uses the evidence, include loss and sampling metadata in its
context. “No matching receive was observed” has three possible meanings: no
receive occurred, the receive was outside the observation contract, or its
record was lost. The agent must not collapse them.

Observability is complete only when we understand the observer well enough to
say what its records prove. That closes the first technical loop of the book.
We can reproduce an execution, preserve meaningful events, reconstruct their
causal relationships, localize divergence, and qualify the measurement itself.

The next problem is deciding what all this evidence should be evidence *of*.
For that we need specification: a compact language for the distinctions we
intend the system to preserve.

## Notes

[^gray]: Jim Gray, [“Why Do Computers Stop and What Can Be Done About It?”](https://www.andrew.cmu.edu/course/15-440-sp15/assets/READINGS/gray1985.pdf), Tandem Computers Technical Report 85.7 (1985). Gray's larger proposal combined fail-fast processes, process pairs, and transactions; the Heisenbug discussion supplied the failure model for retry on the backup.

[^ring]: Steven Rostedt, [“Lockless Ring Buffer Design”](https://www.kernel.org/doc/html/latest/trace/ring-buffer-design.html), Linux kernel documentation, 2009.

[^otel-drops]: OpenTelemetry, [“Transformation to non-OTLP Formats”](https://opentelemetry.io/docs/specs/otel/common/mapping-to-non-otlp/), sections on dropped attributes, events, and links.

[^otel-sampling]: OpenTelemetry, [“Tracing SDK: Sampling”](https://opentelemetry.io/docs/specs/otel/trace/sdk/#sampling).

[^prometheus]: Prometheus, [“Metric and label naming”](https://prometheus.io/docs/practices/naming/), section on labels.

[^dtrace]: Bryan M. Cantrill, Michael W. Shapiro, and Adam H. Leventhal, [“Dynamic Instrumentation of Production Systems”](https://www.usenix.org/legacy/event/usenix04/tech/general/cantrill.html), *USENIX Annual Technical Conference* (2004), 15–28.

[^trace-privacy]: W3C, [*Trace Context*](https://www.w3.org/TR/trace-context/#privacy-considerations), privacy and security considerations.
