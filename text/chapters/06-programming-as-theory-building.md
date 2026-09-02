# Chapter 6: Programming as Theory Building

An LLM agent can build a program before its owner understands what the
program does. Ask for a course-registration system and in one session it may
produce a database, an API, authentication, a scheduler, an administrative
interface, and deployment configuration. Then the questions begin.

Can two sections meet at once? Can an instructor override a prerequisite?
Can two requests cost a student a place? Some answers are in the database,
some in application code, and some nowhere.

The agent will answer every question. That does not mean the system has the
answer it gives. A model can describe a policy the code does not enforce, or
invent a rationale nobody held when the code was written.
What, then, do we need to understand before we can responsibly change the
program? The source is necessary, but Naur's case shows why it is not enough.

Peter Naur named what is missing. Programming, he argued, is the construction
of a theory.[^naur] He meant the ability to explain how the world maps onto
the program, why, and how a new demand differs from old ones. A theory lets a
programmer answer questions the original documents never anticipated.

Naur described a compiler for a language *L* on a computer *X*. A second
group adapted it to an extended language and another computer. They received
annotated source, design documents, and personal advice. Yet they patched
where the original group saw an immediate use of existing machinery. Ten
years later, amorphous additions had made the original structure useless.

His case concerned people, but agents break the old relationship between
code and theory. One engineer can generate more components than they can
name. Source and documentation may grow faster than understanding. A model's
temporary context is no substitute for an owner who can explain the system.

We do not need every owner to understand every line. We do need someone to
recognize when a proposed change fits the system's ideas and when it changes
them. Otherwise the code accumulates explanations that cannot all be true.

## Give the distinctions a form

A schema, type, state machine, or small language can give part of a theory a
compact public form. Its consequences become checkable and its distinctions
debatable. The repository can then enforce some of what its owners mean.

Suppose an enrollment has two Booleans, `approved` and `cancelled`. What does
`true, true` mean? Does `false, false` mean pending, rejected, or wait-listed?
The important states have no names. Replace the pair with

```text
Pending | Enrolled | Waitlisted(position) | Rejected(reason) | Withdrawn(time)
```

and a person can dispute the model. Should `Waitlisted` carry a priority?
Can `Withdrawn` return to `Pending`? The questions are now precise.

A primary key on the student-section pair rules out duplicate current
enrollments. A check constraint excludes misspelled states. Missing rules,
such as schedule compatibility, remain visible. Codd's relational model
identified facts by values rather than positions in storage.[^codd] The
domain relation survives a change in mechanism.

This is what a good representation buys us. It does not settle the policy.
It gives us a small surface on which to argue about the policy precisely.

The smallest precise representation may be a two-column table. Some domains
deserve syntax. Cedar can express an authorization policy as

```cedar
permit(principal in Group::"instructors",
       action == Action::"changeGrade",
       resource is CourseRecord);
```

It evaluates every policy for a request. Any `forbid` overrides every
`permit`, and the default is denial.[^cedar] Without this surface,
authorization checks scatter across routes and middleware. The language does
not choose the right permissions. It makes questions about them exact.

Code serves machines with instructions and people with exact ideas. As
agents produce more implementation, human-written code moves toward the
decisions. A hundred owned policy rules may govern a hundred thousand
generated lines.

## Theory has an owner

A theory can be distributed, but each consequential concept needs an owner
who can explain and change it. Ownership is not authorship. The person
responsible for enrollment policy may never write the generated service, yet
must recognize the policy it embodies.

I have called this the work of wanting: understand a choice, specify it,
attend to what came out, and revise.[^wanting] An LLM expands our capacity to
build. It does not decide which consequences are acceptable or who must live
with them.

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
