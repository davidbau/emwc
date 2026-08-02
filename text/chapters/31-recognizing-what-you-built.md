# Chapter 31: Recognizing What You Built

An engineer specifies a system, an agent builds it, and every acceptance test
passes. Then a user tries it and says, “This is not what I wanted.”

The easy response is to point to the specification. The useful response is to
look again.

We do not completely discover what we want before building. Building makes
consequences concrete. It reveals a stakeholder we omitted, a distinction the
data model erased, an interaction no example captured, or a perfectly faithful
implementation of a bad idea. The result talks back.

I have called this the work of wanting: understand the implications of a
choice, specify it, recognize the choice in what comes out, and then repeat.[^ch30-wanting]
Recognition is not a soft activity after engineering. It is the feedback step
that keeps engineering connected to its purpose.

## The requirement is in the world

Michael Jackson separated the world from the machine.
The machine is what we build. The requirement describes the condition we want
in the world. A specification describes behavior at the interface between the
two that should bring that condition about.[^world]

Consider a requirement that no student lose a course place because two
requests arrive concurrently. The machine specification may define transaction
isolation, a uniqueness constraint, and a waiting-list transition. Passing a
database test may establish that those mechanisms serialize requests and
preserve row uniqueness. To recognize the requirement, we must also observe
student identity, the meaning of a place,
administrative overrides, cross-listed sections, and what people are told when
the outcome is uncertain.

Separating world requirement from machine mechanism prevents this substitution:

```text
desired world: eligible students receive one fair, explainable allocation
       machine: rows, locks, queues, messages, screens
```

The machine can satisfy its local contract while the world-level claim fails.
The queue may be serializable and still encode the wrong priority. The screen
may report “submitted” while users reasonably read it as “enrolled.”

For every important requirement, write both sides:

- the world phenomena and people whose condition matters;
- the machine phenomena it can observe and control;
- assumptions connecting the two; and
- an observation by which an affected person can recognize the intended result.

An assumption such as “one account represents one student” is neither a
database invariant nor a fact of nature. It is a bridge between world and
machine. Make it visible.

## Specification and understanding develop together

Some requirements are crisp once named. A checksum must match. A transfer must
conserve value. A parser must accept a grammar. Do not dignify every programming
task as an unknowable social problem.

Other systems intervene in activities with several legitimate interests:
education, medicine, employment, communication, public benefits, or the work
of a large organization. Rittel and Webber called their planning examples
*wicked problems*: formulating the problem changes the proposed solution, there
is no uncontested measure of good, and action changes the situation being
understood.[^wicked]

Software in these domains contains tame subproblems and hard invariants. It
also makes choices that cannot be derived from code. “Optimize enrollment” is
not a requirement until an authorized owner decides which students, courses,
delays, conflicts, and exceptions count.

Do enough investigation to make the next choice responsible, then build the
smallest artifact that exposes its consequences. A prototype, schema, state
machine, policy model, simulated workflow, or shadow implementation can reveal
more than another page of adjectives. It produces states and outcomes that
stakeholders can inspect and contradict.

Donald Schön described professional design as a reflective conversation with
the situation. A practitioner makes a move, attends to the situation's
“back-talk,” and reframes the problem.[^schon] This is not an excuse for
permanent improvisation. Each turn should leave a sharper requirement,
language, test, or observation surface.

## Build a recognition plan

An acceptance plan asks whether the implementation meets stated claims. A
recognition plan asks how we will notice that the claims were incomplete or
the purpose was wrong.

Before building, identify:

1. **Who will look.** Include operators, affected users, domain experts,
   support staff, and downstream owners—not only the sponsor and implementer.
2. **What they will see.** Use actual workflows, domain-level traces, decisions,
   denials, delays, and side effects. A feature tour hides interactions.
3. **Which cases can discriminate.** Include boundaries, conflicts, repeated
   actions, failures, accessibility needs, unusual authority, and histories
   drawn from real use.
4. **What remains open.** Mark preferences and unresolved policy separately
   from hard invariants. Do not let generated implementation settle them
   accidentally.
5. **How surprise can stop the work.** Name a rollback, kill switch, escalation
   path, and person authorized to revise the requirement.

Then arrange several recognition moments. Review a model before implementation.
Walk through the real artifact before broad release. Shadow or pilot it where
effects are reversible. Observe production after users adapt. A design that
looked sensible in a meeting may create perverse workarounds a month later.

Ask people to predict before showing the result. What should happen when a
student with an override joins a full section? Which notice should arrive after
a payment timeout? Predictions expose different interpretations that a green
demo would otherwise conceal.

The agent can help generate counterexamples, personas, histories, and questions.
It cannot substitute a synthetic “user perspective” for people who bear the
consequence.

## Therac-25 did not make its failure recognizable

Between 1985 and 1987, six known Therac-25 radiation-therapy accidents delivered
massive overdoses, causing deaths and serious injuries. Leveson and Turner's
investigation shows interacting technical, human, and organizational causes,
not one notorious race condition.[^ch30-therac]

The operator interface frequently displayed cryptic numbered malfunctions that
manuals did not explain. Many ordinary pauses had no harmful consequence, and
operators were trained that the machine had so many safety mechanisms that an
overdose was virtually impossible. A single key resumed treatment after a
pause. The display could report no or low dose after an overdose.

Early patient injuries and operator observations did not fit the accepted
theory of the machine. In one accident there was no hard-copy treatment record
because printing was disabled. Manufacturer tests could not reproduce a later
“Malfunction 54,” and an engineer reportedly said overdose was impossible.
Only after another accident did a hospital physicist work closely with the
operator who remembered the exact sequence. They discovered that an experienced
operator's fast editing was necessary and learned to reproduce the condition.

The operators and patients were observing the world. The software's displays,
records, manuals, reporting channels, and manufacturer response made those
observations difficult to connect to the machine. Frequent meaningless alarms
trained operators not to attend. The prior safety argument trained the
organization not to believe contradictory evidence.

Recognition therefore requires more than collecting feedback. Preserve raw
evidence. Give failures domain meaning and severity. Join reports across sites.
Investigate contradictions to the safety model. Do not reject an observation
solely because the current implementation says it is impossible.

The required rigor grows with consequence. In a medical device, independent
interlocks, incident reporting, traceable dose records, and regulatory authority
must support recognition. A consumer tool may need a reversible pilot, support
taxonomy, and careful study of complaints. “Watch the metrics” is not a plan in
either case.

## Make comparison routine

Recognition is easier when old and new behavior can be placed side by side.
During GitHub's migration of critical Git operations to `libgit2`, its
Scientist framework ran control and candidate implementations on production
inputs, returned the control result, and compared outcomes and performance.
For one merge path, tens of millions of comparisons exposed defects in the old
implementation and performance problems in the new before cutover.[^ch30-scientist]

Parallel control-and-candidate execution works best for behavior intended to
remain equal. For an intentional product change, disagreement is not itself
failure. Still compare the properties meant to remain stable—authorization,
durability, cost, or latency—and route the intended difference to people
authorized to judge it.

Build domain-level diff reports. “JSON differs” is an implementation fact.
“Candidate promotes a lower-priority student,” “candidate sends two charges,”
or “candidate withholds a document after revocation” is recognizable evidence.

Sample aggregate behavior and individual histories. A conversion rate can hide
who paid the cost. One dramatic complaint can be unrepresentative. Keep both
views and state how cases were selected.

## Classify surprise before fixing it

When the result is wrong, resist the immediate patch. Put the surprise into one
of four provisional categories:

- **implementation defect:** the machine violated the accepted specification;
- **specification hole:** the important case was not decided;
- **bad abstraction:** the language could not express the distinction that
  matters; or
- **revised want:** the specified outcome was implemented, seen in context,
  and rejected.

The category is a hypothesis. Investigate it. A race that appears to be an
implementation defect may reveal that the specification never defined timeout
semantics. A complaint that appears to demand a new exception may reveal a bad
identity model. A statistically successful policy may still be one the owner
is unwilling to defend.

Revise the highest appropriate layer. Change the requirement or domain language
before regenerating code when the want changed. Add an invariant and regression
when the implementation was wrong. Add observation when the evidence was
ambiguous. Record the old belief and the fact that displaced it.

LLM development makes this loop urgent. The implementation can outrun our
ability to anticipate its consequences, and another plausible patch is always
cheap. Do not use generation speed to skip recognition. Use it to construct
more discriminating artifacts and to shorten the distance from surprise to a
revised, checkable choice.

Recognition ends in a decision: accept, revise, limit, or stop. That decision
has an owner. The final chapter asks what it means to own a system whose code
you did not personally write.

## Notes

[^ch30-wanting]: David Bau, “The Art of Wanting” (2026),
    <https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html>.

[^world]: Michael Jackson, “The World and the Machine,” *ICSE 1995*, pp.
    283–292, <https://doi.org/10.1145/225014.225041>; Pamela Zave and Michael
    Jackson, “Four Dark Corners of Requirements Engineering,” *ACM TOSEM* 6,
    no. 1 (1997), pp. 1–30, <https://doi.org/10.1145/237432.237434>.

[^wicked]: Horst W. J. Rittel and Melvin M. Webber, “Dilemmas in a General
    Theory of Planning,” *Policy Sciences* 4 (1973), pp. 155–169,
    <https://doi.org/10.1007/BF01405730>.

[^schon]: Donald A. Schön, *The Reflective Practitioner* (Basic Books, 1983).

[^ch30-therac]: Nancy G. Leveson and Clark S. Turner, “An Investigation of the
    Therac-25 Accidents,” *IEEE Computer* 26, no. 7 (1993), pp. 18–41,
    <https://www.cs.columbia.edu/~junfeng/08fa-e6998/sched/readings/therac25.pdf>.

[^ch30-scientist]: Vicent Martí, “Move Fast and Fix Things,” GitHub Engineering
    (2016), <https://github.blog/engineering/move-fast/>.
