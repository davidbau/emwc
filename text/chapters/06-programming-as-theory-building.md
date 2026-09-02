# Chapter 6: Programming as Theory Building

An LLM agent can build a program before its owner understands what the
program does.

Ask for a course-registration system and in one session the agent may
produce a database, an API, authentication, a scheduler, an administrative
interface, and deployment configuration. A student can add a course and see
it on the screen. Then the questions begin. Can two sections of one course
meet at the same time? Can an instructor override a prerequisite? Can a
student lose a place because two requests arrived at once? Which of these
decisions is in the database, which is buried in application code, and
which has not been made at all?

The agent will answer every question. That does not mean the system has the
answer it gives. A model can describe a policy the code does not enforce, or
invent a rationale nobody held when the code was written.

Peter Naur named what is missing. Programming, he argued in 1985, is not
primarily the production of text. It is the construction of a
theory.[^naur] By theory he meant, following Gilbert Ryle, not a list of
propositions but the ability to act and to explain: to say how the world
maps onto the program, why this mapping was chosen, and how a new demand
resembles or differs from what the program already handles.

Naur's first case was a compiler for a language *L* on a computer *X*. A
second group used it to implement an extended language on a second
computer. They received annotated source, extensive design documents, and
personal advice. Yet their proposed extensions repeatedly ignored facilities
already in the design; they patched where the original group saw an
immediate use of existing machinery. The documentation described the
facilities. The inheritors did not recognize when to use them. Ten years
later the structure was still visible but had been made useless by what Naur
called amorphous additions.

Naur was describing human inheritors. His cases predate coding agents and
describe their central danger exactly. Complete source and abundant
documentation do not ensure that anybody holds the theory, and an LLM can
generate both faster than a theory can form. For most of software history a
million lines implied a large organization or a long time, and the theory
grew with the code. An agent breaks that relationship. One engineer can
generate a system with more components than they can name. The model's
context is not a substitute; it is discarded at the end of the session, and
the next session may give a different rationale.

## Give the distinctions a form

A theory lives in people. But a schema, a type, a state machine, or a small
language can force part of it to become explicit, give it a compact public
form, make some of its consequences checkable, and give people a vocabulary
for disputing it.

Suppose the registration agent represents an enrollment with two Booleans,
`approved` and `cancelled`. The representation admits four combinations.
What does `approved=true, cancelled=true` mean? A history, or a
contradiction? Does `false, false` mean pending, rejected, or wait-listed?
The agent will write conditions that make one reading work, and another
agent will infer a different reading in a nearby service. The problem is not
that Booleans are primitive. The important states have no names. Replace the
pair with

```text
Pending | Enrolled | Waitlisted(position) | Rejected(reason) | Withdrawn(time)
```

and a person can now dispute the model. Should `Waitlisted` carry a priority?
Can `Withdrawn` return to `Pending`? The representation has not answered
these questions. It has made them precise enough to answer.

A database schema does the same with teeth. A primary key on the
student–section pair rules out two current enrollments for one student in
one section. A check constraint excludes misspelled states. What the schema
does not do, such as enforce schedule compatibility or keep a history of
transitions, is now a visible design question rather than an accident
waiting in application code. Codd's insight in 1970 was that facts should be
identified by values rather than by position in a storage structure, so that
the storage can change underneath.[^codd] Generated code needs the same
separation between stable domain relations and changeable mechanism.

The rule is not “invent a language.” It is to use the smallest precise
representation in which the consequential choices fit naturally. Sometimes
that is a two-column table. Sometimes a domain deserves syntax. Cedar, a
policy language for authorization, can say

```cedar
permit(principal in Group::"instructors",
       action == Action::"changeGrade",
       resource is CourseRecord);
```

and evaluate every policy for a request, with any `forbid` overriding every
`permit` and a default of deny.[^cedar] Without such a surface, generated
authorization checks scatter across routes, controls, and middleware, and a
reviewer must reconstruct the effective policy from paths through the
program. The language does not decide which permissions are right. It lets
people ask exact questions. Can any contractor read a payroll record? Which
policy allowed this request?

Code has always served two audiences. A machine needs instructions, and
people need a medium in which to state and dispute exact ideas. It is
reasonable to expect people to write much less implementation by hand. It
does not follow that precise human-readable languages will disappear. They
move upward. A hundred human-owned policy rules may govern a hundred thousand
generated lines, and the code people write moves toward the decisions.

## Theory has an owner

A theory can be distributed. Nobody needs to understand the whole system at
implementation depth. But each consequential concept needs people who can
explain it, challenge it, and authorize its change, and ownership is not
authorship. The person responsible for enrollment policy may never have
written the generated service. They must still be able to recognize the
policy it embodies.

This is part of what I have elsewhere called the work of wanting: understand
the implications of a choice, specify it, attend to what came out, and
revise.[^wanting] No initial theory is complete. Using the system changes
our understanding of the activity it supports, and the language for the
distinctions we care about has to change with it. An LLM gives us
extraordinary capacity to build. It does not decide which consequence is
acceptable, or who has to live with it.

## Source notes

[^naur]: Peter Naur, [“Programming as Theory
    Building”](https://gwern.net/doc/cs/algorithm/1985-naur.pdf), 1985.

[^codd]: E. F. Codd, [“A Relational Model of Data for Large Shared Data
    Banks”](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks),
    *Communications of the ACM* 13(6), 1970.

[^cedar]: Cedar Policy Language, [reference guide](https://docs.cedarpolicy.com/).

[^wanting]: David Bau, [“The Art of
    Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html),
    2026.
