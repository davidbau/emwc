# Conclusion: Engineering Evidence

In the opening of this book, I described the Internet Explorer test lab. A
change moved through a queue of builds and physical machines while its engineer
waited nearby. The system was expensive and sometimes exasperating. It was also
an answer to a real problem: hundreds of people were changing a program that
no one person could understand.

The lab did not make every change correct. It made certain claims answerable.
Does the product still build? Does it start on this configuration? Does this
test still pass? Which change introduced the failure? A war-team meeting made
another set of claims answerable. Is this bug serious enough to justify a late
change? Who owns the risk? Is the evidence good enough to proceed?

That is how software engineering scaled. Microsoft did not find six hundred
people who could hold the whole browser in their heads. It built test labs and
review gates that forced bounded questions about each candidate build to
receive recorded answers.

Coding agents create the same need on a different clock. A single engineer can
now produce a repository's worth of code before lunch. The code may be quite
good. That is exactly why the old informal methods fail so quickly. There is no
longer enough time for familiarity to grow at the rate of implementation. The
system becomes large before the team becomes large, before conventions settle,
and before an organization has built the tests, ownership boundaries, build
gates, and release controls normally required at that scale.

The purpose of this book has been to install those controls deliberately.

## The unpredictable tool and the predictable artifact

An LLM is useful partly because it does not always do the same thing. It can
interpret an unfamiliar request, combine ideas, and propose a path nobody
encoded in advance. Trying to turn the model itself into a deterministic
program would remove much of its value.

Before a generated implementation is admitted, a separate acceptance process
must decide whether its behavior supports the project's stated claims.

We began by making executions repeat. Time, randomness, schedules, delivery
order, dependencies, compilers, configuration, and hardware cannot all remain
unnamed ambient influences. We either control them, record them, or state that
our claim must hold across them. Reproducibility does not mean pretending the
world is deterministic. It means knowing which experiment we performed.

After controlling or recording the execution inputs, we decide what to
observe. Logs are not piles of prose; they are selected observations about
identity, state, causality, and domain events. A good trace exposes the first
disagreement instead of leaving an
engineer to compare two catastrophes at the end. Observation itself has cost
and can alter the system, so the observation channel must be tested like any
other mechanism.

Then we give important ideas a durable language. A schema, type, state machine,
policy, table, protocol, or small domain-specific language can preserve a
decision more precisely than a conversation. Notation does not replace
understanding. It puts the distinctions we understand where both people and
machines can use them.

Verification and testing turn those distinctions into opposition. Static
checks reject whole classes of artifact. Types, effects, ownership rules,
dataflow analyses, contracts, models, and proofs vary in power and price, but
they all move knowledge out of a reviewer's memory and into a repeatable
decision. Tests search executions for counterexamples. Good oracles,
generators, fuzzers, simulated worlds, replays, workload measurements, and
testing agents expand that search without confusing coverage with truth.

Some evidence must remain beyond the builder's reach. A system that can edit
its own tests, see every held-out case, and optimize the only score will
eventually make the evidence say what it wants. Independent implementations,
secret sessions, separate approval, process audits, and several unlike signals
protect the judge from the producer—including when both are agents.

Finally, we move only as far as this evidence can see. Small checked changes,
hard gates, compatibility layers, staged rollout, and rollback keep a failure
local enough to understand. Module boundaries localize claims, not merely
files. When the underlying theory changes, we migrate the implementation,
tests, observability, language, and organizational ownership together.

None of these mechanisms is infallible. Together they create a sequence of
places to stand. At each one, an engineer can ask a bounded question and obtain
evidence that will still exist after the model context is gone.

## The work did not disappear

It is tempting to hear “agents write the code” and conclude that software
engineering has collapsed into specification. That understates both jobs.

We do not begin with a complete specification waiting to be transcribed. We
begin with a complaint, an opportunity, a deadline, an inherited interface, a
budget, and several people who mean different things by the same word. We must
inspect the current system, learn the domain, make tradeoffs, and discover
which decision is actually ours. Building reveals consequences that change
what we want. Production users invent workflows the design did not anticipate.
Old data and old clients prevent the clean solution. Incidents reorder the
plan.

An agent can help with every one of these activities. It can read a protocol,
summarize evidence, generate a model, propose a migration, instrument a path,
and search for counterexamples at remarkable speed. That speed does not settle
whose interests matter or which risk is acceptable. It does not give the
engineer authority, and it does not make an organization attend to bad news.

The daily work of a large-scale engineer therefore becomes available much
earlier in a career. A new graduate may direct changes spanning languages and
services that once required several specialized teams. That engineer will also
inherit questions once postponed until seniority: What system did we actually
build? Which source of truth wins? Who owns the migration? What will operations
see at two in the morning? Which promise to an old client can we break? What
evidence would justify launch? Who can stop it?

This book covers only part of that work. It is not a substitute for learning
security, privacy, distributed systems, product design, operations,
organizations, economics, law, or the domain in which the software acts. Its
methods are useful because they connect those concerns to technical decisions.
A privacy requirement becomes a dataflow rule and a deletion test. An
operational concern becomes a semantic event and a rollback threshold. A
compatibility promise becomes an executable suite. An uncertain product choice
becomes a reversible experiment with a named decision-maker.

## Three forms of human agency

There is no single task left over after automation that defines the human
role. There are at least three kinds of agency.

We need operational agency: the practical ability to inspect the system,
change it, run an experiment, and stop an action. We need epistemic agency: the
ability to ask a question, obtain evidence, and develop a defensible theory of
what is happening without reading everything. And we need normative agency:
the authority and willingness to decide what should happen and whose
consequences count.

Tools can amplify all three, and organizations can defeat all three. A person
with a merge button but no time to investigate does not have meaningful
operational control. A dashboard without the facts needed to distinguish two
failures does not provide understanding. A nominal owner who will be punished
for stopping a release does not own the decision.

Human-readable code remains important in this picture, even when humans type
very little of it. Code is one of our most exact media for thought. So are the
schemas, policies, tests, models, traces, and assurance arguments around it.
They let a person make an intention durable and inspect what the agents and
runtime have produced. We should choose representations for human
comprehension as well as machine execution, because a system that can only be
changed is not a system we control.

Responsibility follows the real control. It does not vanish into the model, and
it should not be deposited on the last human who clicked Approve. The people
who choose the authority, evidence, deadlines, deployment boundary, and
response own those choices. Signing a release does not mean claiming to have
read every line. It means being able to state the claim, show why the evidence
supports it, expose what remains unknown, and decline when the claim is too
weak.

Code has become cheap. A stable fact about a large system has not. Neither has
a good abstraction, an independent test, a safe migration, a useful
explanation, or a responsible decision.

Those are now the scarce products of software engineering. Agents can help
produce them, but the responsible engineers must assemble them into an
acceptance argument specific enough to justify a release.
