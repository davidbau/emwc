# Appendix: Starting a New Project

The first day of a project is when engineering discipline is cheapest. There
are no users to migrate, no accidental API to preserve, and no thousand-file
test suite whose twelve-minute startup everybody has learned to tolerate.

It is also when a coding agent can create the most confusion. Ask for “a
service that does X” and an agent can supply a framework, directory hierarchy,
database, deployment configuration, and several thousand lines before the
project has decided what a successful run means.

Begin with a compact. Establish how the project identifies an artifact, runs
an experiment, rejects a bad change, records evidence, and assigns authority.
Then generate.

This appendix gives one starting sequence. The commands and directories are
examples, not a new universal build system. Change the names to fit the
language and deployment environment, but preserve the contracts.

## Before the first implementation

Write a one-page project brief with these headings:

```text
Purpose       What condition in the world should this system create?
Users         Who acts through it, operates it, and bears its failures?
Boundary      Which systems, data, and decisions are inside and outside?
Claims        Which properties must be true even in the first prototype?
Consequences  What can lose money, privacy, durable data, access, or safety?
Experiment    What is the smallest end-to-end behavior we can run and judge?
Owner         Who decides scope, accepts risk, and may stop a release?
```

Do not fill the page with a product vision. Write discriminating statements.
“Help instructors manage courses” says little. “An instructor can publish one
of two prepared assignments to a test course; a student sees exactly the
published version; every publication is attributable and reversible” gives
the first implementation three concrete properties to prove.

Name the system's first trust boundaries. Which callers are authenticated?
Which data are private? Which external responses are untrusted? Which action is
irreversible? CISA's Secure by Design guidance assigns producers three duties:
own customer security outcomes, disclose defects and progress candidly, and put
leadership behind both commitments. Secure behavior should be the default, not
configuration homework transferred to the user.[^secure-design] The page does
not replace a threat model; it keeps generated architecture from settling
authority questions by accident.

## Give the repository a shape

Create a small version-controlled skeleton before asking an agent for the
vertical slice:

```text
README.md                 purpose and the three commands
AGENTS.md                 local operating rules for coding agents
docs/
  claims.md               important claims, owners, and evidence
  decisions/              durable architectural decisions and migrations
spec/                     schemas, protocols, policies, state models
src/                      product implementation
tests/
  unit/                   fast local examples and properties
  integration/            real boundaries under controlled conditions
  replay/                 versioned incidents and recorded sessions
fixtures/                 small, reviewed test data
tools/
  setup                    construct or verify the development environment
  check                    cheap deterministic acceptance gate
  test                     broader behavioral search
  capture                  collect a reproducible run bundle
.ci/                      neutral build and acceptance configuration
```

Do not create empty directories merely to look complete. Separate artifacts
that serve different purposes. A policy in `spec/` is easier to protect than a
policy scattered among generated handlers. A replay corpus has different
review and privacy requirements from source. Decision records should explain
choices whose rationale cannot be recovered from the current code.

The `README` should let a new person or fresh agent answer four questions in a
minute:

1. What does this project do?
2. How do I construct its environment?
3. What command must pass before a change is acceptable?
4. Where is the evidence from a failed run?

If the answers live only in the conversation that created the repository,
they are already lost.

## Establish three commands

The interface to a project should be smaller than its toolchain. Start with
three commands that work from a fresh checkout.

`tools/setup` constructs or verifies the development environment. It should
check exact runtime and package-manager versions, install from a lock, and
report missing external prerequisites. Avoid silently using whatever compiler
or database happens to be on the machine.

`tools/check` is the cheap gate for every change. A sensible first version
runs formatting verification, parsing, type checking or linting, unit tests,
schema validation, a generated-file consistency check, and a scan for obvious
secrets. It returns nonzero on failure and does not rewrite the worktree.

`tools/test` performs broader searches: integration tests, properties,
replays, fuzzing budgets, migration rehearsal, and perhaps performance smoke
tests. Expensive or environment-specific suites can be selected by explicit
flags, but the default should still say what it did not run.

Fowler's continuous-integration practice asks each developer to integrate with
the mainline at least daily, with every integration verified by an automated,
self-testing build.[^app-ci] Agents make the small command interface more
valuable because every session can invoke the same contract without learning
the incidental tool sequence behind it.

Run `tools/check` in a neutral continuous-integration environment on every
proposed change. Keep its fast path fast. A gate that developers cannot run or
that takes longer than the work it checks will acquire bypasses. Put slow
searches on a named schedule or release path and record their most recent
result.

There are two levels of reproducibility here. First, a developer must be able
to repeat the same project experiment. For released artifacts, aim at the
stronger Reproducible Builds definition: the same source, build environment,
and instructions allow another party to recreate bit-for-bit identical
outputs.[^repro-build] Not every project reaches that property on day one, but
the project should identify the source, environment, and instructions from day
one.

## Build one narrow vertical slice

The first implementation should cross the real architectural boundaries while
doing almost nothing. For the course example it might be:

```text
authenticated instructor request
    -> validate one assignment schema
    -> store one versioned publication
    -> read it through the student interface
    -> emit publication and read events
    -> reverse the publication
```

Do not begin by generating every entity in the domain. The slice exists to
test the project's theory: identity, authority, data representation, state
transition, observation, and rollback.

Before asking the agent to build it, specify the acceptance observation. It
could be a test over the public API plus a semantic event trace:

```text
publication_created course=C assignment=A version=V actor=I
publication_read    course=C assignment=A version=V actor=S
publication_reverted course=C assignment=A version=V actor=I
```

The identifiers and vocabulary matter more than the log format. They make it
possible to ask whether the student saw the same version the instructor
published. Avoid timestamps as the primary identity. Pass a clock and random
source into the slice, use a fixed starting state, and capture their values.

Require the agent to make this slice pass `tools/check` before expanding it.
The first green vertical slice is the seed of the project's engineering
system. A wide generated scaffold with no end-to-end oracle is merely a large
proposal.

## Write the agent contract

An agent instruction file is a maintained operating agreement, not a long
prompt intended to make the model sound conscientious. Keep it short enough
to be loaded and followed. Include facts that apply to nearly every change:

```markdown
# Project rules

- Run `tools/check` before reporting a code change complete.
- Preserve the claims in `docs/claims.md`; if a request conflicts, stop and
  explain the conflict.
- Put domain policy in `spec/`, not in transport handlers.
- Use the injected clock and random source. Do not read ambient time or
  randomness in domain logic.
- Do not edit `tests/acceptance-private/`, release credentials, or production
  configuration.
- Do not add a dependency without stating why existing facilities are
  insufficient and updating the lock.
- Do not deploy, migrate production data, or weaken a check without explicit
  approval.
- Preserve the run bundle and first failing observation when diagnosing a
  nondeterministic failure.
```

Only include rules the repository actually supports. An instruction to “use
the injected clock” is fiction until the architecture exposes one. A demand to
run `tools/check` is fiction if the command is flaky. The instruction file and
the project mechanism should be reviewed together.

Give agents the least authority needed for the current task. A local
implementation session normally needs source access, an isolated process
environment, and perhaps a test database. It does not need production
credentials or broad network access. OWASP's current secrets guidance favors
short-lived, least-privilege, revocable credentials, automated rotation, and
keeping plaintext secrets out of logs.[^secrets] These properties are
especially important for an agent because tool output becomes transcript and
may be copied into several systems.

State stop conditions. An agent should stop when a request conflicts with an
important claim, a required check cannot run, a destructive operation is
needed, an acceptance artifact would have to be weakened, or the task crosses
an unnamed authority boundary. “Be careful” is not a stop condition.

## Separate production from acceptance

Put public tests near the code. They explain behavior and give the builder a
fast correction loop. Do not let those tests become the only judge.

Create at least one acceptance surface the producing session cannot alter. On
a student project this can be a protected test directory or a course service.
On a production system it may include an independent policy query, a replay
corpus with restricted cases, a security review, a shadow comparison, or
deployment criteria owned by another team.

Keep the separation narrow and intentional. Secret tests are poor substitutes
for clear requirements, and a giant hidden suite makes failures mysterious.
Protect the few cases or judges whose independence matters, expose useful
failure categories, and return accepted counterexamples to the public corpus
after they have served their held-out purpose.

Write the initial change contract into the pull-request or change template:

```text
Claim:
  What should be true after this change?

Evidence:
  Which commands, cases, traces, measurements, or reviews support it?

Boundaries:
  Which interfaces, data, dependencies, and claims changed?

Uncertainty:
  What was not run, observed, or established?

Containment:
  How is the change limited, monitored, and reversed?
```

Chapter 26 calls this record a small release warrant. For a local refactor,
each answer may be one line. Consequential changes require stronger evidence,
not more adjectives.

## Capture a run, not a screenshot

From the first end-to-end execution, make `tools/capture` produce a run bundle:

```text
runs/<run-id>/
  manifest.json       source revision, dirty-state hash, toolchain, platform
  inputs/             request, seed, clock, fixtures, selected configuration
  events.jsonl        structured semantic events
  stdout.txt
  stderr.txt
  result.json         exit status, assertions, measurements, artifact hashes
```

Redact secrets and personal data before storage. Define retention and access
for real-user inputs. A run identifier should be content-derived or otherwise
stable; a wall-clock directory name alone cannot tell whether two bundles
describe the same experiment.

On failure, print one command that replays the bundle. If replay is not yet
possible because an external service or schedule was not captured, the bundle
should say so. That missing input is a concrete next engineering task.

The event schema will change. Version it. Preserve raw evidence needed to
interpret old runs, and provide migration or multiple readers rather than
silently reusing a field name with new meaning.

## Make the first release identifiable

Do not rebuild separately for test, staging, and production. Build an artifact,
identify it by a cryptographic digest, test that artifact, and promote the same
object through environments while supplying separately identified
configuration.

Record provenance: source revision, build instructions, builder identity,
dependencies, and resulting digest. In SLSA 1.2's Build Track, Level 1 means
provenance exists; Level 2 adds signed provenance from a hosted build platform;
Level 3 hardens that platform against interference between builds and hides
signing material from build steps.[^app-slsa] Start with the record, then add
tamper resistance as the consequence demands.

Before the first production action, require:

- a named owner and on-call path;
- a versioned configuration with secure defaults;
- a tested backup, migration, or restoration path for durable state;
- a limited rollout or preview boundary;
- observations tied to the claims being released;
- explicit thresholds for continue, rollback, and escalation; and
- confirmation that the rollback mechanism still works with the new state.

A rollback flag is not a rollback plan if the release performs an irreversible
schema conversion. A dashboard is not monitoring if nobody has decided which
change in it should stop rollout.

## When the project already exists

Most engineering work does not start in an empty repository. Do not halt a
living system until it conforms to this appendix.

Choose one change path with recurring pain. Wrap its existing build in a
single command. Capture one troublesome execution. Add one semantic event.
Protect one important claim with a check. Put one independent acceptance gate
in front of its release. Then require every future change along that path to
improve at least one of the build, replay, observation, or acceptance
mechanisms without weakening the others.

Measure the cost. A new gate may need caching or narrower scope. A replay may
expose personal data that requires access control and expiration. Pinning a
toolchain creates an owner for upgrades. Structured events create schema and
storage obligations. These are not reasons to abandon the mechanisms; they are
part of installing them honestly.

The setup is complete enough when a fresh engineer or agent can make one
bounded change and answer:

1. What did I intend to change?
2. What artifact did I produce?
3. What experiment did I run?
4. What important evidence accepted it?
5. What remains uncertain?
6. Who is authorized to proceed or stop?

Do not wait for the repository to become large before supplying those answers.
With a coding agent, large is what happens next.

## Notes

[^secure-design]: CISA, NSA, FBI, and international partners, *Shifting the
    Balance of Cybersecurity Risk: Principles and Approaches for
    Security-by-Design and Default* (2023),
    <https://www.cisa.gov/sites/default/files/2023-06/principles_approaches_for_security-by-design-default_508c.pdf>.

[^app-ci]: Martin Fowler, “Continuous Integration” (2006),
    <https://martinfowler.com/articles/continuousIntegration.html>.

[^repro-build]: Reproducible Builds project, “Definitions,”
    <https://reproducible-builds.org/docs/definition/>.

[^secrets]: OWASP, “Secrets Management Cheat Sheet,”
    <https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html>.

[^app-slsa]: SLSA 1.2, “Build Track,”
    <https://slsa.dev/spec/v1.2/build-track-basics>.
