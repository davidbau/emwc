# Chapter 7: State Machines and Protocols

A payment request times out, so the service marks it `Failed` and retries.
The first request had committed. Only its reply was lost. Every record
satisfies its schema, and the customer is charged twice. A timeout was
mistaken for a business result.

Schemas name things. State machines name situations and their transitions.
Protocols join several machines through messages that may be delayed,
duplicated, reordered, or lost. An agent can scatter such a protocol across
workers, retries, and webhooks in an afternoon. That compression is exactly
what the table resists.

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

The state summarizes enough history to decide what may happen next.
`outcome_unknown` leads to different actions from `declined`. Naming it
prevents the absence of a reply from becoming a negative result.

This distinction feels pedantic until we lose a reply. Then we need to know
whether to retry the effect or ask what happened. `Failed` has already made
that choice, while `OutcomeUnknown` leaves it open.

A complete table also exposes every missing transition. A stale notification
might be ignored. An unauthorized cancellation should not be. Empty cells
demand a policy instead of letting an implementation invent one. When we
draw only the happy arrows, an agent fills the other cells from local habit.

A safety property forbids a finite history: no duplicate payment posts. A
liveness property requires that something eventually happen: every accepted
job completes or fails.[^liveness] The latter depends on assumptions about the
scheduler and environment. A queue that never loses or processes a job is
safe and useless. A retry loop that makes progress by charging again is live
and wrong.

## The strange states have a reason

Most of TCP's ten connection states concern closing.[^tcp] After one end sends
`FIN`, each side still tracks what it has sent and acknowledged. The active
closer then remains in `TIME-WAIT` for twice the maximum segment lifetime.
This lets it acknowledge a retransmitted `FIN` and keeps delayed segments
from contaminating a new connection on the same ports.

These awkward states encode adversarial time. On the happy path,
`TIME-WAIT` looks redundant. A delayed old message reveals its purpose. If we
remove the state, we have not simplified time. We have stopped
representing a history the network can still produce.

A distributed protocol includes every participant's local state and the
messages in transit. Its global state space is roughly their product. A
sequence diagram shows one history, not the protocol. The duplicated request
and restart after commit occupy other histories.

## Model the design before multiplying it

AWS engineers used TLA+ to model replication, failure, and recovery in S3,
DynamoDB, and other services.[^aws] A DynamoDB engineer had already written
informal proofs, run stress tests, and injected network faults. A model
checker still found three bugs in replication and group membership. One
required a 35-step interleaving of failure, recovery, and normal traffic.
Another model showed that the first fix for a known bug also failed.

The models did not prove that production code refined them. They found errors
in the intended designs before those designs spread through much larger
programs. A checker can reject a bad protocol before an agent multiplies it.
That is the level we need between prose and a thousand implementations: a
small account precise enough to run, yet abstract enough for us to inspect.

## Specifications that run

A state diagram says `Authorized` may become `Captured`. An implementation
sets the field to `captured` before calling the provider. The words match and
the causal order does not. Interpretation, generation, conformance tests, or
proof can connect a specification to an artifact. Each has a boundary.

No browser is the reference for the web. Test262 turns ECMAScript clauses
into small programs and at one revision held 53,869 of them.[^test262] Prose,
tests, implementations, and governance correct one another. Here the tests
do not merely check one browser. They are a public language in
which implementers can discover that they understood the prose differently.

For the seL4 microkernel, a machine-checked proof connects an abstract
specification through an executable design to 8,700 lines of C. Later work
reached the compiled binary for stated compiler versions.[^sel4] The boundary
is published: hardware, boot code, and assembly remain assumptions. When we
read a verification claim, those boundaries are part of the result. They tell
us what remains ours to establish.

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
