# Chapter 7: State Machines and Protocols

A payment request times out, so the service marks it `Failed` and retries.
The first request had committed; only its reply was lost. Every record
satisfies its schema, and the customer is charged twice. A timeout was
mistaken for a business result.

Schemas name things. State machines name situations, and the events that may
move one situation into another. Protocols describe what happens when
several state machines exchange messages through a world that delays,
duplicates, reorders, and loses them. An agent can scatter a protocol across
retries, workers, cancellation handlers, and webhooks in an afternoon. The
permitted histories should be written down before the implementation becomes
their only description.

## A state is a summary of history

A transition table for the payment might begin:

```text
current state    event               next state       action
created          authorize           authorizing      send request
authorizing      provider approved   authorized       record auth id
authorizing      provider declined   declined         record reason
authorizing      deadline expired    outcome_unknown  schedule inquiry
outcome_unknown  provider approved   authorized       record auth id
```

The state does not store every event that led here. It is a summary
sufficient to decide what may happen next. `outcome_unknown` is a real state
because it leads to different actions from `declined`, and naming it is what
prevents the absence of an observation from being read as a negative result.

A diagram shows the arrows that should be taken. The implementation must
also decide what happens to every other event in every state: reject it,
ignore it, defer it, or record it as a duplicate. Silently ignoring a stale
notification may be right. Silently ignoring an unauthorized cancellation is
not. A complete table is often more revealing than a beautiful diagram
because its empty cells demand a policy, and an agent left to fill them by
habit will fill them wrong.

Temporal requirements come in two kinds. A safety property forbids a finite
history: no duplicate payment posts. Once it is violated, further execution
cannot repair it, and an invariant or a guard is the natural tool. A liveness
property requires that something eventually happen: every accepted job
eventually completes or fails. It cannot be refuted by any finite prefix,
and it depends on assumptions about the scheduler and the environment that
belong next to the claim.[^liveness] State both. A queue that never loses a
job and never processes one is safe and useless. A retry loop that always
makes progress by charging again is live and wrong.

## The strange states have a reason

TCP names ten connection states, and most of them concern closing.[^tcp]
After one end sends `FIN` it enters `FIN-WAIT-1`; when the peer acknowledges,
`FIN-WAIT-2`, while the peer may sit in `CLOSE-WAIT` and keep sending in the
still-open direction. If both send `FIN` before either is acknowledged, both
enter `CLOSING`. The end that closes actively must then wait in `TIME-WAIT`
for twice the maximum segment lifetime, so that a retransmitted `FIN` can be
acknowledged and delayed segments from this connection cannot contaminate
the next one on the same ports.

These awkward states encode adversarial time. An agent asked to design a
simpler connection protocol will erase `TIME-WAIT`, because in the happy
path it looks redundant. Before removing a state, ask which history it
distinguishes, and which old message could still arrive.

A distributed protocol is not one state machine copied onto several boxes.
Its state includes each participant's local state and the messages in
transit, and the global state space is roughly their product. For each
channel, decide whether a message can be lost, duplicated, reordered, or
delayed without bound, and whether either side can restart. A sequence
diagram shows one history well. It is an example, not the protocol. Draw the
happy path, then the duplicated request, the delayed reply, the simultaneous
close, the restart after commit, and the cancellation that crosses the
completion it meant to prevent.

## Model the design before multiplying it

Starting in 2011, engineers at Amazon Web Services used TLA+ to model
replication, failure, and recovery in S3, DynamoDB, and other
services.[^aws] They wanted a level between ambiguous prose and code
overwhelmed by detail: a few hundred precise lines. For DynamoDB, the
engineer had already written informal proofs, run long stress tests, and
injected network loss and reordering. He then wrote a 939-line model and ran
the checker on ten machines. It found three bugs in replication and group
membership. One could lose data only when failures and recovery interleaved
with normal traffic, and its shortest counterexample was 35 steps long.
Another model reproduced in seconds a bug that months of testing had
exposed, then showed that the first proposed fix still failed along a
different trace.

The models did not prove that the production code refined them. The AWS
account says so plainly. What they did was find errors in intended designs
before the designs were spread across much larger code, and give teams a
short, explorable account to share. An LLM agent can faithfully multiply a
bad protocol through clients, services, recovery jobs, and tests. A checker
can reject the protocol before that consistent implementation spreads.

## Specifications that run

A state diagram says `Authorized` may become `Captured`. The implementation
sets a database field to `captured` before calling the provider. The words
match and the causal order does not. Across dozens of generated services, a
maintained connection between the specification and the artifact is needed,
and there are a few ways to build one: interpret the specification directly,
generate the implementation from it, test conformance against it, or prove
that the implementation refines it. Each is a claim with a mechanism and a
boundary.

The web shows conformance at institutional scale. No single browser is the
reference. Test262 turns individual clauses of the ECMAScript specification
into small programs, and at a recent revision held 53,869 of them; Web
Platform Tests do the same for the rest of the platform, with public
cross-browser results.[^test262] Prose, tests, implementations, and
governance correct one another. An agent can write another parser. It cannot
create interoperability by claiming to have followed the standard.

The seL4 microkernel shows how far refinement can go. A machine-checked proof
connects an abstract specification through an executable design to 8,700
lines of C, and later work extended it to the compiled binary for stated
compiler versions.[^sel4] The proof took about twenty person-years. Its
value here is the published boundary: it assumes the hardware, the boot code,
and the assembly routines, and it says so. Do not summarize a verification
claim as “proved correct.” Ask which property, which layer, and which
assumptions. An executable specification removes one source of ambiguity. It
does not establish that we chose the right text.

## Source notes

[^liveness]: Bowen Alpern and Fred B. Schneider, [“Defining
    Liveness”](https://ecommons.cornell.edu/items/2ed32f4f-cc5c-413b-ba16-5498641f1939),
    *Information Processing Letters* 21(4), 1985.

[^tcp]: IETF, [RFC 9293: *Transmission Control
    Protocol*](https://www.rfc-editor.org/rfc/rfc9293.html), 2022, section
    3.3.2.

[^aws]: Chris Newcombe et al., [“Use of Formal Methods at Amazon Web
    Services”](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf),
    2014.

[^test262]: TC39, [Test262](https://github.com/tc39/test262/tree/b363f29d3c43),
    revision of July 31, 2026; [Web Platform Tests](https://wpt.fyi/).

[^sel4]: Gerwin Klein et al., [“seL4: Formal Verification of an
    Operating-System
    Kernel”](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract),
    *Communications of the ACM* 53(6), 2010; Thomas Sewell, Magnus Myreen,
    and Gerwin Klein, [“Translation Validation for a Verified OS
    Kernel”](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract),
    PLDI 2013.
