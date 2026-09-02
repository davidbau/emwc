# Chapter 14: Small Steps and Hard Gates

A coding agent can replace an interface, update four hundred callers,
migrate a schema, rewrite the tests, and revise the documentation before
lunch. That is an impressive amount of work and a poor unit of evidence. The
result cannot say which edit caused a failure, which old behavior vanished,
or whether any part can be deployed and reversed on its own.

The right size of a change is the amount that the available evidence can
localize and production can safely expose. Ten lock-free lines may be
enormous. Ten thousand generated table rows may be one checked step.

## Choose the check before the change

Begin a step by naming the observation that will distinguish success from
failure, and then make the smallest coherent change that can produce it.
“Convert the subsystem to async” is not yet a step. A sequence of steps
might be: add a static rule that finds an un-awaited call to the target
operation; make one boundary able to return a promise while the old adapter
keeps working; convert one call chain and show the rule passes there; repeat
by ownership area; remove the adapter when the old form has no callers. Each
state can live in the repository. A half-converted chain that neither builds
nor runs is not a smaller step. It is a fragment of a large step hidden in
several commits.

This is what continuous integration meant originally: everyone integrates to
the mainline at least daily, and every integration triggers a self-testing
build, so that a failure is confined to recent work.[^ci] `git bisect`
exploits the same structure in reverse, halving the history to find the
first bad change, but only if the intermediate revisions build. A commit is
an experiment another engineer can rerun. It has one principal claim, the
implementation for that claim, and its evidence, and it can be reverted
without guessing what unrelated work must be kept.

Many consequential changes cannot be atomic. Producers and consumers deploy
at different times, old data outlives old code, and a mobile client stays in
the field for months. The pattern is expand, migrate, contract.[^parallel]
Add the new column while the old one still works. Dual-write, backfill,
compare reads, switch consumers, stop the old writes, and only then remove
the old column. Every deployment is compatible with its neighbors. The
temporary duplication has a cost, and it turns a cliff into a path. Feature
flags and adapters serve the same purpose, and every one of them needs an
expiration, or the compatibility path becomes permanent architecture.

## A gate preserves accumulated evidence

A hard gate is a condition that stops promotion. Put the cheapest
discriminating checks first, so that a formatter fails before a forty-minute
simulator. A gate that is routinely waived is not hard; it is theater. If a
flaky check cannot support a decision, repair or demote it rather than
training everyone to ignore red.

Dinarte's performance gate, from the introduction, had every property a
hard gate needs. It measured one artifact on clean machines under a standard
workload, so a regression was a fact rather than an argument. It was
automatic, so nobody could merge past it by caring deeply. And its rule was
about the system rather than the change: a feature that was inherently slow
still had to pay for itself somewhere else. A gate like that does more than
reject bad commits. It makes the accumulated performance of the product a
thing that cannot be spent by accident.

The gate must judge the artifact that will run. Build once, record the
digest, test that object, and promote the same object. Rebuilding from a
moving dependency set after approval breaks the chain. And passing the gate
does not establish production behavior. A canary is a partial, time-limited
deployment compared with a control, and it must be observed separately: a
release failing twenty percent of requests on a five-percent canary raises
the service-wide error rate by one point and disappears in an aggregate
graph.[^canary] Rollback is a capability to test, not a sentence in a
release plan. The old binary may be unable to read data the new one wrote.

Knight Capital, from Chapter 4, is what it looks like to cross every
boundary at once. The new code reused a flag that had once selected a
feature abandoned in 2003. A technician deployed to seven of eight servers
by hand. No check compared the eight. The 97 error emails had no owner.
When customer orders reached the old server, a filled-quantity limit that
had been moved elsewhere in 2005 no longer worked, and there was no
automatic halt.[^knight-deploy] A small source diff would not have made this safe.
The relevant change was to the running fleet, and no gate established that
all eight servers held the intended artifact before the flag acquired
meaning. Release engineering belongs inside software engineering because the
unit of change runs from source through artifact, configuration, fleet,
data, and external effect.

## Structure for checkability

Sometimes the next step cannot be made independently checkable, and that is
information about the design. Can this operation write data after the
transaction has committed? In one system the answer is in one module with an
explicit state type. In another, the operation reaches a global client
through callbacks, an event bus, and a helper that reads ambient transaction
state. The behavior may be the same. The cost of establishing it is not.

Parnas made the criterion concrete in 1972 with a keyword-in-context index.
The conventional decomposition assigned a module to each processing step, so
a change in how shifted lines were stored crossed several modules. His
alternative gave one module ownership of line storage and hid the
representation behind access operations, and the change stayed
inside.[^parnas] A module hides a decision. Five services interpreting the
same status field are less modular than one process with one status
abstraction, whatever the deployment diagram says.

Reasoning is easiest when most of the code is a function of explicit inputs
and the irreproducible world enters through a few named ports. SQLite's
virtual file system is a concrete case. Every file operation, lock, clock
read, and random byte passes through one interface, and test shims register
under the same interface to trace operations, check the ordering of journal
writes and syncs that make crash recovery possible, and inject disk-full
conditions at chosen operations.[^vfs] The database receives a plausible
filesystem failure without damaging a real disk. The same boundary serves
portability, testing, and debugging, because all three require substituting
the environment without rewriting the engine.

Measure a refactoring by a new experiment it lets you perform: freeze time,
deny a permission, fill the disk, replay a transaction. Every abstraction
charges rent in indirection and vocabulary. Pay it where it localizes an
important claim. In a machine-written system there is one more boundary
worth drawing: the surfaces a human owns, such as schemas, protocols,
invariants, oracles, and migration stages, should be small enough to read,
and a change to one of them is a change of authority rather than a
refactoring.

## Source notes

[^ci]: Martin Fowler, [“Continuous
    Integration”](https://martinfowler.com/articles/continuousIntegration.html).

[^parallel]: Danilo Sato, [“Parallel
    Change”](https://martinfowler.com/bliki/ParallelChange.html), 2014.

[^canary]: Alec Warner et al., [“Canarying
    Releases”](https://sre.google/workbook/canarying-releases/), *The Site
    Reliability Workbook*.

[^knight-deploy]: U.S. Securities and Exchange Commission, [*In the Matter of Knight
    Capital Americas
    LLC*](https://www.sec.gov/litigation/admin/2013/34-70694.pdf), 2013.

[^parnas]: D. L. Parnas, [“On the Criteria To Be Used in Decomposing Systems
    into Modules”](https://doi.org/10.1145/361598.361623), *Communications of
    the ACM* 15(12), 1972.

[^vfs]: SQLite, [“The SQLite OS Interface or VFS”](https://www.sqlite.org/vfs.html).
