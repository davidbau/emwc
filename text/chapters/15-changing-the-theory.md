# Chapter 15: Changing the Theory

Maintenance is often defined as changing delivered code, as though design
had ended. In a useful system it has not. Users build practices around the
software. Other systems come to depend on behavior that was once an
accident. Laws change, attackers learn, and the program changes the world in
which its next version must operate. Lehman's first law was that a program
which models a real activity must keep changing or become less useful, and
his second was that repeated change increases complexity unless work is
spent reducing it.[^lehman]

Naur's theory, from Chapter 6, says what the maintained object is. Easy
maintenance fits the existing theory: add a payment method behind its
interface, add a declared transition to a state machine. Hard maintenance
contradicts it: an account modeled as one person must become an
organization; a local ordering becomes distributed; a game loop that never
waited must wait for input. Patches can conceal the conflict while leaving
two explanations in the code.

## Name the kind of change

Before editing, decide which of four things you are doing. A **repair**
makes the implementation conform to an accepted claim. A **migration**
changes representation, dependency, or interface while preserving selected
behavior. A **theory change** revises the domain model or the promises
themselves. A **rewrite** replaces substantial implementation, usually
combining the other three.

The label determines the evidence. A repair should make a previously
failing case pass. A migration needs an inventory, a correspondence between
old and new, and a closing argument. A theory change requires a human
decision about which old behaviors stop being authoritative. Calling a
theory change a bug fix leaves the tests enforcing the old meaning while the
implementation pursues the new one.

## A migration is an inventory plus a closing argument

Changing an API declaration is easy. Knowing every place that carries its old
meaning is the work. Build the inventory from more than text search: symbol
references, type errors, runtime use, data queries, generated code,
configuration, external clients, dashboards, owners. Then define when the
old path may be removed: no supported producer emits the old form, existing
data has been migrated and reconciled, telemetry shows no consumer using it
for a full declared window, and a static rule forbids new uses.

Google's migration of identifiers from 32 to 64 bits shows the shape at
scale.[^google] A nightly analysis found direct and indirect references and
repeated until none remained. An LLM proposed edits across Java, C++, and
Python; cheap validation rejected malformed ones before the regression
tests; developers inspected every change and sent it to the owning team
through ordinary review. Over twelve months, three migration engineers
completed 39 identifier migrations through 595 changes involving 306
reviewers in 149 teams. The LLM touched about three quarters of the changes
and made about seven tenths of the edits, and the developers estimated a
fifty percent saving in time. The two widest migrations still needed slow,
owner-managed production rollouts that the tool did not automate. The model
did not make ownership, validation, or rollout disappear. It made thousands
of local edits cheap enough that discovery, coordination, and closure
became the visible work.

When old and new theories must coexist, route rather than proclaim.
Intercept an event, add a versioned read path, put a facade in front of the
old system, and move one capability at a time while comparing behavior.
State which system is authoritative for each entity. Put dates and owners on
the removal, because migration code that neither theory quite wins is the
most expensive place to live.

## Recognize epicycles

An epicycle is compensating machinery that preserves a mistaken
explanation. The first adapter may be a prudent compatibility layer. The
fifth condition inside it is evidence that the abstraction is false. The
symptoms are recognizable: each new case needs another ordering exception;
comments explain why the observed evidence should not be believed; deleting
a workaround reveals many failures nobody can justify; fixes restore the
score without touching the earliest divergence; and agents keep
rediscovering a prohibited design because the code itself teaches it.

A rewrite discards accumulated defects and accumulated knowledge together,
and it usually starts from an unfair comparison: the old system handles
every ugly production case while the new one is elegant because it handles
only the cases its designers remembered. Prefer incremental replacement when
the old system can supply useful behavior and the interfaces permit routing.
Consider a rewrite when the central representation is wrong, every change
pays a translation cost, no safe seam can be created, and strong evidence
exists outside the code. FoundationDB's replacement of ZooKeeper, in
Chapter 11, is the model: the simulator preserved the histories, invariants,
and reproducible faults while the implementation changed underneath them.

## Distill and reboot

In my first large NetHack port, a false explanation of asynchronous ordering
spread into the game loop, its helpers, its arguments, its comments, and its
variable names. Removing the central workaround did not remove the idea.
Agents learned it again from the code that remained. After more than
200,000 lines had accumulated, I started over.[^teleport-restart]

Restarting was the cheap part. Before restarting, I spent days extracting
what the failure had purchased: the debugging discoveries, the architectural
decisions that had been sound, the coding conventions, the tests, and the
lesson about game-loop ordering. The new project began with the reference C
implementation, the deterministic sessions, and that knowledge.

Call this distill and reboot. The distillation should produce concrete
assets: the theories accepted and rejected, with the evidence that separated
them; the domain vocabulary, schemas, and invariants; the reference traces,
minimized failures, and comparators; the dependency and ownership decisions;
a thin skeleton demonstrating the new architecture; and an explicit list of
old behavior that will not be preserved. Keep the old repository for
archaeology, but do not let a summary of it turn every old behavior into a
requirement.

LLMs make rebooting newly plausible, because implementation can be
regenerated in days. They also make it newly dangerous, because the same
prompt and the same examples will regenerate the same misconception at
greater scale. Change the evidence and the architecture before asking for
new code.

## Source notes

[^lehman]: Meir M. Lehman, [“Programs, Life Cycles, and Laws of Software
    Evolution”](https://gwern.net/doc/cs/1980-lehman.pdf), *Proceedings of
    the IEEE* 68(9), 1980.

[^google]: Celal Ziftci et al., [“Migrating Code At Scale With LLMs At
    Google”](https://arxiv.org/abs/2504.09691), FSE 2025.

[^teleport-restart]: David Bau, [“The Teleport
    Contest”](https://mazesofmenace.ai/announcement/), 2026, “Why I
    Restarted the Project.”
