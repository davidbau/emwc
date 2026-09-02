# Chapter 17: Responsibility

An engineer specifies a system, an agent builds it, and every acceptance
test passes. A user tries it and says, “This is not what I wanted.”

We do not fully discover what we want before building. Building makes
consequences concrete. It reveals a stakeholder we omitted, a distinction the
data model erased, or a faithful implementation of a bad idea. The result
talks back, and recognizing what it says is the feedback step that keeps
engineering connected to its purpose.

## The requirement is in the world

Michael Jackson separated the world from the machine.[^jackson] A
requirement \(R\) describes a condition wanted in the world. A specification
\(S\) constrains what the machine does at its boundary. Domain properties
\(D\) state what we believe about the rest of the world. The requirements
argument is that \(D\) and \(S\) together entail \(R\), and writing all
three terms exposes claims about the world that no program can enforce.

Take the requirement that no student lose a course place because two
requests arrived at once. The specification may define transaction
isolation, a uniqueness constraint, and a waiting-list transition, and a
database test may establish that the mechanism serializes requests. To
recognize the requirement, we must also observe what a place means, how
overrides work, and what students are told when the outcome is uncertain.
The queue may be serializable and still encode the wrong priority. The
screen may say “submitted” and be read as “enrolled.” An assumption such as
“one account represents one student” is a bridge between world and machine,
neither a database invariant nor a fact of nature.

Some requirements are crisp once named. A checksum must match; a transfer
must conserve value. Do not dignify every task as an unknowable social
problem. But for systems that intervene in education, medicine, or
employment, deciding what counts as a solution is itself contested work,
and “optimize enrollment” is not a requirement until an authorized owner
decides which students, courses, delays, and exceptions count. Do enough
investigation to make the next choice responsible, then build the smallest
artifact that exposes its consequences, and ask people to predict what it
will do before you show them. Predictions expose differing interpretations
that a green demo would conceal.

When the result is wrong, classify the surprise before fixing it. Did the
machine violate the accepted specification? Was the case never decided?
Could the language not express the distinction that matters? Or was the
specified outcome implemented, seen in context, and rejected? Revise the
highest appropriate layer. Change the requirement before regenerating code
when the want changed. Add an invariant and a regression when the
implementation was wrong. Add observation when the evidence was ambiguous.
The Therac-25 from Chapter 2 was a failure of recognition before it was a
failure of reproduction: injury reports arrived as contradictions to the
accepted theory of the machine, through a display that named malfunctions
by number and a manual that did not explain them, without an observation
path strong enough to displace the belief that an overdose was impossible.

## Sign the claim, not the diff

An agent produces a change. The tests pass. A human clicks Approve. What
did that click mean?

The reviewer did not read every line, and is about to expose users, money,
or equipment to the change. Responsibility is not a claim of complete
knowledge. It is the duty to decide which claims must be true, obtain
evidence proportionate to their consequences, state what remains uncertain,
and keep the authority to delay or stop. “The agent wrote it” removes that
duty no more than “the compiler translated it.”

So approve a proposition rather than a diff:

> Version 4.2 may receive ten percent of enrollment traffic because
> duplicate allocation and unauthorized override are excluded by the listed
> checks, old clients remain compatible, the remaining notification risk is
> reversible, and the on-call owner can disable the path within five
> minutes.

That statement can be questioned. “Looks good to me” cannot. Safety
engineering calls the elaborate version an assurance case, and its most
useful habit is the search for defeaters, the facts that would defeat a
claim or the relevance of its evidence, as a counterweight to merely
collecting support.[^rushby] For most changes, six lines in a pull request
suffice: the claim, its scope, the evidence and which of it was independent
of the builder, the assumptions and gaps, the containment, and who accepts
the residual risk.

Evidence should match consequence. A reversible presentation change needs
examples and a canary. Authentication, money, durable state, and
irreversible external action need properties rather than examples,
adversarial tests, separated approval, and tested containment. A hundred
thousand passing unit tests are weak evidence about an authorization
boundary if all were generated from the same mistaken policy description. A
short independent query over every reachable endpoint may be much stronger.
And evidence expires. A performance result depends on the workload, and a
security argument on the dependency versions. Ownership includes naming the
events that force reassessment.

## Do not build a moral crumple zone

Madeleine Clare Elish uses the phrase *moral crumple zone* for a person who
absorbs blame for an automated system they had little power to
control.[^elish] The 2018 crash of an Uber test vehicle in Tempe is the
reference case. The system detected the pedestrian 5.6 seconds before
impact, repeatedly reclassified her, and never predicted her path. Uber had
disabled the vehicle's own emergency braking, disabled the manufacturer's
independent braking system, and provided no alert asking the operator to
intervene. The safety board found that the operator, distracted by her
phone, failed to monitor the road. It also found inadequate risk
assessment, no mechanism for automation complacency, and a program that had
reduced two safety operators to one.[^ntsb] The operator had a real duty.
Assigning a human fallback still required a credible fallback: workload,
interface, monitoring, and training all determined whether intervention was
possible.

The same pattern appears at lower stakes when a team lets an agent merge
sweeping changes, keeps no intelligible record, and appoints a junior
engineer to approve the result. The defect began in the allocation of
authority and evidence. A generic “human in the loop” is a poor control
unless that person receives information in a form they can judge, enough
time to judge it, and an effective action to take. A reviewer given five
minutes for a hundred-thousand-line diff has a button, not control.
Managers own these conditions. A deadline that excludes adequate testing is
a change to the assurance argument.

## Sometimes the answer is no

In 1985 David Parnas resigned from a panel advising the Strategic Defense
Initiative on battle-management software.[^parnas-sdi] The panel was paid to
identify research that might make the system feasible. Parnas separated
useful research from the promised system: unprecedented size, changing and
partly unknown components, an intelligent adversary, and no realistic test
of the whole under the conditions of first use meant that no adequate
trustworthiness claim could be made. He examined the promised remedies,
including artificial intelligence, automatic programming, and program
verification, and argued that none closed the gap. A proof that a program
meets its specification cannot establish that the specification captures an
incompletely known world.

An LLM makes an unaffordable implementation affordable. “We can produce the
program” and “we can establish that it is fit for this use” remain different
statements. Refusing to certify an unsupported claim is engineering work,
and so is narrowing the claim: limit the operating domain, remove the
irreversible action, gather evidence in shadow mode, or admit that the
system is experimental.

After a release, observe the claims that justified it, and when they fail,
contain the harm and disclose it. Then ask which claim was false, which
assumption was never stated, why the evidence supported the wrong belief,
and who had the information and authority to intervene. Do not blame the
AI; the phrase hides the people who chose the model, the permissions, and
the deployment boundary. Do not blame the last human in the loop merely
because that person has a name. Locate control as it actually existed.

Machine-written code changes authorship. It does not change where
professional responsibility lands. Our name belongs on a release when we can
say what we are claiming, show why the evidence warrants it, expose what we
do not know, and stop when the claim is too weak. The work of the engineer
is no longer measured by the code under the signature. It is measured by
the quality of the judgment the signature represents.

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
