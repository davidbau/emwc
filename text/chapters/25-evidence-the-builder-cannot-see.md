# Chapter 25: Evidence the Builder Cannot See

If I give a coding agent a failing test, it can usually make the test pass. This
is useful. It is not independent evidence that the requested behavior was
implemented.

The agent has seen the judge. It can satisfy the exact input, copy the expected
output, special-case the test fixture, weaken the comparator, or discover a
legitimate general repair. The green result does not distinguish these
possibilities.

Some evidence must therefore come from outside the builder's optimization
loop. It may be a held-out test, independent implementation, blind review,
separate security assessment, production shadow, or fresh target revealed only
after development. The purpose is not secrecy as ceremony. It is to preserve a
source of disagreement the builder could not directly fit.

## Independence has several meanings

Two tests written by two people may still derive from the same mistaken
example. Two implementations may share a parser, library, specification
ambiguity, and development agent. A separate repository does not make their
evidence independent.

NASA's independent verification and validation program describes three useful
dimensions. Technical independence means the assessor forms its own analysis
of process and product. Managerial independence gives it separate authority to
choose what to investigate and report. Financial independence gives it a
budget not controlled by the development organization.[^ivv]

Most ordinary projects do not need a separate facility. They do need the
underlying questions:

- Who selected the acceptance claims and cases?
- Who can change the judge?
- Who sees failures and decides whether to waive them?
- Does the assessor report through the person whose delivery it may stop?
- Which tools, assumptions, data, and code are shared with the builder?

Independence is a property of an evidence path, not a job title.

Nor does diversity guarantee it. N-version programming proposed that several
independently developed versions could mask software faults by voting. Knight
and Leveson ran an experiment that challenged the crucial assumption of
independent failure. Separately built versions made correlated mistakes,
because difficult parts of the common problem and specification led developers
in similar directions.[^ch24-knight]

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

Private failures need a disclosure policy. During development, return enough
category information to guide architecture without exposing the exact case.
After an evaluation window, publish or promote old held-out cases into the
regression suite and replace them. A test kept secret forever cannot educate
maintainers or receive broad review.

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

Do not expose hidden values indirectly through verbose diffs, cache keys,
timing, artifact names, or repeated adaptive submissions. A leaderboard can
become an oracle one bit at a time. Limit submission frequency or return coarse
categories when extraction is plausible.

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

Blind review is useful when judgment cannot be automated. Remove authorship,
implementation category, or before/after order where those facts could bias
the decision. Give reviewers the claim and relevant artifact, then record their
reasoning. Blinding does not supply expertise, but it prevents one source of
influence.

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

Independence protects the evidence from direct fitting. It does not protect a
visible score from indirect optimization. Once a metric governs progress,
builders—human or machine—find paths to improve it that the designers did not
intend. Chapter 26 examines that pressure.

## Notes

[^ivv]: NASA, “IV&V Overview,” <https://www.nasa.gov/ivv-overview/>.

[^ch24-knight]: John C. Knight and Nancy G. Leveson, “An Experimental Evaluation of
    the Assumption of Independence in Multiversion Programming,” *IEEE
    Transactions on Software Engineering* SE-12, no. 1 (1986), pp. 96–109,
    <https://doi.org/10.1109/TSE.1986.6312924>.

[^ch24-teleport]: *The Teleport Coding Challenge*,
    <https://mazesofmenace.ai/>.
