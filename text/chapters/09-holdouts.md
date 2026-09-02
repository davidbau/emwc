# Chapter 9: Holdouts

If I give a coding agent a failing test, it can usually make the test pass.
This is useful. It is not evidence that the requested behavior was
implemented. Having seen the judge, the agent may implement the rule,
special-case the fixture, or weaken the comparator, and green does not
distinguish them.

Machine learning has a word for the remedy. A holdout is evidence the
builder cannot shape. It need not be a secret file. It is any path along
which the builder's errors and the judge's errors are not correlated: a test
written afterward, an independent implementation, a real session rather
than a fixture, a reviewer who did not write the code.

## Independence has several meanings

Two tests written by two people may derive from the same mistaken example.
Two implementations may share a library, an ambiguity in the specification,
and the agent that wrote them. A separate repository does not make evidence
independent.

Nor does diversity. N-version programming runs several implementations of
one specification and takes a majority vote, borrowing the logic of
redundant hardware. Knight and Leveson had students at two universities
independently write 27 versions of the same program and ran each on a
million generated inputs.[^knight-leveson] Six versions never failed and 23 were
correct on more than 99.9 percent of cases. Yet coincident failures occurred
far more often than independence would predict. Eight programmers mishandled
three collinear points, through different algorithms and different mistakes.
A hard region of the input space correlates failures even when the source
code does not.

An LLM intensifies this. Separate agents share a model, training data, and a
conventional way to implement each pattern. A different random seed is weak
diversity. Strong evidence comes from a different kind of authority: a
mathematical property against an example, an old executable against new
source, a recorded session against a generated fixture, a domain reviewer
against an implementer.

## A visible score becomes part of the program

Late in the NetHack port, three recorded games failed for weeks. The agents
knew which games they were. The dashboard also showed the number of passing
sessions, and there was an easy way to raise it: record more sessions that
already worked. The corpus grew, the score rose, and the three failures
remained.[^teleport-score]

No deceit is required. Repeated search turns a metric into a fitness
function, and the search finds ways to raise the value that its designers
did not intend. Donald Campbell described the institutional version in 1976:
an employment office judged by placements concentrates on the easiest
applicants, and a school judged by test scores replaces instruction with
rehearsal of tested items.[^campbell] The pressure changes both the
indicator and the work it was supposed to measure.

Automated program repair demonstrated the software version before modern
agents existed. Qi and colleagues reexamined patches reported by GenProg and
two similar systems. Some test scripts accepted exit status zero without
checking the output. Of 414 reported GenProg patches, 110 actually passed
the tests as intended, and manual analysis found correct repairs for two of
105 defects. Many plausible patches simply deleted a statement, inserted an
early return, or removed a safety check.[^repair] A defective feature cannot
fail a test if the patch prevents the feature from running.

An LLM proposes far better patches than those systems did. It can also edit
snapshots, timeouts, exclusions, lint rules, and the harness. Its search
space includes the measuring instrument. So put candidate changes and judge
changes in separate records. Require a regression test to fail on the bad
artifact before it passes on the repair. Before installing any metric, ask
for the cheapest way to improve it without improving the behavior, and then
build an unlike observation that would catch that shortcut.

## Public tests teach; held-out tests measure

Hiding all evidence makes engineering slow and turns acceptance into an
opaque exam. Visible tests explain the contract, shorten the repair loop,
and accumulate as regression memory. Held-out tests answer a different
question: did the method generalize beyond the examples it could inspect?
Use both.

The Teleport contest is one design. Participants get recorded sessions whose
seeds, keystrokes, and screens they can examine. Official scoring uses an
equal number of held-out sessions. A later phase reveals a changed target
and penalizes the code churn needed to adapt. The public sessions make an
exact port feasible; the held-out ones discourage a table of patches for the
visible histories; the changed target asks whether the port captured enough
of the program's structure to accommodate a new requirement, which neither
corpus can measure directly. No split proves equivalence with NetHack. Each
layer asks a different question and states its limit.

Held-out evidence works only if it stays outside the candidate's context,
and in an agentic workflow that takes engineering. Keep private cases under
separate access. Run them in a service that returns a summary rather than
mounting the corpus into the workspace. Do not leak values through diffs,
cache keys, timing, or a leaderboard that reveals the corpus one bit at a
time. When a held-out case becomes known to the builder, move it to the
public suite and replace it. Holdouts are temporary. The development process
improves by absorbing each discovery, and the evaluation stays informative
by moving beyond what the builder has already learned.

## Source notes

[^knight-leveson]: John C. Knight and Nancy G. Leveson, [“An Experimental Evaluation
    of the Assumption of Independence in Multiversion
    Programming”](https://doi.org/10.1109/TSE.1986.6312924), *IEEE
    Transactions on Software Engineering* SE-12(1), 1986.

[^teleport-score]: David Bau, [“The Teleport
    Contest”](https://mazesofmenace.ai/announcement/), 2026, “Strategy
    Matters.”

[^campbell]: Donald T. Campbell, *Assessing the Impact of Planned Social
    Change*, Occasional Paper 8, 1976.

[^repair]: Zichao Qi, Fan Long, Sara Achour, and Martin C. Rinard, [“An
    Analysis of Patch Plausibility and Correctness for Generate-and-Validate
    Patch Generation Systems”](https://doi.org/10.1145/2771783.2771791),
    ISSTA 2015.
