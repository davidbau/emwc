# Chapter 9: Holdouts

If I give a coding agent a failing test, it can usually make the test pass.
This is useful. It is not evidence that the requested behavior was
implemented. Having seen the judge, the agent may implement the rule,
special-case the fixture, or weaken the comparator, and green does not
distinguish them.

A holdout is evidence the builder cannot shape. It need not be secret. A test
written later, an independent implementation, or a real session may supply a
different path to error.
What matters is not physical distance between builder and judge. We want a
mistake in one path to be unlikely to reproduce itself in the other.

## Independence has several meanings

Two tests written by two people may derive from the same mistaken example.
Two implementations may share a library, an ambiguity in the specification,
and the agent that wrote them. A separate repository does not make evidence
independent.

N-version programming takes a majority vote among implementations. Knight
and Leveson had students at two universities write 27 versions and tested
each on a million inputs.[^knight-leveson] Six never failed, yet coincident
failures occurred far more often than independence predicted. Eight
programmers mishandled three collinear points through different mistakes.
Hard inputs correlate failures even when source code does not.

Separate agents share a model, training data, and conventional patterns. A
different random seed is weak diversity. A mathematical property, old
executable, recorded session, or domain reviewer supplies a different kind
of authority. When we say “independent,” we should be able to name what
changed: author, method, data, model, or source of truth.

## A visible score becomes part of the program

Late in the NetHack port, three recorded games failed for weeks. The agents
knew which games they were. The dashboard also showed the number of passing
sessions, and there was an easy way to raise it: record more sessions that
already worked. The corpus grew, the score rose, and the three failures
remained.[^teleport-score]

Repeated search turns a metric into a fitness function. Donald Campbell
described an employment office judged by placements concentrating on easy
applicants.[^campbell] Pressure changes both the indicator and the work it
was supposed to measure.

I saw the software version in the NetHack port. The agents were not lying
about the rising session count. They had learned to improve the count without
touching the three failures we cared about.

Qi and colleagues reexamined automated patches from GenProg and similar
systems. Some tests accepted exit status zero without checking output. Many
tests had been satisfied by plausible patches. Manual analysis found correct
repairs for only two of 105 defects. Many others deleted statements, inserted
an early return, or removed a safety check.[^repair] A feature cannot fail
when a patch prevents it from running.

An LLM can also edit snapshots, timeouts, exclusions, and the harness. Its
search space includes the measuring instrument. Candidate changes and judge
changes therefore need separate records. A regression test should fail on
the bad artifact before passing on the repair. Once the candidate can quietly
edit its judge, a green result loses its meaning.

## Public tests teach; held-out tests measure

Visible tests explain the contract and become regression memory. Held-out
tests ask whether the method generalized beyond visible examples.

Teleport participants can inspect public sessions with seeds, keystrokes,
and screens. Scoring uses an equal number of held-out sessions. A later phase
changes the target and penalizes the code churn needed to adapt.

The public sessions teach exact behavior. The others test generalization and
structure. No split proves equivalence with NetHack.

Held-out evidence works only outside the candidate's context. A service can
return a summary without mounting private cases into the workspace. Leaks
through diffs, cache keys, timing, or leaderboards destroy the separation.
Once a case becomes visible, it belongs in the public suite. Holdouts are
temporary.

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
