# Chapter 14: Small Steps and Hard Gates

A coding agent can replace an interface, update four hundred callers,
migrate a schema, rewrite tests, and revise documentation before lunch. That
is an impressive amount of work and a poor unit of evidence. A failure no
longer identifies the responsible edit.

The right size of a change is the amount that the available evidence can
localize and production can safely expose. Ten lock-free lines may be
enormous. Ten thousand generated table rows may be one checked step.

## Choose the check before the change

A step needs an observation that distinguishes success from failure.
“Convert the subsystem to async” has neither. One coherent step might add a
static rule for un-awaited calls. Later steps can convert one boundary and
one call chain while an adapter preserves the old form. Each intermediate
state must build and run.

When we call a broken intermediate state a small step, we have only hidden a
large change across several commits. A useful step can live in the repository
long enough for someone else to test and understand it. That history would
otherwise be lost.

Continuous integration originally meant joining the mainline daily and
running a self-testing build.[^ci] A failure was confined to recent work.
`git bisect` uses the same structure backward, but only when intermediate
revisions build. A commit with one principal claim is an experiment another
engineer can rerun and reverse.

Some changes cannot be atomic because producers and consumers deploy at
different times. Expand, migrate, contract turns the cliff into a
path.[^parallel] A new column can coexist with the old while writers and
readers move. Temporary duplication buys compatibility but can become
permanent architecture. The path lets us compare old and new reads before
authority moves, while rollback can still choose the old path.

## A gate preserves accumulated evidence

A hard gate stops promotion. Routine waivers turn it into theater. A flaky
check cannot support that decision.

The cheapest discriminating check belongs first. We should learn about a
format or type error before waiting forty minutes for a simulator. The order
changes time to feedback without changing what the gate accepts.

The gate must judge the artifact that will run. Build once and promote that
object. A canary compares a partial deployment with a control. A release
failing twenty percent of a five-percent canary raises the aggregate error
rate by one point and may disappear in a service-wide graph.[^canary] Rollback
also needs testing because old code may not read new data.

This is why a canary needs its own comparison. If we average it into the
fleet, the healthy control can hide the very failure the canary was meant to
expose.

Knight Capital crossed every boundary at once. New code reused a flag from a
feature abandoned in 2003. A technician deployed to seven of eight servers,
and no check compared them.

The 97 emails had no owner. On the old server a filled-quantity limit no
longer worked, and nothing halted trading.[^knight-deploy] The relevant change
was to the fleet, not merely the source diff. If we ask only whether the patch
was small, we miss the eighth server. The unit that needed a gate included
artifact, configuration, fleet, and external orders.

## Structure for checkability

When a step cannot be checked independently, the design may be hiding the
reason. One system puts post-commit writes in a module with an explicit state
type. Another reaches a global client through callbacks and ambient state.
The behavior may match. The cost of establishing it does not.

Parnas used a keyword-in-context index to compare decompositions. Modules by
processing step spread a storage change across the system. Giving one module
ownership of line storage kept the change inside.[^parnas] A module hides a
decision. Five services interpreting one status field do not.

This criterion is useful because we can see its consequence. Change the
hidden decision, then count how far the edit and its evidence must travel.

SQLite's virtual file system puts file operations, locks, clocks, and random
bytes behind one interface. Test shims trace journal writes and inject a full
disk at chosen operations.[^vfs] The database sees a plausible failure
without damage to a real disk. The same boundary serves portability, testing,
and debugging.

The abstraction earns its keep by making a new experiment possible. We can
ask what happens when this exact write fills the disk and replay the answer.
Its indirection pays for a claim that became local and checkable. Human-owned
schemas, protocols, and oracles must remain small enough to read. A change to
one of them changes the authority of the system, not merely its arrangement.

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
