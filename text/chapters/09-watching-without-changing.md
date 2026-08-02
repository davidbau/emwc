# Chapter 9: Watching Without Changing

Add one log statement to a race and the race disappears.

The statement takes a lock in the logging library, allocates memory, fills a
buffer, or gives another thread time to run. The program that failed and the
program that explained the failure are no longer the same experiment.

This family of faults acquired the name *Heisenbug* because observation seems
to change the result. Jim Gray used the term in his 1985 account of software
failures at Tandem. He contrasted faults that repeat solidly under ordinary
debugging with intermittent faults that may vanish when a bug catcher perturbs
the environment.[^gray]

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

The Linux kernel tracing ring buffer makes the choice explicit. In
producer/consumer mode, a full buffer refuses new writes and loses recent
events. In overwrite mode, new writes advance over old data and lose the oldest
events.[^ring] The data structure cannot manufacture infinite capacity. Its API
lets the user choose which history to sacrifice.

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

Sampling is often introduced as a storage setting: keep one request in a
thousand. It is actually a rule about which claims the retained evidence can
support.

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

For every sampler, preserve:

- where and when the decision was made;
- the policy and its version;
- the inclusion probability when it has one;
- whether descendants followed the decision;
- whether later limits dropped part of a selected trace;
- which classes, such as security failures, bypass ordinary sampling.

Do not use a sampled trace population to state a rate unless its selection
process supports that calculation. “Seventy percent of retained traces failed”
may mean the tail sampler was configured to retain failures.

During deterministic testing, sampling is usually the wrong bargain. Record
all semantic events needed by the oracle, using bounded workloads and local
storage. In production, keep an inexpensive always-on spine—operation outcome,
causal identities, artifact version, and loss counters—and enable heavier
detail selectively.

## Cardinality is a resource bound

A metric with labels is a family of time series. If `endpoint` has twenty
values and `status` has five, the combination may be manageable. Add `user_id`,
`request_id`, or an exception message and the number of series becomes
unbounded. Prometheus explicitly warns that every unique label combination
creates a new series and advises against high-cardinality values such as user
IDs and email addresses.[^prometheus]

Put bounded dimensions in metrics. Put per-operation identities in events and
traces designed for indexed retrieval. Put bulk payloads in a store with a
retention and access policy. These are different structures because they answer
different questions at different costs.

Review a telemetry schema with approximate arithmetic:

```text
events/operation × operations/second × bytes/event × retention
metric names × product of label cardinalities × replicas
selected traces/second × average spans/trace × bytes/span
```

The estimate will be wrong. It will still reveal whether a proposed field turns
ten thousand series into ten billion. Set budgets for CPU, allocation, wire
bytes, storage, and query fan-out. Test the limits under peak and failure load,
when exception strings and retries often multiply volume.

## Dynamic instrumentation and the DTrace case

Permanent detailed probes are not the only design. DTrace, introduced in
Solaris, placed many safe probe points through the operating system and allowed
an operator to enable predicates and actions dynamically.[^dtrace] Disabled
probes were designed to have zero effect. Enabled probes ran a constrained
language with safety rules, aggregation, and speculative tracing so useful
questions could be asked on production systems without rebuilding the target.

The case is important for more than one particular tool. It separates the
availability of an observation point from the continuous collection of every
possible value. It also makes the query a bounded program. Aggregating “count
calls by stack” near the source can be far cheaper than shipping every call to
a database and rediscovering the count later.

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

More observation is not always better. Request bodies, filenames, prompts,
source snippets, database keys, and exception messages can contain credentials,
personal information, customer code, or strategic data. Trace context itself
can correlate activity across services.

The W3C Trace Context recommendation treats this as part of the protocol. It
forbids personally identifiable information in `tracestate`, warns that trace
identities enable correlation, and recommends explicit trust boundaries and
defensive parsing of incoming headers.[^trace-privacy] A caller controls bytes
that enter many tracing systems; an attacker may use them for information
exposure, injection, storage amplification, or denial of service.

Classify fields when the schema is defined. Specify whether a field may cross a
process, tenant, region, or company boundary. Prefer stable opaque identities to
raw personal values, while remembering that stable identifiers can themselves
be identifying. Apply redaction before data leaves the trust boundary. Test the
redactor with adversarial inputs and make its failure mode explicit.

An LLM agent creates an additional consumer. Sending a trace to a model may
move data into a different retention, access, or contractual regime. Retrieval
tools should enforce field-level policy before context assembly, not rely on a
prompt telling the model to ignore a secret it has already received.

## Test the observer

Instrumentation usually escapes ordinary tests because its failures do not
change the application's result. That is exactly why it needs direct tests.

Build synthetic executions whose event graph is known. Verify field types,
units, identities, parent links, ordering constraints, and schema versions.
Force the buffer full and confirm the documented loss policy. Kill a process
without a graceful flush. Disconnect the collector. Slow it down. Send an
oversized attribute, a malformed trace header, and a value that would create
unbounded cardinality. Check that the application remains within its own
latency and resource limits.

Measure perturbation by comparing instrumented and uninstrumented builds under
the same controlled workload. Report CPU, allocation, throughput, and latency
distributions, not one average. For concurrent bugs, run with multiple
instrumentation levels and under schedule control. If the failure frequency
changes sharply when a probe is enabled, that change is evidence about the
experiment, not grounds to discard the failure.

Plant sentinel events end to end. A collector that reports itself healthy but
silently loses one tenant, schema version, or service is not healthy. Reconcile
counts at boundaries: emitted, accepted, exported, ingested, indexed, and
expired. The counters should be cheap and should not all depend on the component
they are auditing.

## Do not let the agent log its way out

An LLM agent confronted with a difficult failure tends to add logging wherever
it has a hypothesis. After several rounds, the hot path contains formatted
object dumps, production metrics contain request IDs, and tests pass because
the new timing hides the race. Each addition looked locally reasonable.

Give the agent an instrumentation budget and a schema, not unrestricted calls
to a logger. Require it to state the question each probe answers, the event
rate, the fields and privacy classes, the overload behavior, and the removal or
promotion plan. Prefer an existing semantic event to a new prose line. Put
temporary probes behind an expiry or a tracked diagnostic configuration.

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

[^gray]: Jim Gray, [“Why Do Computers Stop and What Can Be Done About It?”](https://pages.cs.wisc.edu/~remzi/Classes/739/Papers/gray85-easy.pdf), Tandem Computers Technical Report 85.7 (1985).

[^ring]: Steven Rostedt, [“Lockless Ring Buffer Design”](https://www.kernel.org/doc/html/latest/trace/ring-buffer-design.html), Linux kernel documentation, 2009.

[^otel-drops]: OpenTelemetry, [“Transformation to non-OTLP Formats”](https://opentelemetry.io/docs/specs/otel/common/mapping-to-non-otlp/), sections on dropped attributes, events, and links.

[^otel-sampling]: OpenTelemetry, [“Tracing SDK: Sampling”](https://opentelemetry.io/docs/specs/otel/trace/sdk/#sampling).

[^prometheus]: Prometheus, [“Metric and label naming”](https://prometheus.io/docs/practices/naming/), section on labels.

[^dtrace]: Bryan M. Cantrill, Michael W. Shapiro, and Adam H. Leventhal, [“Dynamic Instrumentation of Production Systems”](https://www.usenix.org/legacy/event/usenix04/tech/general/cantrill.html), *USENIX Annual Technical Conference* (2004), 15–28.

[^trace-privacy]: W3C, [*Trace Context*](https://www.w3.org/TR/trace-context/#privacy-considerations), privacy and security considerations.
