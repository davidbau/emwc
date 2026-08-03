# Chapter 29: Changing the Theory

Maintenance is often defined as changing delivered code, as though design had
ended. In a useful system, it has not.

Users build practices around the software. Data accumulates. Other systems
depend on behavior that was once an implementation detail. Laws change.
Attackers learn. Hardware and libraries move. The program changes the world in
which its next version must operate.

Lehman called software that models and changes a real activity an *E-type*
program, distinguishing it from a program that simply implements a formal
specification. His first two laws said that an E-type program must continually
change or become less useful, and that repeated change increases complexity
unless work deliberately reduces it.[^lehman] These were statistical
observations of established systems and organizations, not laws of every
repository. They describe evolution as feedback among code, users, practices,
management, and the changing world—not a queue of isolated feature requests.

## The maintained object is larger than the code

Peter Naur argued that programming builds a theory in the minds of the
programmers: an account of how the problem maps into execution, why this
mapping was chosen, and how to answer new questions about it. Program text and
documentation are products of that theory, not complete containers for it.[^ch28-naur]

Easy maintenance fits the existing theory: add a payment method behind its
interface or a declared transition to a state machine.

Hard maintenance contradicts it: an “account” modeled as one person must become
an organization; local ordering becomes distributed; an offline game loop must
wait for input. Patches can conceal the conflict while leaving two explanations
in the code.

The maintained object includes at least:

- executable code and persistent data;
- public and accidental compatibility commitments;
- tests, models, replay histories, and operational expectations;
- deployment, repair, and support procedures;
- the vocabulary in schemas, APIs, dashboards, and conversations; and
- the theory held by the people responsible for changing it.

A migration that updates code but not these connected artifacts is incomplete.

## Identify which kind of change you are making

Before editing, distinguish four cases.

A **repair** makes the implementation conform to an accepted claim. A
**migration** changes representation, dependency, or interface while intending
to preserve selected behavior. A **theory change** revises the domain model or
the promises themselves. A **rewrite** replaces substantial implementation,
usually while combining the other three.

The labels affect evidence. A repair should make a prior failing case pass. A
migration needs an inventory, correspondence between old and new, compatibility
stages, and completion criteria. A theory change requires a human decision
about which old behaviors cease to be authoritative. A rewrite needs a source
of truth outside the implementation being discarded.

Calling a theory change a bug fix leaves tests enforcing the old meaning while
implementation pursues the new one. Name the change honestly.

## A migration is an inventory plus a closing argument

Changing an API declaration is easy. Knowing every place that carries its old
meaning is the work.

Build a migration inventory from more than text search: symbol references,
type errors, runtime use, data queries, generated code, configuration, external
clients, dashboards, documentation, and owners. Categorize each item as must
change, already compatible, false positive, blocked, or deliberately retained.
Make the inventory a query that can be rerun as the codebase changes.

Then define the closing argument. The old path can be removed when:

- no supported producer emits the old representation;
- existing data has been migrated and reconciled;
- runtime telemetry shows no supported consumer using it for a full declared
  window;
- static rules forbid new uses;
- compatibility and rollback obligations have expired; and
- the owning teams accept the result.

Google's migration of identifiers from 32 to 64 bits illustrates the scale.
A nightly analysis found direct and indirect references, categorized them, and
repeated until no unmigrated references remained. An LLM proposed edits in
Java, C++, Python, and other languages; cheap validation rejected irrelevant or
malformed edits before regression tests. Developers inspected every change and
sent it to the owning team through normal code review.[^ch28-google]

Over twelve months, three migration engineers completed 39 identifier
migrations through 595 submitted changes, involving 306 reviewers in 149 teams
and 12 time zones. The LLM touched 74.45 percent of submitted changes and made
69.46 percent of measured edits; the developers estimated a 50 percent time
reduction. Large files exceeded the context window, Dart support was weaker,
and hallucinated reformatting or comments required manual work. The two widest
migrations still needed slow, owner-managed production rollouts that the tool
did not automate.

The reported automation is substantial, but the organizational structure is
the case study. The LLM did not make ownership, validation, or rollout vanish.
It made thousands of local edits cheap enough that discovery, coordination,
and closure became the visible work.

## Change by routing, not proclamation

When old and new theories must coexist, find a seam at which behavior can be
routed. Intercept an event, introduce an adapter, add a versioned read path, or
place a facade in front of the old system. Move one capability or population at
a time and compare behavior.

Fowler's 2004 *strangler fig* essay proposed growing a replacement around the
edges of a legacy application instead of waiting for one cutover. Event
interception routes one capability at a time to the new system, so each release
can deliver value and produce evidence while the old behavior remains
available.[^strangler] The essay was deliberately a metaphor, not a complete
method: data ownership, cross-system transactions, latency, and duplicated
policy can make coexistence harder than either endpoint.

Give that period a design. State which system is authoritative for each entity
and operation. Avoid unbounded two-way synchronization. Record how discrepancies
are reconciled. Put dates and owners on the removal work. Migration code is
production code, but it should not become the permanent place where neither
theory quite wins.

## Recognize epicycles

An epicycle is compensating machinery that preserves a mistaken explanation.
The first adapter may be a prudent compatibility layer. The fifth condition in
the adapter may reveal that the abstraction is false.

Look for these symptoms:

- each new case requires another ordering exception or special flag;
- comments explain why observed evidence should not be believed;
- deleting a workaround reveals many failures that nobody can justify;
- the same concept has different names and partial representations throughout
  the call graph;
- fixes restore the score without fixing the earliest divergence; and
- agents repeatedly rediscover a prohibited design because the code itself
  teaches it.

Instrument exceptions and test a simpler theory on a narrow path. If the
compatibility mechanism repeatedly carries the domain's real behavior, promote
that behavior into the model or replace the model.

Cleanup is part of the change, not optional polish. Remove obsolete flags,
dual writes, adapters, translations, suppressions, names, and documentation.
Run rules that keep them from returning. Cleanup leaves one coherent
explanation instead of several fossilized ones; the line count is incidental.

## When a rewrite is justified

A rewrite discards accumulated defects and also accumulated knowledge. It
often begins with an unfair comparison: the old system must handle every ugly
production case, while the new one is elegant because it handles only the
cases its designers remembered.

Prefer incremental replacement when the old system can supply useful behavior,
when interfaces permit routing, and when the new theory can be introduced in
stages. Consider a rewrite when the central representation or execution model
is wrong, every change pays pervasive translation cost, safe seams cannot be
created, and strong evidence exists outside the code.

FoundationDB's team reports that simulation made ground-up subsystem rewrites
practical.[^ch28-fdb] Early FoundationDB relied on ZooKeeper for coordination;
after real fault injection exposed two independent ZooKeeper defects around
2010, the team replaced it with a new Paxos implementation in its own simulated
Flow runtime. The simulator did not prove equivalence, but it preserved
randomized histories, assertions, recovery conditions, and reproducible faults
while the implementation changed. No production defect in the replacement had
been reported when the 2021 account was written.

The cost calculation should include parallel operation, data movement, hidden
compatibility, retraining, operational procedures, incident risk, and the time
until the old system is actually gone. “An agent can regenerate the code in a
week” estimates only one small term.

## Distill and reboot

In the first large NetHack JavaScript port, a false explanation of asynchronous
ordering spread into the game loop, helpers, arguments, comments, and variable
names. Removing the central workaround did not remove the idea. Agents learned
it again from the remaining code. After more than 200,000 lines had
accumulated, I restarted.[^ch28-teleport]

Restarting was the cheap part. Before restarting, I spent days extracting
debugging discoveries, sound architectural decisions, coding conventions,
tests, and the lesson about game-loop ordering. The new project began with the
reference C implementation, deterministic sessions, and knowledge purchased by
the failure.

Call this **distill and reboot**. Distillation should produce concrete assets:

1. accepted and rejected theories, with the evidence that separated them;
2. domain vocabulary, schemas, state machines, and invariants;
3. reference traces, minimized failures, held-out cases, and comparators;
4. environmental and compatibility assumptions;
5. dependency and ownership decisions;
6. a thin executable skeleton that demonstrates the new architecture; and
7. an explicit list of old behavior that will not be preserved.

Keep the old repository for archaeology, but do not let a summary make every
old behavior a requirement. An authorized person must distinguish bugs,
epicycles, and compatibility promises.

LLMs make rebooting newly plausible because implementation can be regenerated
quickly. They also make it newly dangerous because the same prompt and examples
can regenerate the same misconception at greater scale. Change the information
diet, executable evidence, and architecture before asking for new code.

Replays, gates, compatibility layers, and migration records make a large change
inspectable. They do not decide who may reject the old theory, what ought to
replace it, or who remains responsible after every automated check passes.
Part VIII returns to those human decisions.

## Notes

[^lehman]: Meir M. Lehman, “Programs, Life Cycles, and Laws of Software
    Evolution,” *Proceedings of the IEEE* 68, no. 9 (1980), pp. 1060–1076,
    <https://gwern.net/doc/cs/1980-lehman.pdf>.

[^ch28-naur]: Peter Naur, “Programming as Theory Building,” *Microprocessing and
    Microprogramming* 15 (1985), pp. 253–261,
    <https://gwern.net/doc/cs/algorithm/1985-naur.pdf>.

[^ch28-google]: Celal Ziftci et al., “Migrating Code At Scale With LLMs At Google,”
    *FSE 2025*, <https://arxiv.org/abs/2504.09691>.

[^strangler]: Martin Fowler, “Original Strangler Fig Application” (2004),
    <https://martinfowler.com/bliki/OriginalStranglerFigApplication.html>.

[^ch28-fdb]: Jingyu Zhou et al., “FoundationDB: A Distributed Unbundled
    Transactional Key Value Store,” *SIGMOD 2021*,
    <https://doi.org/10.1145/3448016.3457559>.

[^ch28-teleport]: David Bau, “The Teleport Contest,” especially “Why I Restarted the
    Project,” <https://mazesofmenace.ai/announcement/>.
