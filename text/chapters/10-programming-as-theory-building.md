# Chapter 10: Programming as Theory Building

An LLM agent can build a program before its owner understands what the program
does.

Ask for a course-registration system and, in one session, the agent may create
a database, web API, authentication layer, scheduling service, administrative
interface, and deployment configuration. Each part may look reasonable. A
student can add a course and see it on the screen.

Then the questions begin. Can two sections of the same course meet at the same
time? Can an instructor override a prerequisite? What happens to a waiting
list when the room changes? May an administrator inspect a student's medical
accommodation? Can a student lose a place because two requests arrived at
once? Which of these decisions is represented in the database, which is hidden
in application code, and which has not been made at all?

The agent can answer every question. That does not mean the system has the
answer it gives. A language model can describe a policy the code does not
enforce or invent a rationale nobody considered when the code was written.
Even an accurate explanation may uncover a decision that no responsible person
intended to make.

This reverses the old order of work. A small program traditionally grew beside
its programmer's understanding. Naming a type, choosing a representation, and
repairing a bad design were part of learning what the system meant. With an
agent, the artifact can arrive first. The human inherits a large program on its
first day.

Peter Naur gave us a precise way to describe what is missing. Programming is
not primarily the production of text. It is the construction of a theory.[^naur]

## What Naur meant by a theory

Naur borrowed the sense of *theory* from philosopher Gilbert Ryle: not a list
of propositions, but knowing how to act and being able to support the action
with explanations, justifications, and answers to questions. For a programmer,
that means understanding how an activity in the world maps into the program,
why this mapping was chosen, and how it should change when the world changes.

A programmer who possesses the theory can do at least three things:

1. Explain how aspects of the world correspond to structures and behavior in
   the program, and which parts of the world were judged irrelevant.
2. Justify why the program has its particular structure by appealing to goals,
   constraints, alternatives, and experience.
3. Recognize how a new demand is similar to, or different from, facilities the
   program already has and incorporate it without destroying the design.

This is more than factual recall. A repository search can list every writer of
`enrollment.status`. Possessing the theory means knowing why enrollment has a
status, what the states mean to students and staff, which transitions require
authority, and whether a proposed new “provisional” state belongs in the same
model.

The theory is tested by change. A programmer who knows the current behavior but
cannot tell where a new requirement fits has learned a snapshot, not the
design.

## The compiler that could not teach itself

Naur's first case concerned a compiler for language *L* on computer *X*.
A second group used it to implement the modestly extended language *L+M* on
computer *Y*. They received annotated source, extensive design discussion,
and personal advice. Yet their proposed extensions repeatedly ignored
facilities documented in the existing structure. They proposed patches where
the original group immediately saw a simple use of the existing machinery.[^naur]

The documentation stated the relevant facilities, but the inheritors did not
recognize when to use them.

After about ten years without the original group's guidance, that structure was
still visible but had been made ineffective by what Naur called “amorphous
additions.” Each local patch bypassed machinery that could have served several
cases; the compiler retained the parts but lost the design.

Naur's second case was a real-time system for monitoring industrial production,
about 200,000 lines at each installation. The programmers who had designed and
installed it could diagnose failures largely from their ready knowledge and
the annotated code. Other programmers with documentation and training still
needed the original team's help to resolve misunderstandings. The missing
artifact was not one more manual. The missing condition was continued contact
with people who could apply the theory.

These cases predate coding agents, but they describe the central danger of
machine-written systems. Complete source and abundant documentation do not
ensure that anybody understands a design. An LLM can generate both at a rate
that makes the gap larger.

## Production is not understanding

For most of software history, a large codebase implied a large organization or
a long time. Before a project reached a million lines, it usually accumulated
interface owners, release procedures, compatibility promises, testing systems,
and engineers who had followed its changes for years. A new engineer received
a local task inside a conceptual structure maintained by other people.

An agent breaks the relationship between artifact size and prior human thought.
One engineer can generate a system with more components than they can name,
dependencies they have not studied, and failure modes they have never seen.
Lines of code are not conceptual complexity—ten generated adapters may embody
one idea—but generated systems also add representations, interfaces,
background jobs, fallback behavior, and interactions. The system can cross the
threshold of comprehension before anyone has built its theory.

The model's context is not a substitute. It may contain a useful account during
one session, but it is discarded, truncated, or replaced. Another model run may
give a different rationale. Whatever internal representation the model uses,
it is not organizational knowledge that can answer for the deployed system.

Nor does requesting more documentation solve the problem. An agent can produce
a hundred pages nobody has learned to use. Naur's claim is stronger: a text
cannot enumerate every future resemblance and judgment through which a theory
will be applied.

This does not make documentation futile. It changes its job. A useful artifact
helps a person acquire and exercise a theory. It does not pretend to contain the
theory in the reader's absence.

## Build theory deliberately

When implementation no longer forces understanding to grow at the same pace,
we need explicit practices that do.

### Start with consequential questions

Do not begin by asking the agent to summarize the repository. Begin with a
decision whose consequences matter:

```text
Who can change an enrollment after the deadline?
What fact makes a payment complete?
Which component is authoritative for an account balance?
What happens if this message is delivered twice?
Which behavior must remain compatible with the old release?
```

Use search, traces, database queries, tests, and experiments to answer. Require
the agent to attach evidence to each claim. “The worker is idempotent” should
lead to an idempotency key, uniqueness constraint, transaction, or replay—not
to a paragraph that sounds confident.

### Ask for alternatives and discriminating cases

A generated structure looks inevitable when it is the only one on the page.
Ask how the design changes if enrollment is a relationship rather than an
object, authorization belongs to a resource rather than a route, or a timeout
means “unknown” rather than “failed.”

Then find the smallest case in which the alternatives behave differently. A
good example exposes the decision: the same student, course, and time, with
only the override authority changed. Preserve these cases. They become the
examples and tests through which another person can learn the theory.

### Trace concepts in both directions

For every important domain concept, walk from the world into the program and
back:

```text
world event -> input -> validation -> state transition -> durable record
durable record -> query -> decision -> output -> consequence in the world
```

Locate competing writers, duplicated representations, caches, asynchronous
copies, and cleanup paths. Ask where authority enters and where information is
lost. A box-and-arrow diagram is useful if each box and arrow can be connected
to an interface, event, query, or owner.

### Explain a change before making it

Have the engineer and agent state how a requested change fits the existing
theory. Which concepts remain? Which distinction is new? Why does this component
own it? Which invariant changes? Which old behavior is no longer promised?

This is not a paperwork gate for every edit. It is a diagnostic for changes
whose correct location is uncertain. If the only explanation is “this function
was near the failing test,” the theory is not guiding the change.

### Teach the system

Understanding becomes more reliable when it has to support another mind. Ask a
student to explain one workflow with a concrete trace, defend one design choice
against an alternative, and predict the effect of a new requirement before
running it. Ask the listener to pose a case the explanation did not cover.

A generated architecture overview may begin this exchange. It cannot complete
it. The test is whether people can answer new questions and notice when they
cannot.

## Precise artifacts preserve decisions

A schema, state machine, invariant, or domain-specific language is not the
theory in a person's mind. It can still serve four important purposes:

1. force part of the theory to become explicit;
2. provide a compact public projection of it;
3. make some consequences mechanically checkable; and
4. give people a vocabulary for questioning, teaching, and revising it.

The Structure and Interpretation of Computer Programs describes computation as
a medium for expressing ideas and programming as a way to manage intellectual
complexity.[^sicp] That role does not disappear when a model writes most
implementation code. It moves upward. Human-readable languages become the
surface on which people state the distinctions they intend the much larger
artifact to preserve.

Readable source will therefore remain important because people need precise
forms in which they can think, not because a person must inspect every
generated line. Natural language is excellent for exploring a problem but
permits gaps and charitable interpretation. Low-level code can be exact while
drowning the decision in machinery. Schemas, types, tables, contracts, state
machines, policies, and small programs occupy the useful space between them.

The next chapters examine those representations. We will not search for one
universal notation. We will choose languages fitted to the claim: static
relationships, temporal behavior, or executable conformance.

## Theory has an owner

A theory can be distributed across a group. No one person needs to understand
the entire system at implementation depth. But each consequential concept must
have people who can explain it, challenge it, and authorize its change. The
interfaces between their theories need names and evidence too.

Ownership is not authorship. The person responsible for enrollment policy may
not have written the generated service or its schema. They must nevertheless be
able to recognize the policy embodied by it. A platform team may own message
delivery semantics while a product team owns what duplicate enrollment means.
Neither can silently delegate its decision to the other.

This is one part of what I have called the work of wanting: understand the
implications of a choice, specify it, attend to what came out, and revise.[^wanting]
The loop matters because no initial theory is complete. Using the system changes
our understanding of the activity it supports. A new stakeholder arrives. Two
rules conflict. An outcome we specified carefully turns out to be one we do not
want.

Iteration is not the repair of an embarrassing first draft. It is how the
theory stays connected to a changing world.

An LLM gives us extraordinary operational capacity. It can also search a
repository, construct traces, compare alternatives, and propose experiments.
Neither capacity decides which consequence is acceptable or who must live with
it. Chapter 11 turns those human decisions into shared languages that people
can inspect and machines can enforce.

## Notes

[^naur]: Peter Naur, [“Programming as Theory Building”](https://gwern.net/doc/cs/algorithm/1985-naur.pdf), 1985, later collected in *Computing: A Human Activity*. Naur presents the compiler and industrial-system cases as firsthand or reported firsthand experience, but deliberately anonymizes the organizations and systems.

[^sicp]: Harold Abelson and Gerald Jay Sussman with Julie Sussman, [preface to *Structure and Interpretation of Computer Programs*](https://lfe.gitbooks.io/sicp/content/fm/preface-1.html), first edition.

[^wanting]: David Bau, [“The Art of Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html), 2026.
