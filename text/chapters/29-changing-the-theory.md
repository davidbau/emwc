# Chapter 29: Changing the Theory

Maintenance is often described as changing code after it has been delivered.
That definition makes it sound like janitorial work performed after the real
design is over. In a useful system, the design is never over.

Users build practices around the software. Data accumulates. Other systems
depend on behavior that was once an implementation detail. Laws change.
Attackers learn. Hardware and libraries move. The program changes the world in
which its next version must operate.

Lehman's studies of software evolution focused on programs embedded in a
real-world activity and judged by how well they fit it. He observed continuing
pressure to change and increasing complexity unless work is done to reduce it.
The evolution process is a feedback system, not a sequence of isolated feature
requests.[^lehman] These were empirical claims with a defined scope, not laws
that every repository must obey. They remain a good description of why a
successful system cannot be frozen.

## The maintained object is larger than the code

Peter Naur argued that programming builds a theory in the minds of the
programmers: an account of how the problem maps into execution, why this
mapping was chosen, and how to answer new questions about it. Program text and
documentation are products of that theory, not complete containers for it.[^ch28-naur]

When maintenance is easy, the requested change fits the existing theory. Add a
new payment method behind the payment interface. Add another token to the
parser's declared grammar. Extend a state machine with a transition whose
meaning is already clear.

When maintenance is hard, the request contradicts the theory. Perhaps an
“account” was modeled as one person but must now represent an organization.
Perhaps ordering was assumed local but is now distributed. Perhaps an offline
game loop was spread through the code and must now wait for asynchronous input.
Patches can disguise the contradiction for a while. Each patch makes the next
one harder because two explanations of the system are now present.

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

Large projects often pretend a theory change is a repair because “bug fix” is
easier to approve. They pretend a rewrite is a behavior-preserving migration
while adding new features. Name the change honestly. Otherwise the tests keep
enforcing old meaning while the implementation quietly pursues new meaning.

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

Google's 32-bit-to-64-bit identifier migration illustrates the scale of this
work. A 2025 report describes 39 migrations completed by three migration
engineers through 595 code changes, involving 306 reviewers in 149 teams across
12 time zones. Static infrastructure located and categorized references; an
LLM generated many edits; validations ran from cheap checks to regression
tests; developers investigated the results; code owners accepted them. The two
largest migrations received slower production rollouts.[^ch28-google]

The reported automation is substantial, but the organizational structure is
the case study. The LLM did not make ownership, validation, or rollout vanish.
It made thousands of local edits cheap enough that discovery, coordination,
and closure became the visible work.

## Change by routing, not proclamation

When old and new theories must coexist, find a seam at which behavior can be
routed. Intercept an event, introduce an adapter, add a versioned read path, or
place a facade in front of the old system. Move one capability or population at
a time and compare behavior.

Fowler used the growth of a strangler fig as a metaphor for replacing a legacy
application gradually around its edges. The alternative to a single cutover is
valuable because it delivers partial results and supplies evidence before the
old system disappears.[^strangler] The metaphor is not a complete method. Data
ownership, cross-system transactions, latency, and duplicated policy can make
the coexistence period harder than either endpoint.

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

Do not infer from one exception that the architecture must be replaced. First
instrument the disagreement and test a simpler theory on a narrow path. But set
a stop condition. If a bounded investigation repeatedly finds that the
compatibility mechanism carries the domain's real behavior, promote that
behavior into the model or change the model.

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

FoundationDB's team reports that deterministic simulation gave it confidence
to perform ambitious ground-up rewrites of major subsystems.[^ch28-fdb] The
simulator did not prove the new design equivalent in every respect. It preserved
a severe environment, randomized histories, assertions, recovery conditions,
and reproducible failures while implementation changed. The rewrite therefore
retained an executable failure environment instead of relying only on a blank
editor and a feature list.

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

Keep the old repository available for archaeology, but do not let generated
summaries silently turn every old behavior into a requirement. Some behavior
was a bug; some was an epicycle; some was a compatibility promise. A person
with authority must decide which is which.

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
