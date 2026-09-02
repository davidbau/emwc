# Chapter 17: Responsibility

An engineer specifies a system, an agent builds it, and every acceptance
test passes. A user tries it and says, “This is not what I wanted.”

Building makes consequences concrete. It reveals an omitted stakeholder, an
erased distinction, or a faithful implementation of a bad idea. Recognizing
what the result says keeps engineering connected to its purpose.
We learn what we want partly by seeing what our first specification actually
produces. The obligation is to stay present for that answer.

## The requirement is in the world

Michael Jackson separated the world from the machine.[^jackson] A requirement
\(R\) describes a wanted condition in the world. A specification \(S\)
constrains the machine. Domain properties \(D\) state our beliefs about the
rest. The argument \(D, S \vdash R\) exposes claims no program can enforce.

Suppose no student should lose a place because two requests arrive at once.
Transaction isolation can serialize the requests. It cannot decide priority,
the meaning of a place, or what “submitted” tells a student. “One account
represents one student” is a bridge between world and machine, not a fact of
nature.

Some requirements are crisp: a checksum must match and a transfer must
conserve value. In education, medicine, or employment, “optimize” remains
empty until an authorized owner decides whose outcomes and exceptions count.
A small artifact can expose consequences that a product vision hides. We
should not make every requirement mysterious. We should also not hide a
contested choice inside a metric and call the number objective.

A surprise may violate the specification, expose an undecided case, or
invalidate the wanted outcome. Therac-25 injury reports contradicted the
accepted theory of the machine. Numbered malfunctions and an opaque manual
kept that evidence from displacing the belief that overdose was impossible.
If we patch the lowest visible symptom every time, the wrong requirement can
survive perfectly implemented. Classification tells us which layer must
move.

## Sign the claim, not the diff

An agent produces a change. The tests pass. A human clicks Approve. What
did that click mean?

The reviewer did not read every line, yet will expose users, money, or
equipment to the change. Responsibility does not require complete knowledge.
It requires claims, proportionate evidence, named uncertainty, and authority
to stop. “The agent wrote it” changes none of these.

So approve a proposition rather than a diff:

> Version 4.2 may receive ten percent of enrollment traffic because
> duplicate allocation and unauthorized override are excluded by the listed
> checks, old clients remain compatible, the remaining notification risk is
> reversible, and the on-call owner can disable the path within five
> minutes.

That statement can be questioned. “Looks good to me” cannot. An assurance
case also searches for defeaters: facts that defeat a claim or its
evidence.[^rushby] Even a short review can name the claim, scope, independent
evidence, gaps, containment, and owner. This is a more honest signature than
pretending we read everything. It says
what we believe, why, and what could still prove us wrong.

Evidence should match consequence. A reversible presentation change may need
examples and a canary. Money, authorization, and irreversible action require
stronger, independent evidence and tested containment. A hundred thousand
tests derived from one mistaken policy are weak evidence about that policy.
Evidence also expires when workloads or dependencies change.

Our responsibility includes naming the events that reopen the argument. A
security claim tied to one dependency graph does not silently survive its
replacement.

## Do not build a moral crumple zone

Madeleine Clare Elish calls a powerless person blamed for an automated system
a *moral crumple zone*.[^elish] In the 2018 Uber test-vehicle crash, the
system detected a pedestrian 5.6 seconds before impact but never predicted
her path. Uber had disabled both automated braking systems and gave the
operator no alert. The safety board faulted the distracted operator and the
program's risk assessment, monitoring, and reduction from two operators to
one.[^ntsb] A human fallback needs a credible chance to intervene.

The same pattern appears when an agent merges sweeping changes and a junior
engineer approves them without an intelligible record. A generic “human in
the loop” has no control without usable information, time, and an effective
action. A reviewer given five minutes for a hundred-thousand-line diff has a
button. We should locate authority where it actually exists. Otherwise the last
person in the chain receives responsibility without the means to exercise it.

## Sometimes the answer is no

In 1985 David Parnas resigned from a panel advising the Strategic Defense
Initiative.[^parnas-sdi] Its unprecedented size, changing components,
intelligent adversary, and untestable first-use conditions defeated an
adequate trustworthiness claim. Artificial intelligence, automatic
programming, and verification did not close the gap. A proof cannot show
that a specification captures an incompletely known world.

An LLM can make an unaffordable implementation affordable. Production and
fitness for use remain different claims. Engineering may narrow the operating
domain, remove irreversible action, or refuse to certify the system.

Sometimes “no” is the only accurate result of the analysis. That refusal is
not a failure to build. It is a judgment that the available evidence cannot
carry the proposed consequence.

After release, failed claims require containment and disclosure. “The AI did
it” hides the people who chose the model, permissions, and deployment
boundary. Blaming the last named human can hide the same allocation of
control.

Machine-written code changes authorship, not professional responsibility. A
signature represents the claim, its evidence, its unknowns, and the decision
to stop when those are too weak. This is where our work lands. We may type
less of the program, but we remain
answerable for the quality of the judgment that lets it act in the world.

## Source notes

[^jackson]: Michael Jackson, [“The World and the
    Machine”](https://doi.org/10.1145/225014.225041), ICSE 1995.

[^rushby]: John Rushby, [*Understanding and Evaluating Assurance
    Cases*](https://ntrs.nasa.gov/archive/nasa/casi.ntrs.nasa.gov/20160000772.pdf),
    NASA CR-2015-218802, 2015.

[^elish]: Madeleine Clare Elish, [“Moral Crumple Zones: Cautionary Tales in
    Human-Robot Interaction”](https://doi.org/10.17351/ests2019.260),
    *Engaging Science, Technology, and Society* 5, 2019.

[^ntsb]: National Transportation Safety Board, [*Collision Between Vehicle
    Controlled by Developmental Automated Driving System and Pedestrian,
    Tempe, Arizona, March 18,
    2018*](https://www.ntsb.gov/investigations/AccidentReports/Reports/HAR1903.pdf),
    HAR-19/03, 2019.

[^parnas-sdi]: David L. Parnas, [“Software Aspects of Strategic Defense
    Systems”](https://web.stanford.edu/class/cs99r/readings/parnas1.pdf),
    *Communications of the ACM* 28(12), 1985.
