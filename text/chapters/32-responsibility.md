# Chapter 32: Responsibility

An agent produces a change. The tests pass. A human clicks **Approve**.

What did that click mean?

The reviewer probably did not read every line, yet is about to expose users,
money, data, or equipment to the change.

Responsibility is not a claim of complete knowledge. It is the duty to decide
which claims must be true, obtain evidence proportionate to their consequences,
state what remains uncertain, and act on what is learned. It also requires the
authority to delay, limit, or stop the work. Without those conditions, a human
approval is theater.

## Sign the claim, not the diff

The joint ACM/IEEE Software Engineering Code puts the public interest first and
assigns obligations not only to programmers but also to managers, educators,
reviewers, and people who certify and maintain systems.[^se-code] The ACM Code
requires comprehensive and objective evaluation of systems and their possible
risks. If major risks appear, they must be reported. If future risk cannot be
predicted reliably, the system requires repeated reassessment in use or should
not be deployed.[^acm-code]

“The agent wrote it” no more removes that duty than “the compiler translated
it” or “the contractor supplied it.”

A useful approval therefore names the proposition being approved:

> Version 4.2 may receive ten percent of enrollment traffic because duplicate
> allocation and unauthorized override are excluded by the listed checks, old
> clients remain compatible, the remaining notification risk is reversible,
> and the on-call owner can disable the path within five minutes.

That statement can be questioned. “Looks good to me” cannot.

Safety engineering has developed a more elaborate version of this idea: the
assurance case. It connects a claim to evidence through an explicit argument
and records the context and assumptions under which the inference is supposed
to hold. Rushby's guidance emphasizes *defeaters*: plausible facts or arguments
that would defeat a claim, an inference, or the relevance of its evidence.
Searching for defeaters counteracts the confirmation bias of merely collecting
support.[^assurance] An assurance case organizes judgment; it does not turn the
judgment into proof.

Most software changes do not need a wall-sized Goal Structuring Notation
diagram. They do benefit from a small *release warrant*:

1. **Claim.** What behavior or world effect are we relying on?
2. **Scope.** For which version, environment, workload, and affected people?
3. **Evidence.** Which static checks, tests, replays, measurements, reviews, or
   proofs support the claim, and which were independent of the builder?
4. **Assumptions and gaps.** What was simulated, omitted, sampled, or trusted?
5. **Containment.** How will deployment be limited, observed, and reversed?
6. **Decision.** Who accepts the residual risk, and who can stop the system?

This can be six lines in a pull request, or a maintained argument with
independent assessment for software that controls a medical dose.

## Match evidence to consequence

Classify a change by consequence and reversibility before choosing its checks.
A local, reversible presentation change may need examples, accessibility
checks, and a canary. Authentication, privacy, money, durable state, safety, or
irreversible external action demand stronger and more independent evidence:
properties instead of a few examples, migration rehearsal on realistic data,
adversarial testing, explicit failure models, separated approval, and tested
containment. Some claims merit formal models or proof. Others cannot be
established before deployment and require a deliberately limited experiment
with continuous reassessment.

The engineer who approves a change need not personally perform every check.
The engineer must know why those checks bear on the claim. A hundred thousand
passing unit tests are weak evidence about an authorization boundary if all
were generated from the same mistaken policy description. A short independent
query over every reachable endpoint may be much stronger.

Evidence also expires. A performance result depends on workload and hardware.
A security argument depends on threat and dependency versions. A safety claim
depends on operating conditions and procedures. Ownership includes naming the
events that force reassessment.

## Delegate operations, retain decisions

An agent may inspect a repository, edit files, execute tests, open a pull
request, deploy a preview, or operate production. Each is a grant of authority.
Make the grant explicit:

- the resources and environments in scope;
- permitted and prohibited actions;
- secrets and personal data it may access;
- spending, time, and concurrency limits;
- evidence it must preserve;
- conditions that require escalation; and
- actions that always require another principal.

Permissions are part of the engineering design, not a pop-up to click through.
Use narrow credentials and bounded environments so that an agent's operational
power does not exceed the evidence available to judge its work.

The agent can propose claims, run checks, identify missing evidence, and
challenge a release. It cannot decide whose interests count or accept a
consequence for someone who never gave it that authority.

A generic “human in the loop” is a poor control unless that person receives
information in a form they can understand, enough time and competence to
judge it, authority over the decision, and an effective action to take. A
reviewer given five minutes for a hundred-thousand-line diff has a button, not
control. An operator expected to rescue an automated process from a condition
the interface does not reveal has a title, not agency.

## Do not build a moral crumple zone

Madeleine Clare Elish uses the term *moral crumple zone* for a human who absorbs
blame for a complex automated system despite having limited control over its
behavior. Like the physical crumple zone of a car, the person nearest the
impact is made to bear the force produced elsewhere.[^crumple]

The 2018 fatal crash of an Uber developmental automated vehicle in Tempe shows
why the analysis must extend beyond either “the computer did it” or “the human
was responsible.” The driving system detected the pedestrian about 5.6 seconds
before impact but repeatedly reclassified her as a vehicle, bicycle, or other
object and did not predict her path. Uber had disabled automatic emergency
braking during autonomous operation to avoid erratic maneuvers, disabled the
Volvo production system that might brake independently, and provided no alert
asking the operator to intervene.[^uber]

The National Transportation Safety Board found that the operator, distracted
by her phone, failed to monitor the road. It also found inadequate risk
assessment, ineffective operator oversight, no adequate mechanism for
automation complacency, an inadequate safety culture, and insufficient state
oversight. The program had previously used two safety operators and later
assigned the monitoring and fallback work to one.

The operator had a real duty. Assigning a fallback human still required Uber to
design a credible fallback: workload, interface, monitoring, training,
safeguards, and management all affected whether intervention was possible.

The same pattern appears at lower stakes in agentic development. A team permits
an agent to merge sweeping changes, keeps no intelligible record of its
actions, and then appoints a junior engineer to approve the result. When it
fails, the engineer is blamed for insufficient review. The defect began in the
allocation of authority and evidence. Responsibility belongs partly to the
people who designed that allocation.

Managers therefore own technical conditions for responsible work. A deadline
that excludes adequate testing is a change to the assurance argument. A quota
that rewards merged output while punishing stops is a change to the control
system. A designated owner without access, staffing, or rollback authority is
an entry in a spreadsheet.

## Sometimes the technical answer is no

In 1985, David Parnas resigned from a nine-member Strategic Defense Initiative
panel on battle-management computing. The panel was paid to identify research
that might make the proposed missile-defense system feasible. Parnas separated
useful research from the promised system: unprecedented size, changing and
partly unknown components, hard real-time demands, an intelligent adversary,
and no realistic test of the complete system under the conditions of its first
use prevented an adequate trustworthiness claim.[^ch31-parnas]

Parnas examined the promised remedies—better methods, artificial intelligence,
automatic programming, and program verification—and argued that none closed
the gap between useful research progress and the stated trustworthiness claim.
In particular, a proof that a program meets a specification cannot establish
that an untrustworthy specification captures an incompletely known world.

An LLM may make an unaffordable implementation easy and help construct models,
tests, and proofs. “We can produce the program” and “we can establish that it
is fit for this use” remain different statements.

Refusing to certify an unsupported claim is engineering work. So is narrowing
the claim: limit the operating domain, remove an irreversible action, retain a
tested human procedure, gather evidence in shadow mode, or admit that the
system is experimental. Escalation is not a failure of teamwork when the
authorized decision-maker lacks material information.

## Responsibility after release

Approval is not the end of ownership. Observe the claims that justified the
release. Preserve evidence when they fail. Contain harm, notify the people who
need to act, and disclose consequences honestly. Then revise the specification,
checks, permissions, operating procedure, or organization that allowed the
failure—not merely the generated line where it surfaced.

An incident review should ask:

- Which claim was false?
- Which assumption failed or was never stated?
- Why did the available evidence support the wrong belief?
- Who had the information, authority, and opportunity to intervene?
- What durable mechanism will make the next decision better?

Do not blame “the AI.” That phrase obscures the people who chose the model,
context, permissions, evidence, deployment boundary, and response. Do not blame
the last human in the loop merely because that person has a name. Locate
control as it actually existed.

Machine-written code changes authorship. It does not change the destination of
professional responsibility. Our name belongs on a release when we can state
what we are claiming, show why the evidence warrants it, expose what we do not
know, and stop when the claim is too weak. The work of the engineer is no
longer measured by the code under the signature. It is measured by the quality
of the judgment the signature represents.

## Notes

[^se-code]: ACM/IEEE-CS Joint Task Force, “Software Engineering Code of Ethics
    and Professional Practice,” version 5.2,
    <https://www.computer.org/education/code-of-ethics>.

[^acm-code]: Association for Computing Machinery, “ACM Code of Ethics and
    Professional Conduct” (2018), especially principles 1.2 and 2.5,
    <https://www.acm.org/code-of-ethics>.

[^assurance]: John Rushby, *Understanding and Evaluating Assurance Cases*, NASA
    CR-2015-218802 (2015),
    <https://ntrs.nasa.gov/archive/nasa/casi.ntrs.nasa.gov/20160000772.pdf>.

[^crumple]: Madeleine Clare Elish, “Moral Crumple Zones: Cautionary Tales in
    Human-Robot Interaction,” *Engaging Science, Technology, and Society* 5
    (2019), pp. 40–60, <https://doi.org/10.17351/ests2019.260>.

[^uber]: National Transportation Safety Board, *Collision Between Vehicle
    Controlled by Developmental Automated Driving System and Pedestrian,
    Tempe, Arizona, March 18, 2018*, HAR-19/03 (2019),
    <https://www.ntsb.gov/investigations/AccidentReports/Reports/HAR1903.pdf>.

[^ch31-parnas]: David L. Parnas, “Software Aspects of Strategic Defense Systems,”
    *Communications of the ACM* 28, no. 12 (1985), pp. 1326–1335,
    <https://web.stanford.edu/class/cs99r/readings/parnas1.pdf>.
