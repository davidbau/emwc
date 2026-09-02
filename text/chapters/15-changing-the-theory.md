# Chapter 15: Changing the Theory

Maintenance changes more than delivered code. Users build practices around
software, and other systems depend on behavior that began as an accident.
Lehman's laws say that a program modeling real activity must keep changing,
and that change increases complexity unless work reduces it.[^lehman]

Easy maintenance fits the theory: add a payment method behind its interface.
Hard maintenance contradicts it: one person becomes an organization, or a
game loop that never waited must wait for input. Patches can hide the
conflict while leaving two explanations in the code. When every new request
seems to need an exception, we should ask whether the
program is resisting the change or whether its old theory has stopped being
true.

## Name the kind of change

A **repair** makes implementation conform to an accepted claim. A
**migration** changes representation or interface while preserving selected
behavior. A **theory change** revises the domain model or promises. A
**rewrite** replaces substantial implementation and may combine the others.

Each needs different evidence. A repair has a failing case. A migration has
an inventory, correspondence, and closing argument. A theory change requires
a decision about which old behaviors lose authority. Calling it a bug fix
leaves tests enforcing the old meaning.

These names help us talk honestly about what will be preserved. They also
tell an agent which evidence it may treat as fixed and which is under review.

## A migration is an inventory plus a closing argument

Changing an API declaration is easy. Finding every place that carries its old
meaning is the work. Symbol references, runtime use, stored data,
configuration, external clients, and owners form the inventory. The old path
closes only after producers, data, and consumers have moved.

Google used an LLM to migrate identifiers from 32 to 64 bits.[^google] A
nightly analysis found direct and indirect references until none remained.
The model proposed Java, C++, and Python edits. Cheap checks rejected malformed
ones, and owners reviewed every change.

In twelve months, three engineers completed 39 migrations through 595 changes
involving 306 reviewers in 149 teams. The widest changes still needed slow,
owner-managed rollouts. Cheap edits made discovery, coordination, and closure
the visible work.

Old and new theories often coexist behind a versioned path or facade while
behavior is compared. Each entity still needs one authoritative system.
Without an owner and removal date, migration code becomes permanent. During
that overlap, we need to know which path wins when the answers differ.
Compatibility without authority only moves the ambiguity into routing.

## Recognize epicycles

An epicycle preserves a mistaken explanation with compensating machinery.
The first adapter may be prudent. The fifth condition inside it suggests the
abstraction is false. New cases demand ordering exceptions, comments explain
away evidence, and fixes restore scores without touching the first
divergence. The code teaches each agent the same mistake.

A rewrite discards defects and knowledge together. The old system handles
ugly production cases while a new one handles only what designers remembered.
A rewrite becomes plausible when the central representation is wrong and
strong evidence exists outside the code. FoundationDB could replace ZooKeeper
because its simulator preserved histories, invariants, and reproducible
faults while the implementation changed.

That evidence is what makes a fresh implementation more than a fresh set of
guesses. Without it, the clean code is merely young. The outside record is
our inheritance.

## Distill and reboot

In my first large NetHack port, a false explanation of asynchronous ordering
spread through helpers, arguments, comments, and names. Removing the central
workaround did not remove the idea. Agents relearned it from the remaining
code. After more than 200,000 lines, I started over.[^teleport-restart]

Restarting was cheap. First I spent days extracting the debugging
discoveries, sound decisions, tests, and lesson about game-loop ordering.
The new project began with the reference C code, deterministic sessions, and
that knowledge.

Distill and reboot preserves accepted theories, domain vocabulary,
invariants, traces, minimized failures, comparators, and ownership decisions.
A thin skeleton demonstrates the new architecture. The old repository
remains for archaeology without making every old behavior a requirement.

LLMs make rebooting plausible because implementation can be regenerated in
days. The same prompt and examples can also regenerate the same misconception
at greater scale. The evidence and architecture must change first.

## Source notes

[^lehman]: Meir M. Lehman, [“Programs, Life Cycles, and Laws of Software
    Evolution”](https://gwern.net/doc/cs/1980-lehman.pdf), *Proceedings of
    the IEEE* 68(9), 1980.

[^google]: Celal Ziftci et al., [“Migrating Code At Scale With LLMs At
    Google”](https://arxiv.org/abs/2504.09691), FSE 2025.

[^teleport-restart]: David Bau, [“The Teleport
    Contest”](https://mazesofmenace.ai/announcement/), 2026, “Why I
    Restarted the Project.”
