# Chapter 12: State Machines and Protocols

A payment request times out, so the service marks it `Failed` and retries. The
first request committed; only its reply was lost. Every object satisfies its
schema, yet the payment occurs twice. A timeout was mistaken for a business
result.

Schemas give names to things. State machines give names to situations and to
the events that may move one situation into another. Protocols describe what
happens when several state machines exchange messages in a world that can
delay, duplicate, reorder, or lose them.

An agent can scatter a protocol across retries, workers, cancellation handlers,
and webhooks in an afternoon. Specify the permitted histories before the
implementation becomes their only description.

## A state is a summary of history

A state machine consists of states, events, and transitions. A transition says
that, in a given state, an event satisfying a guard may produce a new state and
some actions.

```text
current state   event                 next state       action
created         authorize             authorizing      send request
authorizing     provider approved     authorized       record auth ID
authorizing     provider declined     declined         record reason
authorizing     deadline expired      outcome_unknown  schedule inquiry
outcome_unknown provider approved     authorized       record auth ID
authorized      capture               capturing        send capture
capturing       provider captured     captured         post ledger entry
```

The machine does not store every event that led here. The state is a summary
sufficient to decide what may happen next. `OutcomeUnknown` is a real state
because it leads to different actions from `Declined`. Naming it prevents the
absence of an observation from being mistaken for a negative result.

For each transition, define:

- the triggering event and its identity;
- the old state and guard;
- the new state;
- durable facts written and messages emitted;
- the result of duplicate delivery;
- the result of an event that is invalid in the old state;
- the authority allowed to request the transition.

Keep commands distinct from facts. `CapturePayment` asks for work.
`PaymentCaptured` states a result. If the state changes on the command and the
external operation later fails, the machine has lied. If it waits for the fact,
it must represent the interval and uncertainty in between.

## Invalid transitions are part of the design

A diagram often shows only arrows that should be taken. An implementation must
also decide what happens to every other event: reject it, ignore it, defer it,
record it as a duplicate, or move to an error state.

Do not let an agent fill these cells by habit. Silently ignoring an old
notification may be correct. Silently ignoring an unauthorized cancellation is
dangerous. Rejecting a duplicate delivery may break an at-least-once queue.
Retrying an operation whose result is unknown may require an idempotency key.

Write the negative space. A transition table can include rows for late,
duplicate, contradictory, and unauthorized events. A complete table is often
more revealing than a beautiful diagram because empty cells demand a policy.

Separate the model state from all stored flags. One state may be represented by
several database rows, leases, and messages in flight. Conversely, two named
model states that admit exactly the same future behavior may not need to be
different. Choose states because the distinction affects an allowed future,
an invariant, an explanation, or an obligation.

## Safety and liveness

Temporal requirements divide usefully into safety and liveness. A safety
property forbids a finite sequence of states: no duplicate payment posts, and
no unauthenticated read returns protected data. A liveness property requires
continued execution eventually to reach a named condition: every accepted job
eventually completes or fails. Alpern and Schneider made the distinction
precise over sequences of states.[^liveness]

A safety violation has a finite witness. Once two different payments have
posted the same idempotency key, more execution cannot erase the violation.
Once an unauthenticated user reads a record, confidentiality has already
failed. Invariants and transition guards are natural tools for safety.

A liveness violation cannot usually be established from a finite prefix. A
request that has waited a day may complete tomorrow. To show that every
accepted job eventually reaches `completed` or `failed`, we need assumptions
about scheduling, retries, and components that continue to run. Timeouts can
turn an operational obligation into a bounded safety statement—“within ten
minutes, the job is terminal or an alert exists”—but that is a changed
requirement, not a proof of unbounded progress.

State both kinds. A queue that never loses a job but never processes one is
safe under one narrow invariant and useless. A retry loop that always makes
progress by charging again is live and wrong.

Fairness assumptions deserve special attention. “Every enabled worker
eventually runs” is not a property of application code alone. It is an
assumption about its scheduler and operating environment. Put assumptions next
to the liveness claim and test what happens when they are weakened.

## From one machine to a protocol

A distributed protocol is not one state machine copied onto several boxes. Its
state includes the local state of each participant and the messages in transit.
The global state space is roughly the product of these choices. A small number
of local states becomes a large number of combinations.

For each channel, decide:

```text
Can a message be lost?
Can it be duplicated?
Can messages be reordered?
Can delivery be delayed without bound?
Can the sender or receiver restart?
What durable identity survives a restart?
What can either side know about the other's state?
```

Avoid drawing a network arrow as though it were a function call. A send and a
receive are different events with an interval between them. The sender may know
that its local transport accepted bytes and still not know that the receiver
processed them. A reply can be lost after the receiver commits. A cancellation
can cross the completion it was meant to prevent.

A sequence diagram shows one history well. It is an example, not the protocol.
Draw the happy path, then construct discriminating sequences: duplicated
request, delayed reply, simultaneous close, restart after commit, message from
an old generation, and cancellation at every boundary. Add each case to the
state model or state explicitly why it is out of scope.

## TCP: the strange states have a reason

TCP's current core specification names ten connection states plus the
fictional `CLOSED` state representing no connection control block.[^tcp] The
familiar `ESTABLISHED` state is surrounded by `SYN-SENT`, `SYN-RECEIVED`,
`FIN-WAIT-1`, `FIN-WAIT-2`, `CLOSE-WAIT`, `CLOSING`, `LAST-ACK`, and
`TIME-WAIT`.

These states distinguish what each endpoint has sent, received, and
acknowledged. After one endpoint sends `FIN`, it enters `FIN-WAIT-1`; after the
peer acknowledges that `FIN`, it enters `FIN-WAIT-2`, while the peer may remain
in `CLOSE-WAIT` and continue sending in the still-open direction. If both ends
send `FIN` before either is acknowledged, both enter `CLOSING`. The endpoint
that actively closes must remain in `TIME-WAIT` for twice the maximum segment
lifetime, acknowledge a retransmitted remote `FIN`, and restart that timer.
This both helps the peer finish closing and prevents delayed segments from an
old incarnation contaminating a new connection.[^tcp]

The RFC includes a state diagram, textual event processing, normative
requirements, and examples of normal and simultaneous close. It also notes
transitions omitted from the picture for legibility. No single rendering is
the entire specification.

TCP is an instructive case because its awkward states encode adversarial time.
An agent asked to make a simpler connection protocol may erase `TIME-WAIT` or
combine closing states whose difference seems redundant in the happy path.
Before removing a state, ask for the history it distinguishes and the old
message or simultaneous action that could still arrive.

## Hierarchy without losing semantics

Flat state diagrams become unreadable as systems grow. David Harel introduced
statecharts to add hierarchy, concurrency, and communication while keeping the
description compact.[^statecharts] Several substates can share an enclosing
state and its transitions. Orthogonal regions can describe concurrent aspects
without enumerating their full Cartesian product in the drawing.

Hierarchy is compression, not elimination. The combinations still exist in
the system. The notation supplies composition rules so we can describe them
without copying arrows. If a transition from an enclosing `Active` state
applies to every substate, say how it interacts with a simultaneous transition
inside a region. Define event queues, run-to-completion behavior, priorities,
and history semantics rather than relying on the picture's appearance.

In ordinary projects, a few nested states and parallel regions may be enough.
When guards become arbitrary application programs and every transition has
large side effects, the statechart has stopped being the simpler language. Move
domain calculations behind named actions and keep the control model
inspectable.

## AWS: model the design before multiplying it

Starting in 2011, AWS engineers used TLA+ and its pseudocode-like PlusCal syntax
to model replication, concurrency, failure, and recovery in S3, DynamoDB, EBS,
and internal services.[^aws] They wanted a level between ambiguous prose and
executable code overwhelmed by detail: a few hundred precise lines describing
the relevant behaviors. Engineers from entry level through principal reported
learning enough to get useful results in two or three weeks.

For DynamoDB, the engineer had already written informal correctness proofs,
run long stress tests, and injected network loss, duplication, and reordering.
He then wrote a 939-line TLA+ model and ran distributed TLC on ten 8-core EC2
instances. TLC found three bugs in replication and group membership. One could
lose data only when failures and recovery interleaved with normal work; its
shortest counterexample contained 35 high-level steps.[^aws]

An 804-line PlusCal model found two bugs in a proposed S3 network algorithm and
rejected further proposed optimizations. Another S3 model reproduced in seconds
a bug that had taken months of conventional testing to expose, then showed
that the first reviewed fix still failed along a different trace.[^aws]

The specification did not prove the production implementation was a refinement
of the model. The AWS account states that boundary plainly. The models instead
found errors in intended designs before those designs were spread across much
larger code. They also served as short, explorable accounts through which teams
could acquire a shared mental model.

An LLM agent can faithfully multiply a bad protocol through clients, services,
recovery jobs, and tests. A model checker instead searches the design's state
space and can reject the protocol before that consistent implementation
spreads.

## A protocol workflow for coding agents

Before implementing asynchronous behavior:

1. Name the participants, durable identities, local states, messages, and
   channel assumptions.
2. Write happy-path and adversarial sequences.
3. Build the smallest transition model that distinguishes their outcomes.
4. State safety invariants and liveness obligations separately.
5. Explore the model manually, by simulation, or with a model checker.
6. Turn model states and transitions into implementation types, events, and
   assertions.
7. Turn counterexamples and boundary traces into tests, and make production
   traces name the model transition they claim to perform.

An agent can extract a candidate machine from handlers, enumerate empty table
cells, translate examples, and implement the chosen protocol. An independent
owner must decide the requirements; a compact wrong model is easy to replicate.

At semantic boundaries, assert that each observed transition is admitted and
has a causal event. Track which model states and transitions tests reach; an
unreached recovery state has not justified its generated recovery code.

Finally, version the protocol. Rolling deployment means old and new machines
interact. Model the mixed-version interval, message compatibility, and rollback
path. “All nodes eventually upgrade” is a liveness assumption, not a migration
plan.

A state machine tells us which histories are allowed. It does not by itself
guarantee that a real implementation follows them. The next chapter is about
closing that gap with specifications that execute, generate, and test.

## Notes

[^liveness]: Bowen Alpern and Fred B. Schneider, [“Defining Liveness”](https://ecommons.cornell.edu/items/2ed32f4f-cc5c-413b-ba16-5498641f1939), *Information Processing Letters* 21, no. 4 (1985), 181–185.

[^tcp]: IETF, [RFC 9293: *Transmission Control Protocol*](https://www.rfc-editor.org/rfc/rfc9293.html), 2022, especially sections 3.3.2, 3.5, 3.6, and 3.10.

[^statecharts]: David Harel, [“Statecharts: A Visual Formalism for Complex Systems”](https://www.state-machine.com/doc/Harel87.pdf), *Science of Computer Programming* 8, no. 3 (1987), 231–274.

[^aws]: Chris Newcombe, Tim Rath, Fan Zhang, Bogdan Munteanu, Marc Brooker, and Michael Deardeuff, [“Use of Formal Methods at Amazon Web Services”](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf), 2014.
