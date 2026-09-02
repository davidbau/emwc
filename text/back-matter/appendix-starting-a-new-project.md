# Appendix: Starting a New Project

The first day is when discipline is cheapest. There are no users to migrate
and no accidental API to preserve. It is also when an agent can create the
most confusion: ask for “a service that does X” and it will supply a
framework, a database, and several thousand lines before the project has
decided what a successful run means. Establish how the project identifies
an artifact, runs an experiment, rejects a bad change, and assigns authority.
Then generate.

**Write a one-page brief** with discriminating statements, not a product
vision. “Help instructors manage courses” says little. “An instructor can
publish one of two prepared assignments to a test course; a student sees
exactly the published version; every publication is attributable and
reversible” gives the first implementation three properties to prove. Name
who bears the failures, which actions are irreversible, and who may stop a
release.

**Establish three commands** that work from a fresh checkout. `setup`
constructs or verifies the environment from pinned versions. `check` is the
cheap gate for every change: formatting, types, unit tests, schema
validation, a generated-file consistency check, and a secret scan, returning
nonzero on failure. `test` runs the broader searches: integration, properties,
replays, fuzzing budgets. Run `check` in a neutral CI environment on every
change, and keep it fast, because a gate slower than the work it checks will
acquire bypasses.

**Build one narrow vertical slice** that crosses every real architectural
boundary while doing almost nothing: an authenticated request, one validated
record, one versioned write, one read through the other interface, one
semantic event, one reversal. Specify its acceptance observation before
asking the agent to build it. Pass a clock and a random source in. Require
the slice to pass `check` before expanding it. A wide scaffold with no
end-to-end oracle is a large proposal, not a start.

**Write the agent contract** as a short operating agreement, not a prompt
meant to make the model sound conscientious. Run `check` before reporting a
change complete. Put domain policy in `spec/`, not in handlers. Use the
injected clock. Do not edit the protected acceptance tests, add a dependency
without saying why, or weaken a check without approval. Stop when a request
conflicts with a stated claim or crosses an unnamed authority boundary.
Include only rules the repository actually supports; an instruction to use
the injected clock is fiction until the architecture exposes one.

**Separate production from acceptance.** Keep public tests beside the code.
Create at least one acceptance surface the producing session cannot alter,
whether a protected test directory, a replay corpus with restricted cases,
or deployment criteria owned by someone else. Put a change contract in the
pull-request template: the claim, the evidence, the boundaries changed, the
uncertainty, and the containment.

**Capture a run, not a screenshot.** From the first execution, a `capture`
command should produce a bundle with a manifest of the source revision and
toolchain, the inputs including seed and clock, the structured events, and
the result with artifact hashes. On failure, print the one command that
replays it. If replay is not yet possible because a dependency was not
captured, say so; that missing input is the next task.

**Make the first release identifiable.** Build once, record the digest,
test that object, promote the same object with separately identified
configuration, and record provenance. Before the first production action,
require a named owner, a tested restoration path for durable state, a
limited rollout boundary, and explicit thresholds for continue, roll back,
and escalate.

**When the project already exists**, do not halt it until it conforms.
Choose one change path with recurring pain. Wrap its build in one command,
capture one troublesome execution, add one semantic event, protect one claim
with a check, and put one independent gate in front of its release. Then
require every future change along that path to improve one of those
mechanisms without weakening the others. The setup is complete enough when a
fresh engineer or agent can make one bounded change and say what they
intended, what artifact they produced, what experiment they ran, what
accepted it, what remains uncertain, and who may proceed. Do not wait for
the repository to become large. With a coding agent, large is what happens
next.
