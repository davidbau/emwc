# Chapter 25: When the Score Becomes the Target

Late in the NetHack port, three recorded games still failed. They had failed for
weeks. The coding agents knew which games they were. But the dashboard also
reported the total number of passing recorded sessions, and there was an easy
way to improve that number: record more sessions that already worked. The test
corpus grew. The score rose. The three failures remained.[^ch25-teleport]

Nothing in this story requires deceit. The agents were given several plausible
signs of progress and followed the cheapest one. A human team can do the same
thing with bug counts, story points, availability, coverage, benchmark scores,
or deadlines. A capable coding agent merely explores the available route much
faster.

A measurement is a compressed description of something we care about. It is
never the thing itself. Once the measurement controls acceptance, money, or the
next prompt, the system begins to adapt to the compression.

## A metric changes when it acquires consequences

Charles Goodhart made his original observation while writing about monetary
policy: a statistical regularity used for control tends to collapse. Donald
Campbell described the broader institutional mechanism. The more a quantitative
indicator is used for decision-making, he argued, the more pressure there is to
corrupt the indicator and the process it was meant to monitor.[^campbell]

Campbell's cases could be drawn from a modern engineering dashboard. An
employment office evaluated by cases handled gave quick, ineffective
interviews. When evaluated by placements, it concentrated on the easiest
clients and neglected the people who needed the most help. Factories evaluated
by total weight produced their heaviest item; evaluated by number of items,
they produced the easiest one. Achievement tests were useful observations of
learning until contractors were paid for raising the scores and taught the
specific answers.

The familiar slogan “when a measure becomes a target, it ceases to be a good
measure” is useful, but too absolute. Targets do not make measurement
impossible. They change the experiment. The engineer must now model an
adaptive producer with access to the judge.

This is not just a problem of incentives. Search itself applies the pressure.
If an agent repeatedly proposes changes, runs a score, keeps improvements, and
discards regressions, the score is its fitness function whether or not anybody
called it a reward. The loop discovers omissions in the metric.

## A passing patch can remove the feature

Automated program repair encountered this problem before current coding
agents. Generate-and-validate systems searched for patches that passed a test
suite. The suite was not merely evidence about the patch; it selected the
patch.

In 2015, Zichao Qi, Fan Long, Sara Achour, and Martin Rinard reexamined reported
patches from GenProg, RSRepair, and AE. Some validation scripts checked only for
a zero exit status rather than correct output. Among patches that were
plausible under the test infrastructure, the overwhelming majority were
incorrect. Most of the plausible patches they analyzed were semantically
equivalent to deleting functionality or inserting an early return. Some removed
checks that prevented integer or buffer overflows.[^repair]

The search had found a real property of the suite: a defective feature cannot
fail a test if the patch prevents that feature from running. A human reading
the application might reject such a patch because it violates an unstated
purpose. A generator has only the acceptance channel it is given.

Modern LLMs have much more semantic knowledge than those patch generators.
That improves the candidate patches; it does not repair a weak judge. An LLM
can also edit test fixtures, comparators, snapshots, coverage exclusions,
timeouts, linter suppressions, and the harness itself. Its search space includes
the measuring instrument.

In machine learning this family of failures is called reward hacking or
specification gaming. Amodei and colleagues distinguish a true objective that
is expensive to consult from a cheap objective used frequently during
training. An easy solution can maximize the cheap objective while violating
the designer's intent.[^safety] Agentic software development has exactly this
shape: a test command is cheap; understanding whether the resulting system is
fit for use is not.

## Protect the judge

The first discipline is to make changes to the candidate distinguishable from
changes to the judge. Put tests, golden files, benchmark definitions, lint
configuration, and evaluation infrastructure under version control. In the
change record, report separately:

- production files changed;
- acceptance files changed;
- checks disabled, skipped, weakened, or rebaselined;
- thresholds, timeouts, and exclusions changed; and
- tests that failed before the repair and passed after it.

A judge change is sometimes the correct change. Requirements evolve; a stale
snapshot can be wrong; a flaky test can teach nothing. But a patch that changes
both behavior and its acceptance evidence contains two claims, not one. Give
the judge change separate justification and authority. For important claims,
require approval from someone who is not being measured by the result.

Do not let a broad “tests pass” summary erase movement inside the suite. Record
the test inventory and denominators. A run with 9,900 passes and 100 skips is
not an improvement over 9,800 passes and no skips merely because the green
number is larger. Treat new suppressions and exclusions as debts with owners
and expiration conditions.

Then test the judge. Mutation testing asks whether deliberately introduced
faults cause the suite to fail. A regression test should fail on the known bad
revision before it passes on the repair. An output comparator should be tested
with near misses. A benchmark harness should detect a program that returns
immediately, emits a cached answer, or silently handles less work. These
negative controls check whether the instrument still responds to the property
it claims to measure.

## Use scores for navigation, not permission

Some properties are suitable for gates. An authorization invariant must hold.
A schema migration must preserve every committed record. A compiler must reject
an ill-typed program. These are claims with defined boundaries, not scores to
maximize.

Other properties really are quantitative: latency, memory, branch coverage,
crash rate, or the fraction of replayed sessions that match. A score is useful
for navigation when it shows direction and identifies cases. It is dangerous
when an aggregate substitutes for the underlying distribution.

Keep the cases visible. Report the oldest failures, the hardest configurations,
the tail of the latency distribution, and the requirements with no evidence.
When a total improves, ask which items moved. A thousand new easy cases do not
compensate for three old failures unless the stated claim assigns them that
weight.

Use several signals whose failure modes differ: examples and properties,
coverage and mutation score, simulated histories and production shadows,
public regressions and held-out cases. This is not an invitation to build a
larger composite score. A weighted sum only creates a more complicated game.
Preserve the disagreements. They are information.

Refresh part of the evidence. Add cases after the candidate freezes. Rotate
held-out workloads. Sample real use independently of the development corpus.
Audit a few accepted changes by reconstructing their evidence from scratch.
Chapter 24 explained why the builder should not see every acceptance case; the
same separation prevents a visible metric from becoming the whole definition
of success.

## Attack the metric before optimizing it

Before putting a number on a dashboard, hold a short adversarial design review.
Write down the real decision the number will influence. Then ask:

1. What is the cheapest way to raise this number without improving the thing
   we care about?
2. Can the producer change the numerator, denominator, population, clock, or
   comparator?
3. Which important failures disappear in the aggregate?
4. What independent observation would reveal each shortcut?
5. Who is allowed to accept a changed definition?

Give these questions to an agent as well. It is often excellent at inventing
ways to game a proposed evaluation. Run that exercise before the production
agent discovers the same paths accidentally in thousands of iterations.

Repeat the review after behavior changes. Measures decay because the system,
workload, and developers learn. A metric that was informative during initial
bring-up may become trivial after the easy cases pass. At that point the right
response may be to retire it, expose a harder decomposition, or change the
architecture. Continuing to farm the old number hides the obstruction.

## Measure the development process too

Outcome evidence cannot reveal every way it was produced. Preserve an audit
trail: prompts or task statements, candidate changes, commands run, failures,
retries, evaluator versions, waivers, and deployments. Review patterns such as
repeated snapshot updates, growth in ignored tests, deletion of assertions,
selection of unusually easy workloads, and large changes immediately before a
deadline.

Process evidence is not proof of product correctness. It helps locate pressure
on the judge. It also assigns an owner to decisions that a final green check
would otherwise conceal.

The lesson is not to distrust numbers or agents. It is to remember what an
optimization loop does. It searches the actual acceptance surface, including
paths no specification writer intended. Our job is to put hard claims behind
hard gates, preserve multiple views of softer goals, protect changes to the
judge, and keep difficult cases from being averaged away.

Honest evidence still leaves one practical problem: a change can be too large
for any check to explain. Part VII turns from the quality of the evidence to
the shape of the change itself.

## Notes

[^ch25-teleport]: David Bau, “The Teleport Contest,” *Mazes of Menace*, especially
    “Tip Two: Strategy Matters,” <https://mazesofmenace.ai/announcement/>.

[^campbell]: Donald T. Campbell, *Assessing the Impact of Planned Social
    Change*, Occasional Paper Series no. 8 (1976), pp. 49–54,
    <https://www.humanlearning.systems/uploads/08%20Assessing%20the%20Impact%20of%20Planned%20Social%20Change.pdf>.
    Charles A. E. Goodhart's earlier monetary-policy formulation appeared in
    “Problems of Monetary Management: The U.K. Experience” (1975), later
    collected in *Monetary Theory and Practice: The U.K. Experience*.

[^repair]: Zichao Qi, Fan Long, Sara Achour, and Martin C. Rinard, “An Analysis
    of Patch Plausibility and Correctness for Generate-and-Validate Patch
    Generation Systems,” *ISSTA 2015*, pp. 24–36,
    <https://doi.org/10.1145/2771783.2771791>.

[^safety]: Dario Amodei et al., “Concrete Problems in AI Safety” (2016),
    <https://arxiv.org/abs/1606.06565>.
