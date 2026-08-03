# Chapter 21: Small Steps and Hard Gates

A coding agent can replace an interface, update four hundred callers, migrate a
schema, rewrite the tests, and revise the documentation before lunch. That is
an impressive amount of work. It is also a poor unit of evidence.

The result cannot say which edit caused a failure, which old behavior vanished,
or whether part can be deployed, compared, and reversed.

Change size is the amount available evidence can localize and production can
safely expose. Ten lock-free lines may be enormous; ten thousand generated
table lines may be one checked step.

## Choose the check before the change

Begin an engineering step by naming the observation that will distinguish its
success from failure. Then make the smallest coherent change that can produce
that observation.

Suppose a callback API must become asynchronous. “Convert the subsystem to
async” is not yet a step. A useful sequence might be:

1. add a static rule that finds an un-awaited call to the target operation;
2. make one boundary capable of returning a promise while preserving the old
   adapter;
3. convert one call chain and prove the rule passes there;
4. repeat by ownership area; and
5. remove the adapter only after the old form has no callers.

Each step has a check and a state that can live in the repository. A halfway
converted call chain that neither builds nor runs is not a smaller step. It is
a fragment of a large step hidden in several commits.

Continuous integration originally meant that every developer integrated to the
shared mainline at least daily and every integration triggered an automated,
self-testing build.[^ci] Its short interval confines an integration failure to
recent work. `git bisect` exploits the same structure retrospectively: given a
reproducible good/bad command, it checks revisions halfway through the history
until it finds the first change—but only if intermediate revisions build and
the command can judge them.[^bisect]

A commit should therefore be an experiment another engineer can rerun. It has
one principal claim, the implementation needed for that claim, and its
evidence. It may be reverted without guessing which unrelated work must be
preserved. Its message says what changed and why, not merely which files moved.

## Keep every intermediate state valid

Many consequential changes cannot be atomic. Producers and consumers deploy
at different times. Old data outlives old code. A mobile client may remain in
the field for months. The way to make such changes small is to design a safe
sequence of states.

Parallel change, also called expand and contract, gives a basic pattern:

1. **Expand.** Add the new interface, field, or representation while the old
   one continues to work.
2. **Migrate.** Move writers, readers, callers, and existing data. Measure who
   still uses the old path.
3. **Contract.** Remove the old path only when evidence says the migration is
   complete.[^parallel]

A database rename, for example, may first add the new column, then dual-write
old and new, backfill existing rows, compare reads, switch consumers, stop old
writes, and finally remove the old column. Each deployment is compatible with
the versions adjacent to it. The temporary duplication has a cost, but it
turns a cliff into a path.

Feature flags, adapters, dual reads, traffic shadows, and protocol-version
negotiation serve the same purpose. They separate *deployment*—placing code in
the environment—from *release*—letting it govern behavior. They also create
new states that require ownership. Every flag and compatibility path needs an
expiration condition. Otherwise the path becomes permanent architecture.

Ask the agent to write the migration table before writing code:

| Stage | Old producer | New producer | Old consumer | New consumer | Rollback |
|---|---|---|---|---|---|
| expand | works | optional | works | reads either | remove expansion |
| migrate | works | authoritative | works | compared | return reads to old |
| cutover | optional | authoritative | supported | authoritative | switch flag |
| contract | gone | authoritative | gone | authoritative | forward repair |

The exact columns vary. The table must demonstrate compatibility and reversal
for each state rather than assume that the final state arrives everywhere at
once.

## A gate preserves accumulated evidence

A hard gate is a condition that stops promotion. The fast gate may require a
clean build, static checks, focused tests, and repository policy. Later gates
may add integration tests, replay, performance budgets, security analysis,
manual authorization, and staged production evidence.

Put the cheapest discriminating checks first. A formatter should fail before a
forty-minute simulator. Preserve artifacts from later failures so the expensive
run is not repeated merely to see what happened. Make the gate definition part
of the repository, but protect changes to it as Chapter 15 described.

Not every warning deserves to block every change. A gate that is routinely
waived is not hard; it is theater. Assign each gate a claim, scope, owner,
maximum runtime, failure artifact, and waiver authority. If a flaky check
cannot support a decision, repair or demote it instead of training everyone to
ignore red.

Gates must apply to the artifact that will run. Build once, identify the
artifact, test it, sign or record it, and promote that same object. Rebuilding
from a moving dependency set after approval breaks the evidence chain.

## Deployment is another experiment

Passing predeployment tests does not establish production behavior. A canary is
a partial, time-limited deployment compared with a control before wider
rollout.[^canary] Observe canary and control separately: a release failing 20
percent of requests on a five-percent canary raises the service-wide error rate
by only one percentage point and can disappear in an aggregate graph. Choose
population, duration, metric interval, stop condition, and rollback for the
failure being sought.

Start with failures that need little traffic to reveal: crashes, corrupt
responses, resource explosions, and violated invariants. Later stages can
observe rarer requests, queue buildup, tail latency, and interactions across a
full cycle. Increase exposure only after a named gate passes. Run one
interpretable experiment at a time; overlapping canaries contaminate both the
signal and the operator's picture of system state.

Rollback is a capability to test, not a sentence in a release plan. The old
binary may be unable to read data written by the new one. An external action
may be irreversible. A security fix may make rollback unacceptable. State
whether rollback means routing traffic to an old binary, disabling a feature,
restoring data, compensating an action, or deploying a forward repair. Exercise
the actual mechanism before relying on it.

## Knight Capital crossed every boundary at once

In August 2012, Knight Capital modified SMARS, its automated equity-order
router, for the New York Stock Exchange's new Retail Liquidity Program. The new
code reused a flag that had once selected an old feature called Power Peg.
Power Peg remained callable even though Knight had stopped using it in 2003;
after its share-counting logic moved elsewhere in 2005, nobody retested it.
A technician deployed the replacement to seven of eight servers, leaving Power
Peg behind on the eighth.

No automated check or second technician compared the eight artifacts. Before
the market opened, the failed deployment caused 97 error emails, but Knight had
not defined them as alerts requiring action. When routed to the old server, 212
customer orders triggered millions of child orders without a working filled-
quantity limit. In 45 minutes they produced four million executions in 154
stocks, leaving approximately $3.5 billion long and $3.15 billion short. Closing
those positions cost more than $460 million.[^ch26-knight]

The SEC did not identify one clever algorithmic bug. Its order describes a
broken chain: dormant code, manual inconsistent deployment, inadequate test
and review procedures, weak pre-trade limits, alerts without response
procedures, and insufficient control over aggregate exposure.

A small source diff would not have made this safe. The relevant step was the
change in running fleet state, and no hard gate established that all eight
servers had the intended artifact before the flag acquired meaning. Nor did a
runtime gate bound the damage once order flow departed from customer intent.

Release engineering belongs inside software engineering because the unit of
change extends from source through artifact, configuration, fleet, data, and
external effect.

## A working protocol for coding agents

Use the agent's speed to complete more verified migration steps, not one larger
leap.

For each step, require a short change contract:

- the single principal claim;
- the check that should change from failing to passing;
- compatibility assumptions;
- files and interfaces expected to move;
- the deployment or migration stage;
- rollback or forward-repair procedure; and
- evidence needed before the next step begins.

Limit subsystems, public contracts, data representations, and observable
behaviors changed at once. Line count is crude: a generated table may be large,
while a one-line permission change deserves its own release.

After every coherent step, run the gate and commit the evidence. Do not let an
agent stack repairs on top of an unexplained failure. If a gate fails, first
localize the discrepancy against the last accepted state. Reverting is often a
better experiment than adding another compensating patch.

When the next step cannot be made independently checkable, that is information
about the design. The system may lack a boundary at which old and new behavior
can coexist or be observed. Chapter 22 addresses that structural problem.

## Notes

[^ci]: Martin Fowler, “Continuous Integration,”
    <https://martinfowler.com/articles/continuousIntegration.html>.

[^bisect]: Git project, “git-bisect Documentation,”
    <https://git-scm.com/docs/git-bisect>.

[^parallel]: Danilo Sato, “Parallel Change” (2014),
    <https://martinfowler.com/bliki/ParallelChange.html>.

[^canary]: Alec Warner et al., “Canarying Releases,” *The Site Reliability
    Workbook*, <https://sre.google/workbook/canarying-releases/>.

[^ch26-knight]: U.S. Securities and Exchange Commission, *In the Matter of Knight
    Capital Americas LLC*, Exchange Act Release No. 70694 (October 16, 2013),
    <https://www.sec.gov/litigation/admin/2013/34-70694.pdf>.
