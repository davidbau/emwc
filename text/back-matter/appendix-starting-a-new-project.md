# Appendix: Starting a New Project

Discipline is cheapest on the first day, before users and accidental APIs.
An agent can still generate thousands of lines before the project decides
what success means. The project first needs a way to identify an artifact,
run an experiment, reject a change, and assign authority. If you settle those
questions early, the first generated code enters a
process that can learn. If you postpone them, its volume becomes the reason
they feel expensive.

**A one-page brief** needs discriminating claims. “Help instructors manage
courses” says little. “A student sees exactly the published assignment, and
each publication is attributable and reversible” gives an implementation
properties to prove. The brief also names who bears failures and who may stop
a release.

**Three commands** work from a fresh checkout. `setup` verifies the pinned
environment. `check` is the cheap gate for each change.

`test` runs broader integration, property, replay, and fuzz searches. The
cheap gate belongs in a neutral environment. You should be able to hand those
names to a new person or agent without also handing over the state of your
laptop.

**One narrow vertical slice** crosses the real architectural boundaries while
doing little. It accepts a request, validates and stores one record, emits an
event, and reverses the action. Its clock, randomness, and acceptance
observation are explicit. A wide scaffold without an end-to-end oracle is a
large proposal, not a start.

**The agent contract** is a short operating agreement backed by the
repository. It names the completion check, protected tests, domain policy,
dependency rules, and authority boundaries. An instruction to use an
injected clock is fiction until the architecture exposes one. Write only
rules the project can enforce or make visible.

**Production and acceptance** need separate authority. Public tests can live
beside the code, while a protected test, restricted replay, or independent
deployment criterion remains outside the producing session. A change record
names the claim, evidence, uncertainty, and containment.

**A captured run** includes source, toolchain, inputs, structured events, and
artifact hashes. A failure prints its replay command. An uncaptured dependency
is then a named limit rather than a lost excuse. The first time replay fails,
you have found a hidden input. Capturing it turns
that discovery into part of the project.

**The first release** has an artifact digest, separate configuration, and
provenance. The tested object is the promoted object. An owner, restoration
path, limited rollout, and stop threshold precede its first external effect.

**An existing project** can begin with one painful change path. One build
command, captured failure, semantic event, protected claim, and independent
release gate create a foothold. The path is ready when a new engineer can
make one bounded change and name its artifact, experiment, acceptance,
uncertainty, and owner. With a coding agent, large is what happens next.
