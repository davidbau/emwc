# Chapter 31: Recognizing What You Built

An engineer specifies a system, an agent builds it, and every acceptance test
passes. Then a user tries it and says, “This is not what I wanted.”

We do not completely discover what we want before building. Building makes
consequences concrete. It reveals a stakeholder we omitted, a distinction the
data model erased, an interaction no example captured, or a perfectly faithful
implementation of a bad idea. The result talks back.

I have called this the work of wanting: understand the implications of a
choice, specify it, recognize the choice in what comes out, and then repeat.[^ch30-wanting]
Recognition is not a soft activity after engineering. It is the feedback step
that keeps engineering connected to its purpose.

## The requirement is in the world

Michael Jackson separated the world from the machine. The machine is what we
build. A requirement (R) describes a condition wanted in the world. A
specification (S) constrains phenomena shared by the machine and world; domain
properties (D) state what we believe about the rest of the world. The usual
requirements argument is

\[
                       D, S \models R.
\]

In words: if the domain assumptions hold and the machine obeys its
specification, the requirement follows.[^world] Writing all three terms exposes
claims about the world that no program can enforce.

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

An assumption such as “one account represents one student” is a bridge between
world and machine, neither a database invariant nor a fact of nature.

## Specification and understanding develop together

Some requirements are crisp once named. A checksum must match. A transfer must
conserve value. A parser must accept a grammar. Do not dignify every programming
task as an unknowable social problem.

Other systems intervene in activities with several legitimate interests:
education, medicine, employment, communication, public benefits, or the work
of a large organization. Rittel and Webber introduced *wicked problems* in a
1973 paper about social planning. Their ten properties included the absence of
a definitive formulation or stopping rule, judgments of better or worse rather
than true or false, and interventions whose consequences cannot simply be
undone.[^wicked] The label should not inflate an ordinary coding task. It names
problems in which deciding what counts as a solution is itself contested work.

“Optimize enrollment” is not a requirement until an authorized owner decides
which students, courses, delays, conflicts, and exceptions count.

Do enough investigation to make the next choice responsible, then build the
smallest artifact that exposes its consequences. A prototype, schema, state
machine, policy model, simulated workflow, or shadow implementation can reveal
more than another page of adjectives. It produces states and outcomes that
stakeholders can inspect and contradict.

Donald Schön described professional design as a reflective conversation with
the situation. In his architecture-studio example, a student draws buildings
on a sloping site; the drawing reveals a conflict between the contour, access,
and the proposed geometry, which changes the next move and eventually the
framing of the problem.[^schon] Software prototypes, schemas, and traces talk
back in the same concrete sense. Each turn should leave a sharper requirement,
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

Review a model before implementation, the real artifact before broad release,
and production after users adapt. Shadow or pilot effects that can be made
reversible.

Ask people to predict before showing the result. What should happen when a
student with an override joins a full section? Which notice should arrive after
a payment timeout? Predictions expose different interpretations that a green
demo would otherwise conceal.

An agent can generate counterexamples and histories, but its synthetic “user
perspective” cannot substitute for people who bear the consequence.

## Therac-25 did not make its failure recognizable

Between 1985 and 1987, six known Therac-25 radiation-therapy accidents delivered
massive overdoses, causing deaths and serious injuries. Leveson and Turner's
investigation shows interacting technical, human, and organizational causes,
not one notorious race condition.[^ch30-therac]

The operator interface displayed cryptic numbered malfunctions that manuals did
not explain. Many pauses had no harmful consequence, and operators were told
that the machine's safety mechanisms made overdose virtually impossible. One
key resumed treatment. The display could report no or low dose after an
overdose. Software inherited from the earlier Therac-20 had operated behind
independent hardware interlocks; the Therac-25 depended much more heavily on
the software itself.

Early injuries and operator observations did not fit the accepted theory of the
machine. At Tyler, Texas, an experienced operator entered an X-ray treatment,
quickly corrected it to electron mode, and saw “Malfunction 54.” The patient
reported an electric shock; the console reported no meaningful dose. After a
second accident, the hospital physicist and operator reconstructed the fast
editing sequence and reproduced the malfunction. A race between the editing
and setup tasks could leave the display showing the new mode while treatment
used stale setup data. A different race contributed to a later Yakima accident;
the history cannot be reduced to one bug.

Cryptic displays, missing records, frequent harmless alarms, weak reporting
across sites, and the manufacturer's safety theory made patient and operator
observations difficult to connect to the machine. A recognizability design for
such a device needs independent interlocks, traceable dose records, meaningful
alarms, incident reporting, and authority to stop treatment.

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

## Classify surprise before fixing it

When the result is wrong, resist the immediate patch. Put the surprise into one
of four provisional categories:

- **implementation defect:** the machine violated the accepted specification;
- **specification hole:** the important case was not decided;
- **bad abstraction:** the language could not express the distinction that
  matters; or
- **revised want:** the specified outcome was implemented, seen in context,
  and rejected.

The category is provisional. A race may reveal that the specification never
defined timeout semantics; a requested exception may expose a bad identity
model.

Revise the highest appropriate layer. Change the requirement or domain language
before regenerating code when the want changed. Add an invariant and regression
when the implementation was wrong. Add observation when the evidence was
ambiguous. Record the old belief and the fact that displaced it.

LLM development makes this loop urgent. The implementation can outrun our
ability to anticipate its consequences, and another plausible patch is always
cheap. Do not use generation speed to skip recognition. Use it to construct
more discriminating artifacts and to shorten the distance from surprise to a
revised, checkable choice.

Recognition ends in an owned decision: accept, revise, limit, or stop.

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
