# Agency: Languages for What Matters

An LLM agent can build a program before its owner understands what the program
does.

Ask for a course registration system and, in a single session, the agent may have
created a database, a web API, an authentication layer, a scheduling service,
an administrative interface, and a deployment configuration. Each part may
look reasonable. The application may run. A student can add a course and see
it appear on the screen.

Then the questions begin. Can two sections of the same course meet at the same
time? Can an instructor override a prerequisite? What happens to a waiting
list when the room changes? May an administrator inspect a student's medical
accommodation? Can a student lose a place because two requests arrived at
once? Which of these decisions is represented in the database, which is hidden
in application code, and which has not been made at all?

The agent can answer every question. That does not mean the system has an
answer. It is easy for a language model to describe a policy that the code does
not enforce, or to infer a rationale that nobody considered when the code was
written. Even an accurate explanation may expose a decision the human owner
never intended to make.

This is the new order of work. Traditionally, a small program grew alongside
its programmer's understanding. With an agent, implementation can run far
ahead. A large artifact arrives first, and its human owner must recover enough
of a theory to decide whether it is the right artifact.

The scarce skill is no longer telling the computer how to carry out every
step. It is learning what should happen, expressing the important choices
precisely, and recognizing whether the resulting system embodies them. Then,
because the first understanding was incomplete, doing it again.

This chapter calls that work **agency**.

## Big engineering became everybody's problem

For most of the history of software engineering, code production was a
limiting resource. A large codebase implied a large organization, a long
schedule, or both. By the time a project contained millions of lines, it had
usually accumulated component boundaries, interface owners, compatibility
requirements, test systems, release procedures, design reviews, and engineers
who had worked on it for years.

A junior engineer could contribute without specifying the whole system. The
organization supplied a local surface on which to work: implement this
interface, repair this behavior, maintain these tests. Other people had made
many of the surrounding decisions. Even when the decisions were imperfect,
they had names and owners.

Coding agents break the relationship between the size of an artifact and the
amount of human thought that preceded it. A single engineer can generate a
system with more components than they can name, using libraries they have not
studied and protocols whose failure modes they have never seen. The system can
cross the threshold of human comprehension on its first day.

Lines of code are not the same as conceptual complexity. An agent that writes
ten similar adapters has produced volume without ten independent ideas. But
volume still creates an inspection problem, and generated systems rarely add
volume alone. They add dependencies, representations, interfaces, background
jobs, fallback behavior, and interactions. Because another component is cheap
to request, the pressure that once forced a team to simplify before building
has weakened.

The old large organization had many people producing code and a smaller number
maintaining its conceptual structure. An LLM gives one programmer much of the
production capacity of such an organization. It does not supply the missing
organizational memory, independent judgment, or responsibility.

This is why techniques associated with unusually large projects now belong in
an ordinary software engineering course. State-machine models, conformance
suites, schemas, policy languages, deterministic replay, refinement
boundaries, and formal specifications were developed when systems became too
large or consequential for unaided intuition. Machine-written code brings the
same condition to small teams and individual programmers.

LLMs compress implementation time. They do not compress the work of deciding
what the system should mean.

## Three kinds of agency

The word *agent* makes several different capacities sound like one thing. For
this chapter, it helps to separate them.

**Operational agency** is the ability to act. A coding agent can search a
repository, edit files, run commands, inspect results, and continue. It has far
more operational agency than a code-completion system. Giving it more tools,
permissions, time, and memory increases this kind of agency.

**Epistemic agency** is the ability to find out. An engineer has epistemic
agency when they can answer questions about a system: which process changes a
row, why an invariant exists, what happens after a timeout, or which execution
first diverges from a reference. Search, traces, experiments, diagrams,
queries, and explanations all support epistemic agency. An LLM can be a
powerful instrument for it. It can locate relevant code, propose experiments,
translate notation, and help connect evidence scattered through a large
repository.

**Normative agency** is the authority and responsibility to decide what
matters. Should the instructor be permitted to override the prerequisite? Is a
rare lost update acceptable? Which facts about a student may the system
retain? What compatibility promise should bind future implementations? These
are not predictions about what users usually do. They are decisions about how
the system ought to behave.

A coding agent plainly has operational capacity and can contribute to
understanding. It can also predict normative judgments and imitate the
language in which people make them. But the people who deploy and live with
the system remain responsible for its choices. The model does not acquire
authority because its recommendation is articulate or statistically likely to
be accepted.[^wanting]

These distinctions reveal two symmetrical failures. We can deny the machine
operational agency and waste human attention performing work it could do. Or
we can hand the machine normative agency by failing to identify which
decisions require a human owner. Good engineering gives the agent room to act
while constructing a precise surface on which people can understand and judge
the consequential results.

## A program is a theory, not a pile of text

Peter Naur argued in 1985 that programming should be understood as **theory
building**.[^naur] The primary product is not the program text or its
documentation. It is knowledge held by the programmers: an account of how a
part of the world is mapped into the program, why that mapping was chosen, and
how the program should be changed when the world changes.

Naur described one team inheriting a well-documented compiler from another.
The new team could read the code and documents, yet proposed changes that
patched around facilities already latent in the compiler's design. The
original programmers immediately saw simpler changes that fit the structure.
What the second team lacked was not access to the artifact. It lacked the
theory through which the artifact made sense.

This explains a familiar experience. A programmer who understands a system
can often identify the right place for a feature before reading all the
relevant functions. A programmer without that understanding can read every
line and still attach the feature in the wrong place. Possessing the theory
means being able to explain and justify the system, answer new questions about
it, and recognize which new situations are analogous to old ones.

Naur's argument becomes more urgent when the program text is generated. The
traditional programmer formed at least part of the theory while struggling to
write the program. Naming a type, choosing a representation, tracing a failed
attempt, and discovering why an interface was insufficient all contributed to
understanding. An LLM can produce the artifact without requiring any person to
go through that process.

The resulting code may embody a coherent design. The problem is that no
responsible human necessarily possesses it. The model's working context is not
a durable substitute. It may be discarded at the end of the session, changed
by the next prompt, or contradicted by another run. Whether or not we wish to
call the model's internal activity a theory, it is not organizational knowledge
that can answer for the deployed system.

Documentation does not solve the problem by itself. Naur's point was precisely
that text cannot contain every judgment needed to apply a theory to new cases.
An agent can generate unlimited documentation while leaving the reader no more
capable of making a change.

But precise artifacts still matter. A schema, state machine, invariant, or
domain-specific language is not the theory in a person's mind. It can serve
four more modest purposes:

1. It forces the engineer to build part of the theory explicitly.
2. It provides a compact public projection of that theory.
3. It makes some consequences of the theory mechanically checkable.
4. It gives people a vocabulary with which to question, teach, and revise it.

The goal is not to pour all understanding into a document. It is to ensure
that the decisions we most need to preserve do not exist only as incidental
patterns in machine-written code.

## The work of wanting

Before we can specify a system, we must know what we want from it. That sounds
like the easy part. It is not.

Wanting something well requires at least three activities: understanding the
implications of a choice, specifying the choice, and recognizing it in the
result.[^wanting] These are not three project phases. They form a loop.

```mermaid
flowchart LR
  U[Understand<br/>What choices imply]
  S[Specify<br/>What must and may happen]
  B[Build<br/>Generate and integrate]
  R[Recognize<br/>Inspect what happened]

  U --> S --> B --> R
  R -->|surprise, failure, or a better idea| U
```

### Understand

To make an informed choice, we need some model of its consequences. “Use
eventual consistency” is not a meaningful preference if nobody understands
which stale observations users can see. “Retain records for seven years” is
not a complete choice if nobody has considered backups, derived data, audit
logs, or a user's request for deletion.

Understanding does not require predicting everything. It requires knowing
enough to identify the important uncertainties and alternatives. Often the
first useful output is not a requirement but a question: Can this event occur
twice? Who owns this relationship? Which system is authoritative? What
happens when these two policies conflict?

An LLM is useful here when it helps investigate rather than merely reassure.
Ask it to locate every writer of a field, enumerate alternative state
transitions, produce traces for competing designs, identify assumptions in a
proposal, or show examples that distinguish two interpretations. Its claims
should lead to code, queries, experiments, or source material that another
person can inspect.

### Specify

Once we understand enough to choose, the choice needs a representation. A
prose instruction such as “students should not have schedule conflicts” leaves
many questions unanswered. Do exams count? Are two online courses in conflict?
May an administrator override the rule? Is a ten-minute overlap allowed? Does
the system reject the second registration or flag it for review?

Underspecification is not an unusual drafting error. It is the normal state of
a new design. Natural language relies on shared background, charitable
interpretation, and the reader's knowledge of ordinary practice. These are
strengths in conversation and hazards at an implementation boundary. An LLM
is especially good at filling gaps with something plausible, allowing an
unmade decision to enter the system unnoticed.

Specification does not mean eliminating all freedom. A good specification
states both what is constrained and what is deliberately left open. A sorting
interface may require ascending order without choosing an algorithm. A storage
service may promise that acknowledged data survives a machine failure without
exposing its replication layout. The distinction between requirement and
implementation freedom is one of the most valuable things a specification can
say.

### Recognize

After the system is built, somebody must be able to see whether it embodies
the choice. Passing tests is evidence only for the behaviors those tests
observe. A polished interface may conceal a broken permission rule. A proof
that code refines an abstract specification does not establish that the
abstract specification describes the system people wanted.

Recognition therefore has to be designed. The system should report its
behavior in the vocabulary in which the decision was made. An authorization
system should be able to explain which policy allowed a request. A workflow
engine should display the domain-level transition it took. A generated schema
migration should describe lost or reinterpreted information. A differential
port should stop at the first semantically meaningful disagreement.

Recognition changes understanding. We see an outcome we did not anticipate,
discover that two requirements conflict, or realize that the specification
faithfully expressed a bad idea. Then we revise the theory, the specification,
and the system.

Iteration is not cleanup after a failed attempt. It is part of specification.

## From prose to a language

A conventional software engineering course often introduces UML at this
point. Complexity is difficult, so engineers draw class, sequence, state, and
deployment diagrams. The useful lesson is not the notation itself. It is that
engineers need representations above implementation code in which important
structure remains visible.

UML can serve that purpose. A class diagram can expose ownership and
dependency. A state diagram can make a protocol comprehensible. A sequence
diagram can reveal an ordering assumption. The trouble begins when learning
which arrow to draw substitutes for deciding what must be represented. A
general-purpose catalog of diagrams cannot tell us which distinctions matter
in a particular system, and an informal diagram that drifts away from the code
soon loses its authority.[^uml]

The modern subject is broader: **the design of languages for what matters**.
The language need not look like a programming language, and it need not be
invented from scratch. There is a progression of increasingly specialized
representations.

### Names and examples

A shared vocabulary is the smallest domain-specific language. Deciding that a
person is *eligible* for a course but not yet *enrolled*, or that a payment is
*authorized* but not yet *captured*, prevents distinct states from being
collapsed into one vague word.

Examples give the vocabulary consequences. Positive examples show intended
behavior. Negative examples identify a boundary. Paired examples that differ
in one fact are especially useful because they expose which distinction is
supposed to control the outcome.

### Schemas and types

A database schema is a theory of the domain made partly executable. It says
which entities exist, how they are identified, which relationships are
possible, and which facts must be present. Keys, cardinalities, uniqueness
constraints, and foreign keys turn some claims into enforced invariants.

A type definition does similar work inside a program. A union of `Pending`,
`Approved`, and `Rejected` makes a different theory than two Boolean fields
named `reviewed` and `accepted`. The first representation gives the states
names and excludes contradictory combinations. The second admits states that
some later code must remember to reject.

A class hierarchy can express a useful taxonomy and shared behavior. It can
also freeze the wrong taxonomy early. The question is not whether schemas,
types, or classes are modern. It is whether the representation makes the
important distinctions and invalid states visible.

### Contracts and properties

Preconditions, postconditions, invariants, and property-based tests describe
relations rather than examples. A transfer preserves the sum of balances. A
parser consumes an input or reports an error without reading outside it. A
retry does not cause an operation to take effect twice.

These forms are particularly useful with generated implementations. The agent
may choose a different algorithm tomorrow, while the property remains the
acceptance boundary.

### State machines and protocols

When order matters, a static schema is insufficient. A state machine names the
permitted transitions. A protocol adds communication among participants,
including messages that may be delayed, duplicated, or lost.

The state machine need not model the entire implementation. Its value often
comes from omitting details while preserving the choices that affect safety.
This is why a few hundred lines of a formal model can reveal an error hidden in
many thousands of lines of distributed-system code.

### Policies and domain-specific languages

When a recurring family of decisions deserves its own vocabulary, we may
build a domain-specific language. A policy language can express who may do
what. A build language can express artifacts and dependencies. A query
language can express which facts to retrieve without prescribing an access
algorithm. A game-description language can express maps, creatures, and rules
without exposing rendering or memory management.

DSLs offer compactness because they refuse to discuss most of computation.
Their strength is also their cost. Designing one requires enough domain
understanding to choose stable concepts, and enough language-design judgment
to give those concepts precise composition rules. A bad DSL can preserve the
wrong theory more efficiently than ordinary code.[^dsl]

The rule is not “invent a language.” It is:

> Use the smallest precise representation in which the consequential choices
> fit naturally.

Sometimes that is a table. Sometimes it is a schema plus constraints.
Sometimes an existing language such as SQL, regular expressions, TLA+, or
Cedar already supplies the right concepts. A new syntax is justified only
when the domain has recurring ideas that existing representations obscure.

## A specification surface

The code underneath may be too large for a person to read. The specification
surface cannot be.

A useful specification surface has several properties.

It is **small enough to inspect as a whole**. Compression is the point. If the
specification simply repeats the implementation at the same level, it has not
created leverage.

It is **precise about consequences**. Two people—or a person and a tool—should
not silently assign different meanings to the same construct. Precision may
come from formal semantics, an interpreter, validation rules, a reference
implementation, or carefully maintained conformance tests.

It **distinguishes decisions from freedom**. The surface says what later
implementations must preserve and what they may change.

It is **connected to the artifact**. A checker can reject violations, a
generator can construct part of the implementation, or a trace can connect a
runtime event back to the rule that governed it. A picture with no maintained
connection to the system may help conversation, but it is not an engineering
boundary.

It is **bidirectional**. Humans express choices through it, and the system
reports consequences through the same vocabulary. A policy file is more
useful when an access decision cites the matching rule. A state machine is
more useful when production traces name its states and transitions.

It is **versioned and tested**. The language itself evolves. Its semantics,
examples, validators, generators, and migrations are software and need the
same discipline as the artifacts they control.

Finally, it is **owned by a person or institution with authority to decide**.
A generated specification that nobody has examined merely moves the
machine-written code up one level.

This gives a useful relationship:

> LLMs expand implementations. Engineering languages compress decisions.

## How ambitious specification can become

Several major engineering efforts show what happens when different kinds of
decisions are made precise. Most predate modern coding agents. That is why they
are useful: they record what engineers learned when complexity exceeded what
people could manage by reading code.

### The web: a contract among competing implementations

The web platform is not specified by one diagram or one formalism. The HTML
Living Standard combines definitions, grammars, algorithms, state machines,
security rules, and explicit conformance requirements. ECMAScript uses a
carefully defined pseudocode language of abstract operations and
specification-only types. Web Platform Tests and Test262 exercise the same
requirements against independent implementations.[^web]

This specification has to describe legacy behavior as well as elegant new
designs. A browser cannot repair an awkward rule if changing it breaks pages.
Specifications, implementations, and tests therefore correct one another over
time. Compatibility is not a property of prose alone; it is an institutional
process for resolving disagreements among all three.

The lesson for LLM-written code is immediate. When implementations can be
produced cheaply, agreement becomes more valuable. An agent can write another
parser or runtime. It cannot make that implementation compatible by asserting
that it followed the standard. We need a common behavioral contract and
evidence independent of the producer.

### AWS and TLA+: a small model of a huge state space

Engineers at Amazon Web Services have used TLA+ specifications and model
checking to study distributed systems involving replication, consistency,
concurrency, failure, and recovery. Their production code was already precise
in one sense: a computer could execute it. It was too detailed in another: the
states relevant to a design error were buried among implementation choices.
The formal model retained the essential state transitions and correctness
properties while omitting most code-level machinery.[^aws]

This is specification as compression. Model checking then explores executions
that are individually possible but difficult for a human to imagine, and
returns a trace when a desired invariant fails.

An LLM can implement a distributed design before its owner has considered
rare message orderings. Faster implementation makes the model more necessary,
not less. The model creates a place where the design can be wrong before that
wrong design is multiplied across services and languages.

### FHIR: a language for a difficult domain

The FHIR healthcare standard defines resources, data types, cardinalities,
terminology bindings, invariants, extensions, profiles, capability statements,
and mappings. Its machine-readable structure definitions can support
validation, comparison, code generation, documentation, reports, and user
interfaces.[^fhir]

The difficulty is not merely serializing a medical record. The specification
must decide which concepts can be shared across hospitals and jurisdictions,
which variation must remain open, and how a local implementation can constrain
the general standard through a profile. A `Patient`, `Observation`, or
`Consent` resource is an engineered ontology with consequences for clinical
work, interoperability, and privacy.

An agent can generate data classes and conversion code from FHIR definitions.
It can help compare profiles or locate inconsistent constraints. It does not
remove the need for clinicians, institutions, and engineers to decide whether
the categories describe their world correctly. The more code can be generated
from a schema, the more authority the schema has—and the more carefully it
must be governed.

### Cedar: consequential choices in a small language

Cedar separates authorization policy from the surrounding application. Its
policies name principals, actions, resources, and conditions; its schema
defines the entities and actions an application recognizes; its semantics
determine authorization decisions; and analysis tools can ask questions about
the resulting policy.[^cedar]

This is a modest language controlling a consequential part of a large system.
Without it, an agent may scatter authorization checks through handlers,
queries, middleware, and user-interface code. No person can easily determine
the effective policy. Moving the rules onto a small, analyzable surface makes
them reviewable without requiring the reviewer to follow every execution path.

The policy language does not decide which permissions are right. It makes the
decision precise enough that people can disagree, test examples, find
unintended grants, and revise the policy.

### seL4: connecting the levels

The seL4 microkernel verification connects a high-level abstract specification
to an executable specification and then to a real C implementation through
machine-checked refinement proofs. Subsequent work has addressed security
properties and the connection from C to compiled binary.[^sel4]

The achievement is not that every fact about a computer was written in one
perfect document. It is a chain of representations, with an explicit claim at
each connection. It also has a boundary: compiler behavior, assembly, boot
code, hardware, and other assumptions must be stated and, where necessary,
handled by additional work.

This case disciplines the word *correct*. Correct with respect to which
specification? Under which assumptions? At which layer? A coding agent can
produce plausible code at every layer while leaving the connections among
them to hope. A refinement structure makes those connections the main object
of engineering.

### Teleport: recovering a specification from an artifact

The cleanest accounts of software development begin with a specification. A
legacy system rarely does. NetHack's behavior is distributed among C source,
global state, data tables, random-number calls, input timing, terminal output,
and decades of interactions that no document lists.

In the Teleport port, the original implementation serves as an executable
oracle. Recorded input, controlled randomness, state instrumentation, event
traces, screen comparison, and first-divergence localization progressively
turn implicit behavior into a specification surface. The comparator defines
which observations must agree. Each reproducible counterexample adds another
piece of durable knowledge.

This is a characteristic LLM-era specification effort. The agent can translate
more code than a person can review. Instead of trusting a source-level
resemblance, we construct an experiment that asks whether the old and new
systems produce the same relevant behavior. The specification grows through
iteration: observe a divergence, understand its cause, refine what is
recorded or compared, repair the implementation, and replay.

These cases are ambitious in different directions. The web specification has
enormous behavioral breadth and a long institutional life. TLA+ deliberately
shrinks an implementation to expose a huge state space. FHIR builds a shared
domain vocabulary. Cedar isolates a narrow but consequential decision. seL4
connects abstraction to machinery. Teleport recovers a contract from a system
that was built without one adequate written specification.

Ambition does not always mean writing more. It means constructing enough
representation and evidence to make the important claim answerable.

## Working with an LLM without surrendering the question

A prompt is a useful conversation. It is a weak place to preserve a system's
meaning. Prompts mix goals, examples, implementation suggestions, corrections,
and incidental context. Their interpretation depends on a model and a moment.
The next session may not contain the exchange in which a crucial distinction
was discovered.

The durable result of a productive conversation should therefore be an
artifact outside the conversation: a term in the schema, an invariant, a
counterexample, a transition, a policy rule, an acceptance test, or an
unresolved question with an owner.

The agent can help at every step.

### Use it to expose alternatives

Ask for several models of the domain, not one polished recommendation. What
changes if enrollment is a state of a student-course relationship rather than
an object? What if authorization belongs to the resource rather than the
route? Which requirements become easier or harder to state?

Alternatives reveal that a generated structure is a choice. Without them, the
first plausible class hierarchy can masquerade as reality.

### Ask for discriminating cases

Examples are most useful when they force two interpretations apart. Ask the
agent for the smallest case in which two proposed policies disagree, a trace
that reaches a disputed state, or an input that one grammar admits and another
rejects. Preserve good cases as tests or examples in the specification.

### Turn explanations into evidence

“Explain how authorization works” may produce an excellent essay that is
wrong. Ask the agent to accompany its account with the policy rule, call site,
query, trace, or test that supports each consequential claim. If no such
artifact exists, that is a finding.

### Make assumptions writable

Ask what the implementation assumes about ordering, identity, uniqueness,
failure, retries, and ownership. Then move each important assumption out of
prose. Put it in a constraint, type, state transition, model, assertion, or
test. The goal is not an impressive assumptions list. It is a system that
rejects or exposes violations.

### Ask the system to speak the domain language

Generate domain-level traces and explanations. When a request is denied, name
the relevant principal, action, resource, and policy. When a workflow fails,
name the state and attempted transition. When two ports diverge, report the
first game event or state field, not only a different screen hash.

If the only way to recognize the result is to read generated implementation
code, the specification surface is incomplete.

### Keep judgment outside the generation loop

The agent may help write the schema, checker, model, tests, and implementation.
It should not be the sole source of the requirement and the sole judge that the
requirement was met. Important acceptance evidence must have some independence
from the process that generated the candidate.

This does not require a human to write every check by hand. It requires a
human to know which claim the check represents, inspect the consequential
choices, and retain authority over changing the gate.

## A specification studio

Students learn this work by confronting a system that exceeds their immediate
understanding. A useful assignment begins with a generated course-management
service containing registration, prerequisites, waiting lists, staff roles,
and schedule conflicts.

The assignment is not to rewrite it. It is to acquire agency over it.

1. **Investigate.** Use code search, an LLM, database queries, and execution
   traces to discover the concepts and current behavior. Record contradictions
   and questions instead of resolving them silently.
2. **Choose one consequential area.** Enrollment state, authorization, or
   waiting-list promotion is enough. Draw its boundary and identify who has
   authority to decide its rules.
3. **Create the smallest useful language.** This might be a relational schema
   with constraints, a state machine, a Cedar policy, or a small DSL. Include
   positive examples, negative examples, and deliberately unspecified choices.
4. **Give it operational meaning.** Build a validator, interpreter, model
   checker, generator, or independent conformance suite. An LLM may do much of
   the implementation, but the class must be able to explain what the tool
   checks.
5. **Connect it to the system.** Reject violations or generate the relevant
   implementation. Make runtime traces refer back to the language's concepts.
6. **Introduce adversarial cases.** Concurrent requests, conflicting roles,
   repeated events, policy changes, and new stakeholder demands should reveal
   holes in the first model.
7. **Recognize and revise.** Decide whether each surprise is an implementation
   defect, a missing rule, a bad abstraction, or an intentional freedom.
   Change the theory and language before regenerating the code.

The final submission should include not just a working service but the history
of one changed idea. What did the team believe at first? Which observation
showed that the belief was inadequate? How did the specification language
change? Which new check now preserves the lesson?

That history demonstrates theory building more convincingly than a finished
diagram.

## Source code moves upward

It is reasonable to expect that less implementation code will be written by
hand. It does not follow that human-readable and human-writable formal
languages will disappear.

Code has two audiences. A machine needs an executable artifact. People need a
medium in which they can state and dispute precise ideas. Natural language is
indispensable for discovering goals and discussing consequences, but its
flexibility lets important distinctions remain tacit. Low-level implementation
code can be exact while overwhelming human attention. Schemas, types,
contracts, models, policies, and DSLs occupy the useful space between them.

The claim is not that people must read every generated line. It is that some
compact, precise, human-owned source of authority must remain. We may write a
hundred policy rules and generate a hundred thousand lines that enforce them.
We may write an abstract model and permit many implementations. We may define
a schema whose tools produce APIs, validators, migrations, and interfaces.

In each case, human-written code is not a leftover from an era before capable
models. It is the lever by which people exercise agency over machinery they
cannot inspect in full.

And the lever is never finished. We understand enough to specify; we build;
we attend to what came out; we discover that our categories were wrong or our
rules incomplete; and we improve the language. The purpose of precision is
not to avoid iteration. It is to make each iteration cumulative.

The machine can do the building. The engineer must make sure there remains a
place to want, to know what was asked for, to recognize what was made, and to
change their mind.

Then iterate.

## Source notes

[^wanting]: David Bau, [“The Art of Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html), 2026. The essay develops the loop of understanding implications, specifying a choice, recognizing the result, and taking responsibility for revision.

[^naur]: Peter Naur, [“Programming as Theory Building”](https://gwern.net/doc/cs/algorithm/1985-naur.pdf), 1985. Naur argues that the programmer's theory has primacy over program text and documentation, and describes the difficulty of transferring a design without transferring that theory.

[^uml]: Object Management Group, [*Unified Modeling Language 2.5*](https://www.omg.org/spec/UML/2.5/). UML remains a useful family of representations; the criticism here concerns treating command of its notation as a substitute for selecting and maintaining an authoritative model.

[^dsl]: Marjan Mernik, Jan Heering, and Anthony M. Sloane, [“When and How to Develop Domain-Specific Languages”](https://ir.cwi.nl/pub/10893/10893D.pdf), *ACM Computing Surveys* 37(4), 2005. The paper surveys the benefits, costs, design choices, and implementation approaches of DSL development.

[^web]: WHATWG, [*HTML Living Standard*](https://html.spec.whatwg.org/); TC39, [*ECMAScript Language Specification*](https://tc39.es/ecma262/); [Web Platform Tests](https://web-platform-tests.org/); and TC39, [Test262](https://github.com/tc39/test262).

[^aws]: Chris Newcombe, Tim Rath, Fan Zhang, Bogdan Munteanu, Marc Brooker, and Michael Deardeuff, [“Use of Formal Methods at Amazon Web Services”](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf), 2014.

[^fhir]: HL7, [FHIR `StructureDefinition`](https://hl7.org/fhir/R4/structuredefinition.html). Structure definitions describe FHIR resources, data types, extensions, and constraints and support validation and generation tooling.

[^cedar]: [Cedar Policy Language](https://cedarpolicy.com/) and the [Cedar reference guide](https://docs.cedarpolicy.com/). Cedar combines a human-readable authorization language, schemas, defined evaluation semantics, validation, and automated analysis.

[^sel4]: Gerwin Klein et al., [“seL4: Formal Verification of an Operating-System Kernel”](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract), and subsequent [binary verification work](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract).
