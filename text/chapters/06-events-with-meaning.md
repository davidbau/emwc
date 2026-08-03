# Chapter 6: Events with Meaning

At 03:17 a service writes this line:

```text
Something went wrong processing request
```

It has a timestamp and severity, but no request identity, attempted operation,
changed entity, commit outcome, or next state. An agent can find the sentence
in twelve code paths and invent a plausible story; the decisive facts were
discarded before the first byte reached the collector.

An event records a domain occurrence in the vocabulary of the system. It has
an identity, a type, a subject, a source, and enough context to
place it in a history. Prose may accompany it. Prose is not its structure.

## From log messages to event records

System logging began under severe constraints. A process wrote a short line to
a console or file to report activity or failure to an operator. The
Unix `syslog` tradition added common transport and a small envelope. The modern
syslog protocol separates a header—priority, version, timestamp, host,
application, process, and message identity—from structured data and optional
free text.[^syslog]

Separating envelope from body lets infrastructure route an event without
parsing prose, while the application retains fields for domain-specific facts.
Mixing the two into
one string gives both layers less than they need.

CloudEvents, a vendor-neutral specification developed in the Cloud Native
Computing Foundation, defines an occurrence as the capture of a fact during a
system's operation and an event as a data record expressing it. A minimal JSON
event looks like this:

```json
{"specversion":"1.0", "source":"/payments/gateway-3", "id":"8f3c",
 "type":"com.example.payment.captured", "data":{"amount_cents":1200}}
```

The required pair `source` and `id` identifies the event; `type` selects its
meaning. Optional attributes identify the subject, occurrence time, payload
format, and schema. The same event can travel as structured JSON or be bound to
protocol metadata such as HTTP headers without changing those semantics.[^cloudevents]

CloudEvents does not decide what your program means by `payment.captured`. It
defines the interoperable envelope. Generic infrastructure owns that envelope;
the project owns the domain vocabulary carried inside it.

## An event states a fact

Events are easiest to name in the past tense:

```text
payment.authorized
payment.declined
ledger.entry_posted
shipment.label_created
job.lease_expired
monster.damage_applied
```

Each name makes a claim that can be true or false. `payment.authorized` says
that authorization occurred. `authorize_payment` is a command or intention; it
does not say whether the attempt succeeded. `processing_payment` describes an
activity without a result. `payment_event` says almost nothing.

The distinction prevents a common diagnostic mistake. A service logs
“updating account” immediately before a database call. The process crashes.
Later, someone reads the line as evidence that the update occurred. The record
described an intention, not a fact.

Commands, starts, completions, failures, and state transitions can all be useful
events, but their types must say which one they are:

```text
payment.capture_requested
payment.capture_started
payment.captured
payment.capture_failed
```

Do not emit every phase by reflex. Choose phases that distinguish histories the
project cares about. If an external call can commit and then lose its response,
the boundary between “requested,” “remote result observed,” and “local result
recorded” matters. If a pure function cannot partially complete, one completion
event may be enough.

An event is also immutable. If a later fact revises an earlier conclusion,
emit another event. Quietly editing a historical record destroys the ability to
explain what observers knew at the time. Corrections, redactions, and retention
deletions need explicit policy because legal and privacy requirements can
legitimately override indefinite history.

## The anatomy of a useful event

There is no universal event schema, but several fields solve recurring
problems.

### Event identity

An `event_id` distinguishes this record from every other record produced by its
source. Stable identity makes duplicate delivery detectable. CloudEvents uses
the pair of `source` and `id`, and permits a resent duplicate to retain its
ID.[^cloudevents]

An event ID does not identify the business operation. One payment can produce
many events. One event can be transported more than once. Conflating occurrence
identity, delivery identity, and operation identity makes retries impossible to
reason about.

### Subject identity

The subject is the entity the event is about: a payment, order, account, job,
session, build, player, or monster. Use the domain's stable identity rather than
a process-local pointer or database row location.

Some events concern several entities. A transfer has source and destination
accounts; a fight has attacker and defender. Name the roles. An array of
unlabeled IDs forces every consumer to reconstruct meaning from position.

### Operation and attempt identity

A logical operation may survive several processes, messages, and retries. Give
it an `operation_id`. Give each attempt its own `attempt_id` or number. Now an
engineer can ask whether the same operation committed twice or merely produced
two delivery records.

Operation and attempt identities make idempotency diagnosable. “I saw two
events” is not enough to conclude that work happened twice. We need to know
whether they describe one occurrence delivered twice, two attempts at one
operation, or two separate operations.

### Correlation and causation

A correlation ID groups records that belong to a broader activity, such as one
request or workflow. A causation ID names the specific event or operation that
directly led to this one.

Correlation says “these are related.” Causation says “this happened because of
that.” The distinction matters in a busy system where many related actions run
at once. Chapter 7 will develop causal order across processes; the immediate
lesson is to preserve the edges when they are known instead of hoping timestamps
will reconstruct them later.

### Type and schema identity

The event type selects its semantics. A schema version or schema URI says how
to interpret its payload. Type names should be stable, documented, and owned.
If `order.completed` means “payment was captured” to one producer and “the
warehouse shipped it” to another, shared spelling has made the system less
observable.

Put versions where incompatible meaning changes. Adding an optional field with
a defined default may be compatible. Changing currency from dollars to cents
under the same field name is not. A consumer should be able to reject an event
it cannot interpret rather than silently guess.

### Time and sequence

Record when the occurrence happened and when the telemetry system observed it
as separate facts. OpenTelemetry's log data model includes both `Timestamp` and
`ObservedTimestamp` for this reason.[^otel-logs] Delayed delivery, buffered
telemetry, and clock error can make them differ.

Wall time helps correlate with the outside world. It does not establish a total
causal order across machines. Where a source has a meaningful sequence number,
record it. Preserve trace and span context when the event occurs within a traced
operation. Do not sort a distributed history by timestamp and call the result
causality.

### Outcome and reason

Record a bounded, machine-readable outcome such as `succeeded`, `declined`,
`timed_out`, or `abandoned`, plus a stable reason code owned by the domain. An
exception type and message can accompany it for diagnosis. They should not be
the only representation of meaning.

A good reason code distinguishes decisions that lead to different action. A
payment declined for insufficient funds is different from a gateway timeout.
One is a completed business result; the other may leave the result unknown.
Calling both `ERROR` throws away the distinction needed for retry policy.

### Source and execution context

Identify the service, component, artifact version, deployment, region, process,
and instrumentation library that made the observation. This is provenance for
the claim. If only one release emits impossible state transitions, the artifact
identity is not decoration.

Keep generic resource information out of every domain payload when the telemetry
format provides a shared resource envelope. OpenTelemetry separates the event
or log body and attributes from resource and instrumentation-scope fields, and
connects logs to trace and span identities.[^otel-logs]

### Domain payload

The payload contains the semantic facts particular to the occurrence. Prefer
typed fields with units to prose:

```json
{
  "event_type": "monster.damage_applied",
  "schema_version": 1,
  "event_id": "ev-018f...",
  "session_id": "0103",
  "step": 42,
  "attacker_id": "pony-7",
  "defender_id": "kobold-zombie-3",
  "damage": 2,
  "defender_hp_before": 2,
  "defender_hp_after": 0,
  "damage_kind": "bite",
  "caused_by": "attack-41-b"
}
```

This record does not need a sentence to be useful. A renderer can produce one
for a human. A comparator can examine fields. A test can require
`hp_after = hp_before - damage`. An agent can query all lethal bites without
learning five historical message templates.

The payload should not copy the entire object. An event is a statement about a
transition, not an accidental serialization of memory.

## Vocabulary is architecture

Choosing event types forces a team to decide what the system does. Does an order
become `accepted`, `confirmed`, `allocated`, `shipped`, or `completed`? Which
transitions can be reversed? Which service is allowed to assert each fact? Two
teams that use `completed` for different points in the process do not share a
model, even if their JSON schemas validate.

A logging platform can standardize timestamps and service names but cannot
decide whether `accepted`, `confirmed`, or `completed` names a business fact.
Domain owners must standardize meaning.

OpenTelemetry's semantic conventions illustrate the value and the difficulty at
ecosystem scale. The project defines common attribute names and meanings for
HTTP, databases, messaging, RPC, cloud resources, CI/CD, and many other domains.
Instrumentation written in different languages can then describe the same
operation using a shared vocabulary.[^otel-semconv]

The conventions are versioned because names and meanings become dependencies.
A query, dashboard, alert, agent tool, or retention rule may rely on them.
Renaming an attribute is an API migration, not a cosmetic cleanup.

Within a project, keep an event catalog containing:

- type name and one-sentence semantic definition;
- producer and owning team;
- subject and operation identities;
- required and optional fields, types, units, and privacy classes;
- conditions under which the event is emitted;
- compatibility and deprecation rules;
- consumers that use it for tests, operations, audit, or analytics.

Generate validators and language bindings where that removes repetition. Keep
the catalog small enough to review. An LLM can manufacture hundreds of subtly
different event types in an afternoon; the result is unstructured logging with
braces around it.

## Process histories need a case

The field of process mining begins with event logs and tries to discover or
check the processes recorded in them. Its basic event model associates an
activity with a process instance, commonly called a *case*, and a timestamp.
The XES standard provides an exchange format for such logs.[^process-mining]

This tradition makes a fact that software logs often miss painfully clear: an
activity without a case identity cannot be placed into a history.

Suppose a log contains one thousand `payment.captured` events and one thousand
`order.shipped` events. Without order and payment relationships, we cannot ask
which orders shipped before capture, which capture never led to shipment, or
whether one payment funded two orders. Counts can look perfect while every
individual workflow is wrong.

A single correlation ID is sometimes too simple. Real events are object-centric:
a shipment contains several orders, an order has several items, a refund refers
to a payment and perhaps selected items. Preserve explicit typed relationships
rather than forcing the world into one request-shaped string.

The identity model determines which questions will be answerable later. Adding
it after an incident cannot repair old records.

## LMAX: when events are the system's memory

Telemetry events are observations of state. In an event-sourced architecture,
the event journal goes further: the ordered events are the authoritative history
from which current state is derived.

The LMAX retail trading platform is an ambitious example. Its team first tried
an actor architecture, then found by measurement that one well-tuned thread
could run all trading logic without locks or database transactions. The
business-logic processor accepts one input event at a time, mutates an in-memory
Java model, and emits output events. Slow work is forbidden in that thread: a
credit check, for example, must leave as a request event and return later as
another input event. On a 3 GHz Nehalem server, a synthetic benchmark reached
six million input events per second; the number was processor capacity, not a
claim about production trade volume.[^lmax]

Durability sits around this deterministic core. Before an input reaches it,
parallel consumers of a Disruptor ring buffer unmarshal, journal, and replicate
the input. Multiple processors consume the same ordered journal, but only the
active one's outputs are used. LMAX took nightly snapshots; Fowler reported
that starting a JVM, loading a snapshot, and replaying a day's journal took less
than a minute. A failed active processor could therefore be replaced by an
already-current replica.[^lmax]

The journal was also a diagnostic artifact. Developers could copy the exact
input sequence into a plain test process; because the core made no external
calls and processed no concurrent business operations, replay reconstructed the
same model. A separate processor could consume the history to answer analytical
questions without slowing the live one.[^lmax]

LMAX should not be read as advice to event-source every application. If the
journal is authoritative, event semantics and compatibility become permanent
product commitments. Correcting a bad historical event, changing an invariant,
or handling personal-data deletion can be difficult. Rebuilding the world from
events is powerful only when the events contain all the information and order
that rebuilding requires.

The case demonstrates the upper end of the idea. Carefully designed domain
events can support durability, replication, replay, audit, diagnostics, and
alternative views of state. A prose log line supports almost none of these.

## Events have audiences and costs

An operator needs actionable context; a comparator needs stable deterministic
fields; an auditor needs actor identity, tamper resistance, and retention. Do
not put all three into one global stream. Classify fields and routes, separate
restricted diagnostics, redact before data leaves its trust boundary, and
control both readers and writers of audit records.

Cardinality is a cost dimension. Request and user IDs are excellent in event
records and traces; using each value as a metric label can make a metric system
unusable. Events preserve individual occurrences. Metrics aggregate populations.
Choose the signal according to the question rather than asking one storage
system to do every job.

NIST's log-management guidance treats infrastructure, analysis, storage,
retention, roles, and security as one organizational process.[^nist-logs] Logs
fail when everybody can emit them and nobody owns their meaning, budget, or
response.

## Make the schema part of the agent's environment

When an agent adds instrumentation, give it the event catalog and generated
types. Reject unknown event names and missing required fields in CI. Check units,
reason codes, privacy classification, and use of stable identities. Make schema
changes visible in review separately from ordinary code changes.

A productive workflow is:

1. Begin with a failure hypothesis or invariant.
2. Name the occurrence that distinguishes the histories.
3. Reuse the catalog and emit a typed record at the semantic transition.
4. Test its fields, its absence on other paths, and its connection to the
   artifact, operation, entity, and causal predecessor.
5. Show the result to the people and tools expected to use it.

Instrumentation is not correct because it compiles. An event can lie. It may be
emitted before the transaction commits, report stale values, attach the wrong
entity, omit a failure path, or leak a credential. Test it against state and
behavior. Chapter 9 will return to this problem in detail.

Events also make agent investigations more efficient. A query can provide a
compact sequence of typed domain transitions instead of megabytes of prose and
source code. The model can ask for all events in one operation, compare two
artifacts by event type and field, or find the first forbidden transition. The
gain does not come from giving the model more tokens. It comes from preserving
the right distinctions before the incident occurred.

## Write facts that can outlive their sentences

A useful event has two kinds of stability. Its envelope lets generic systems
identify, transport, correlate, secure, and retain it. Its domain schema tells
engineers what happened.

Neither part should depend on the wording of a message. Prose can change for
clarity or localization. The fact remains `monster.damage_applied`, attached to
an attacker, defender, operation, session, artifact, values, and cause.

Once a system emits events with this structure, we can collect a history. But
a distributed history does not arrive in one reliable order. Clocks disagree,
messages cross, retries create branches, and no observer sees the whole system
at once. The next chapter asks how to assemble events into a story that could
actually have happened.

## Source notes

[^syslog]: Rainer Gerhards, [RFC 5424: *The Syslog Protocol*](https://datatracker.ietf.org/doc/html/rfc5424), IETF, 2009.

[^cloudevents]: Cloud Native Computing Foundation, [CloudEvents specification 1.0.2](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/spec.md). The specification distinguishes an occurrence, event, producer, source, context, and transport message, and defines the common context attributes used here.

[^otel-logs]: OpenTelemetry, [“Logs Data Model”](https://opentelemetry.io/docs/specs/otel/logs/data-model/), including timestamp, observed timestamp, trace context, resource, instrumentation scope, attributes, body, severity, and event name.

[^otel-semconv]: OpenTelemetry, [Semantic Conventions](https://opentelemetry.io/docs/specs/semconv/). This is a current, evolving specification; projects should pin the convention version they adopt.

[^process-mining]: Wil van der Aalst et al., [“Process Mining Manifesto”](https://www.win.tue.nl/ieeetfpm/lib/exe/fetch.php?media=shared:process_mining_manifesto-small.pdf), 2011; IEEE Task Force on Process Mining, [“Event Data”](https://www.processmining.org/event-data.html), describing XES and the case/activity/time model.

[^lmax]: Martin Fowler, [“The LMAX Architecture”](https://martinfowler.com/articles/lmax.html), 2011, based on a detailed walkthrough by Martin Thompson and Dave Farley; LMAX, [*Disruptor User Guide*](https://lmax-exchange.github.io/disruptor/user-guide/). Fowler documents the production design and benchmark conditions; the guide shows the journal-replicate-process dependency graph used around the ring buffer.

[^nist-logs]: Karen Kent and Murugiah Souppaya, [NIST SP 800-92: *Guide to Computer Security Log Management*](https://csrc.nist.gov/pubs/sp/800/92/final), 2006.
