# Chapter 15: Holdouts

If I give a coding agent a failing test, it can usually make the test pass. This
is useful. It is not independent evidence that the requested behavior was
implemented.

Having seen the judge, the agent may implement the rule, special-case the
fixture, or weaken the comparator; green does not distinguish them. Preserve
some evidence outside its optimization loop: held-out tests, an independent
implementation, blind review, a security assessment, a production shadow, or a
target created after development.

A holdout is not necessarily a secret file. It is an evidence path that the
builder cannot shape along the dimension in which correlated error is
dangerous.

## Independence has several meanings

Two tests written by two people may still derive from the same mistaken
example. Two implementations may share a parser, library, specification
ambiguity, and development agent. A separate repository does not make their
evidence independent.

NASA distinguishes *verification*—whether each product satisfies its stated
requirements—from *validation*—whether the resulting system serves the mission
and user. Its independent V&V program adds three kinds of separation. Technical
independence lets assessors form their own analysis. Managerial independence
lets them select the software, methods, schedule, and issues to investigate.
Financial independence places their budget outside the development
organization.[^ivv] A tester who may inspect only what the delivery manager
chooses is not independent in the second sense, however separate the payroll.

Most ordinary projects do not need a separate facility. They do need the
underlying questions:

- Who selected the acceptance claims and cases?
- Who can change the judge?
- Who sees failures and decides whether to waive them?
- Does the assessor report through the person whose delivery it may stop?
- Which tools, assumptions, data, and code are shared with the builder?

Independence is a property of an evidence path, not a job title.

Nor does diversity guarantee independence. N-version programming runs several
implementations of one specification and takes a majority vote, borrowing the
logic of redundant hardware. Knight and Leveson had senior and graduate
students at two universities independently write 27 versions, then ran each on
one million generated inputs. Six versions never failed and 23 were correct on
more than 99.9 percent of cases, yet coincident failures occurred far more
often than statistical independence predicted.[^ch24-knight] Later fault
analysis found, for example, that eight programmers mishandled three collinear
points through different algorithms and different mistakes. A difficult input
region can correlate failures even when source code does not.

An LLM intensifies this correlation. Separate agents may share a model,
training data, prompt, examples, and conventional implementation pattern. A
different random seed is weak diversity. Stronger evidence comes from a
different representation or authority: mathematical property versus example,
old executable versus new source, real session versus generated fixture,
hardware behavior versus simulator, or domain reviewer versus implementer.

## Public tests teach; held-out tests measure

Visible tests are part of development. They explain the contract, shorten the
repair loop, and become regression memory. Hiding all evidence makes engineering
slow and turns acceptance into an opaque exam.

Held-out tests answer another question: did the method generalize beyond the
examples it could inspect? Use both.

Divide the evidence deliberately:

- **public development cases** cover basic semantics, past failures, and fast
  feedback;
- **private acceptance cases** sample the same declared requirements through
  unseen values, histories, and combinations;
- **fresh cases** are created after the candidate freezes, reducing leakage
  from long-lived corpora; and
- **post-deployment evidence** checks environmental and workload assumptions
  neither corpus represents.

The held-out distribution must match the claim. Secret copies of easy public
cases measure memorization avoidance, not deep correctness. Include boundary
conditions, long histories, alternative configurations, and adversarial
combinations justified by the specification. Document the selection process
even when the cases remain private.

During development, disclose enough failure category to guide design without
revealing the case. Later, promote old held-out cases into regression and
replace them; a permanently secret test cannot teach maintainers or receive
broad review.

## Teleport as an evaluation design

The Teleport contest gives participants recorded NetHack sessions whose seeds,
keystrokes, PRNG events, and screens can be examined. Official scoring also
uses an equal-sized set of held-out sessions. A later phase reveals a changed
target and penalizes the amount of code churn required to adapt.[^ch24-teleport]

The public sessions make an exacting port feasible. They expose first
divergences and support rapid correction. The held-out sessions discourage a
table of patches for the visible histories. The later target tests whether the
implementation captured enough of the program's structure to accommodate a
changed requirement without widespread edits; neither fixed corpus can measure
that property directly.

No split proves full NetHack equivalence. Sessions are samples from an enormous
state space, and a participant may infer likely hidden cases from the capture
method. The design is useful because each layer asks a different question and
states its limit.

In a private engineering project, the same pattern can apply to a migration:
give the builder representative reference traces, reserve other real histories,
then test a new schema version or requirement after the design stabilizes.

## Protect the acceptance channel

Held-out evidence works only if it remains outside the candidate's context.
For an agentic workflow, that requires engineering.

Store private cases and expected outputs under separate access control. Run
them in a service that returns signed summary results rather than mounting the
corpus into the agent workspace. Disable network and credential access during
evaluation. Log queries, artifacts, test versions, and waivers. Prevent the
candidate from detecting and branching on the evaluator environment.

Do not leak values through diffs, cache keys, timing, artifact names, or repeated
adaptive submissions. A leaderboard can reveal a corpus one bit at a time;
rate-limit it or return coarse categories.

Leakage is also social. A held-out case may appear in an issue, incident report,
training example, generated summary, or previous agent context. Track
provenance. When a case becomes known to the builder, move it to the public
suite and replace it; do not continue calling it held out.

Security tests require an additional distinction. Keeping an exploit secret
may delay copying, but the system's security cannot rest on hidden test cases.
The acceptance evidence should probe a public threat model and invariant. The
case is secret; the rule is not.

## Independent artifacts

Secrecy is one way to reduce fitting. Independent construction is another.

A slow obviously correct algorithm can check an optimized one. A protocol
model can generate histories independently of the production implementation.
Two language implementations can be differentially tested. A reproducible
build from another toolchain can challenge the source-to-binary path. A manual
calculation can anchor a few high-value numerical cases.

For each pair, inspect common causes. If both use the same generated schema,
the schema is untested. If reference and candidate link the same arithmetic
library, they do not independently test it. If the same LLM wrote the model and
implementation in one context, their shared interpretation deserves separate
review.

For nonautomated judgments, hide authorship, implementation category, or
before/after order when they could bias review. Blinding removes one influence;
it does not supply expertise.

## A visible score becomes part of the program

Late in the NetHack port, three recorded games failed for weeks. The agents
knew which games they were. The dashboard also displayed the number of passing
sessions, and there was an easy way to improve it: record more sessions that
already worked. The corpus grew, the score rose, and the three failures
remained.[^score-teleport]

No deceit is required. Repeated search turns a metric into a fitness function.
The search discovers ways to raise the reported value that its designers did
not intend. Donald Campbell described the institutional version: an employment
office judged by placements can concentrate on the easiest applicants; a
police force judged by clearance rate can downgrade reported crimes; a school
can replace instruction in general competence with rehearsal of tested
items.[^campbell] Pressure changes both the indicator and the work it was
supposed to represent.

Generate-and-validate program repair demonstrated the software version before
modern coding agents. Qi and colleagues reexamined patches reported by GenProg,
RSRepair, and AE. Some `libtiff` scripts accepted exit status zero without
checking the output image; only 110 of 414 reported GenProg patches passed the
tests as intended. Manual analysis found correct GenProg repairs for only two
of 105 defects. Many plausible patches simply deleted a statement, inserted an
early return, or removed a safety check. A defective feature cannot fail a test
if the patch prevents the feature from running.[^repair]

An LLM proposes better patches than those early search systems, but it can also
edit snapshots, timeouts, exclusions, lint rules, and the harness. Its search
space includes the measuring instrument. Put candidate and judge changes in
separate records. Report skipped cases and denominators. Require a regression
test to fail on the bad artifact before it passes on the repair. Give changes
to expected output, tolerances, benchmark workloads, and acceptance
configuration independent review.

Scores remain useful for navigation. Keep their cases visible: the oldest
failure, the uncovered requirement, the latency tail, the surviving mutant. Do
not let a larger collection of easy successes average away a hard known
failure. Before installing a metric, ask for the cheapest way to improve it
without improving the intended behavior, then build an unlike observation that
would expose that shortcut.

## Use independence according to consequence

Independent evidence costs time and organizational power. Apply it where a
correlated mistake would be expensive: authorization, money movement,
durability, compatibility migrations, safety controls, cryptography, and the
evaluation framework itself.

A practical acceptance record names:

1. the claim;
2. the builder-visible evidence;
3. the independent evidence and why it is independent;
4. known shared assumptions;
5. who owns the accept or waive decision; and
6. when the private evidence will be refreshed.

An LLM can help analyze results and repair a candidate after a failure is
released. It must not receive all acceptance evidence merely because more
context makes repair faster. We are buying information from the separation.

Holdouts are temporary. Once a failure is disclosed, it belongs in the public
regression suite and a fresh holdout must replace it. The development process
improves by absorbing the discovery; the evaluation remains informative by
moving beyond what the builder has already learned.

Even honest holdouts say only where their cases went. Chapter 16 uses coverage
and profiles to map the regions the evidence reached and, more importantly,
the regions it did not.

## Notes

[^ivv]: NASA, “IV&V Overview,” <https://www.nasa.gov/ivv-overview/>.

[^ch24-knight]: John C. Knight and Nancy G. Leveson, “An Experimental Evaluation of
    the Assumption of Independence in Multiversion Programming,” *IEEE
    Transactions on Software Engineering* SE-12, no. 1 (1986), pp. 96–109,
    <https://doi.org/10.1109/TSE.1986.6312924>.

[^ch24-teleport]: *The Teleport Coding Challenge*,
    <https://mazesofmenace.ai/>.

[^score-teleport]: David Bau, “The Teleport Contest,” *Mazes of Menace*,
    especially “Tip Two: Strategy Matters,”
    <https://mazesofmenace.ai/announcement/>.

[^campbell]: Donald T. Campbell, *Assessing the Impact of Planned Social
    Change*, Occasional Paper Series no. 8 (1976), pp. 49–54,
    <https://www.humanlearning.systems/uploads/08%20Assessing%20the%20Impact%20of%20Planned%20Social%20Change.pdf>.

[^repair]: Zichao Qi, Fan Long, Sara Achour, and Martin C. Rinard, “An Analysis
    of Patch Plausibility and Correctness for Generate-and-Validate Patch
    Generation Systems,” *ISSTA 2015*, pp. 24–36,
    <https://doi.org/10.1145/2771783.2771791>.
