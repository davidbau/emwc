# Conclusion: Making Improvement Cumulative

In the Internet Explorer test lab, a change moved through a queue of builds and
physical machines while its engineer waited nearby. The lab did not make the
change correct. It made a set of questions answerable: did this artifact build,
did it start on this configuration, which test failed, and which change
introduced the failure? The war team answered different questions: was the
defect serious enough to justify a late change, who owned the risk, and was the
evidence strong enough to proceed?

Microsoft did not scale Internet Explorer by finding six hundred people who
could hold the browser in their heads. It constructed a process through which
bounded changes and discoveries could accumulate into one product.

Coding agents create the same need on a different clock. A repository becomes
large before familiarity, convention, ownership, and test infrastructure have
had time to grow. The first generated implementation may be quite good. That is
why it is dangerous to confuse generation with engineering: plausible code can
outrun the process needed to understand and improve it.

When machines write more code than people can read, software engineering keeps
the resulting explosion of complexity under intentional human control:
understand the system, express what it should do, expose mismatches, and build
a process that improves both the system and our understanding of it.

## One improvement cycle {.unnumbered}

The cycle begins with a reproducible experience. We identify the artifact and
turn consequential variation—time, random choices, schedules, dependencies,
configuration, and failures—into declared input. This does not make deployment
predictable. It gives us an experiment we can repeat and vary deliberately.

The execution must then reveal the distinctions relevant to the claim. Domain
events, stable identities, causal edges, comparators, and oracles turn raw
activity into a mismatch that can be located and judged. The observation
channel has costs and blind spots of its own, so we test it as part of the
system.

A mismatch is useful only if we can say what it contradicts. Schemas, types,
tables, state machines, protocols, policies, and executable specifications give
intent a durable form. They do not begin complete. Building and operating the
system teach us which distinctions were absent or wrong; the language changes
with that understanding.

Testing searches for cases that challenge the current account. Generators,
fuzzers, solvers, shrinkers, and workload experiments produce counterexamples
that a human would not enumerate. Holdouts keep some cases and judges beyond
the builder's optimization loop. Coverage and profiles map where those
experiments looked and where the project's account remains thin. Simulation
turns an uncontrolled environment into a programmable world in which one
history can repeat and many histories can be searched.

Verification makes selected knowledge apply beyond the executions already
tried. A lint rule turns a recurring review comment into an artifact gate. A
type propagates a domain distinction through every caller. A codebase analysis
follows an invariant across functions. A contract, model, or proof establishes
a bounded proposition under stated assumptions. Each mechanism preserves part
of what the project has learned for code not yet written.

Change closes the cycle. Small steps let us understand what an edit was meant
to improve and what it actually changed. Hard gates keep the next edit from
silently spending that gain. Checkable boundaries make consequential effects
and decisions possible to replace and test in isolation. When the theory itself
changes, the migration carries the new concept through data, interfaces,
observations, tests, specifications, and ownership.

No chapter supplies a final certificate. A reproducible program may be wrong;
a complete trace may observe the wrong facts; a precise specification may
describe an unwanted system; a test suite may search the wrong cases; a proof
may establish the wrong proposition. The cycle works because a failure can
revise any of these layers. Patch the implementation when the implementation
is wrong. Revise the specification when it omitted a distinction. Change the
architecture when the needed experiment is impossible. Change the project
when its process suppresses bad news.

## The human work {.unnumbered}

Agents can participate in every step. They can search a repository, extract a
state machine, build instrumentation, generate cases, minimize failures,
construct a model, propose a migration, and repair the code. Their speed is
the reason these mechanisms matter, not a reason to remove the person from the
cycle.

The engineer decides which outcome deserves attention, which promise must hold
in every admitted case, what evidence is independent enough, which uncertainty
is acceptable, and whether a surprising result reveals a bug or a mistaken
idea of the product. That work requires operational agency to inspect and
change the system, epistemic agency to develop a defensible explanation, and
normative agency to decide what the system should become.

Human-readable code remains important even when humans type little of it. Code
is one of our most exact media for thought. So are the schemas, policies, tests,
models, traces, and interfaces around it. They let people make intentions
durable and inspect what the machines have produced. A system that can only be
changed is not a system we control.

Responsibility follows real authority. It does not disappear into the LLM or
fall automatically on the last person who clicked Approve. The people who
choose the agent's capabilities, acceptance process, deadline, deployment
boundary, and response own those choices. Being responsible does not require
claiming to have read every line. It requires the ability to state what the
system is supposed to do, show how the process can expose important
contradictions, and stop when the project is learning the wrong lesson.

This book covers only part of software engineering. Security, privacy,
operations, product design, organizations, economics, law, and domain expertise
remain real work. The methods here connect those concerns to artifacts a large
project can preserve: a privacy requirement becomes a dataflow rule and a
deletion test; an operational concern becomes an event and rollback threshold;
a compatibility promise becomes a replay corpus; an uncertain product choice
becomes a reversible experiment with an owner.

Code has become cheap. Coherent improvement has not. The product of software
engineering is not merely a working artifact today, but a system and process
that can become better tomorrow without escaping human understanding and
intent.
