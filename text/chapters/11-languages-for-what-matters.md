# Chapter 11: Languages for What Matters

Suppose the course-registration agent represents an enrollment with two
Boolean fields:

```text
approved
cancelled
```

The representation admits four combinations. What does `approved=true,
cancelled=true` mean? Is it historical information—this enrollment was once
approved and later cancelled—or a contradictory current state? Does
`false,false` mean pending, rejected, wait-listed, or not yet considered?

The agent will write conditions that make one interpretation work. Another
agent will infer a different interpretation in a nearby service. The problem
is not that Boolean variables are too primitive. The problem is that the
important states have no names.

Replace the pair with:

```text
Pending | Enrolled | Waitlisted(position) | Rejected(reason) | Withdrawn(time)
```

Now a person can dispute the model. Should `Waitlisted` carry a priority as
well as a position? Can `Withdrawn` return to `Pending`? The representation has
not answered every question. It has made the questions precise enough to
answer.

An engineering language gives names and composition rules to the distinctions
a system must preserve. It may be a set of
types, a database schema, a table, a diagram, a policy notation, or a few lines
of purpose-built syntax. Its value comes from what it refuses to leave vague.

## Code is a lever, not a residue

It is reasonable to expect people to write less implementation code by hand.
It does not follow that human-readable and human-writable formal languages will
disappear.

Code has always served two audiences. A machine needs instructions. People need
a medium in which they can state and dispute exact ideas. Natural language is
indispensable for discovering goals, but its flexibility lets important gaps
remain tacit. Low-level implementation code can be exact while overwhelming
human attention. A compact language between the two gives an engineer leverage
over machinery too large to inspect.

A hundred human-owned policy rules may govern a hundred thousand generated
lines. A schema may generate storage classes, validators, APIs, migrations, and
forms. A state model may constrain several implementations in different
languages. The code people write moves toward the decisions.

The rule is not “invent a DSL.” It is:

> Use the smallest precise representation in which the consequential choices
> fit naturally.

Sometimes the right language is a two-column table.

## Begin with vocabulary

A shared vocabulary is the smallest domain-specific language. A payment can be
*authorized* without being *captured*. A student can be *eligible* without
being *enrolled*. A job can be *accepted* without having *started*. Each pair
prevents one convenient word from hiding two different commitments.

Write a term with:

- a one-sentence definition;
- examples that belong and examples that do not;
- the identity of the thing being named;
- the events that make the term true or false;
- the owner authorized to change its meaning.

Paired examples are particularly valuable. Hold every fact fixed except one
and show that the outcome changes. If an instructor override is the disputed
distinction, compare the same registration with and without that authority.
The pair teaches more than ten ordinary examples because it reveals which fact
controls the decision.

Vocabulary without enforcement still drifts. The next step is to choose a form
that gives the words consequences.

## Schemas are theories with teeth

A relational schema says which entities exist, how they are identified, and
which relationships and facts may be stored. Keys, foreign keys, uniqueness,
nullability, and checks turn some of the theory into rejection rules.

```sql
CREATE TABLE enrollment (
    student_id  BIGINT NOT NULL REFERENCES student(id),
    section_id  BIGINT NOT NULL REFERENCES section(id),
    state       TEXT NOT NULL CHECK
                (state IN ('pending', 'enrolled', 'waitlisted',
                           'rejected', 'withdrawn')),
    PRIMARY KEY (student_id, section_id)
);
```

This humble definition rules out two current enrollment records for the same
student-section pair and excludes misspelled states. It does not enforce
schedule compatibility, represent wait-list order, or preserve a history of
state changes. Those omissions are now visible design questions.

In 1970, IBM researcher E. F. Codd objected that database users had to navigate
the storage system's trees and pointer networks. He represented a fact as a
tuple in an *n*-ary relation: rows and columns identified by values rather
than physical position. Relational operations could then select, project, and
combine facts while the system changed indexes or layouts underneath.[^codd]
Codd called this *data independence*. Generated code needs the same separation
between stable domain relations and changeable storage mechanisms.

Types provide the same leverage. A sum type excludes contradictory states; a
`StudentId` excludes arbitrary integers; units distinguish seconds from
milliseconds. Use inheritance only for a stable substitutability relation.
Making `Instructor` and `Student` disjoint subclasses of `Person`, for example,
misrepresents a graduate instructor who is both: temporary roles are not
identities.

## Tables and diagrams

Some rules are easiest to inspect as tables. A decision table crosses account
state, authorization, and action; a compatibility matrix makes version and
migration direction explicit.

A traditional software engineering course often teaches UML here. UML offers
class, state, sequence, component, deployment, and other diagrams under a
standard notation.[^uml] Any one of them may answer a useful question. A class
diagram can expose ownership. A sequence diagram can reveal an ordering
assumption. A state diagram can make an illegal transition obvious.

Notation does not select the question. A diagram of every class may convey less
than six boxes showing authority and data flow. An informal sequence diagram
also ceases to be evidence when it drifts from the code.

For every diagram, state:

```text
question answered
facts intentionally omitted
source of identities and relationships
mechanism that keeps it current
owner and review point
```

Generate views from authoritative schemas and traces when possible. When a
diagram itself is authoritative, connect it to validation or generation. A
picture can be excellent thinking and poor configuration; those are different
jobs.

## When a domain deserves a language

A recurring family of decisions may deserve its own language. Build languages
for authorization, build dependencies, network configuration, data queries,
workflow, hardware instructions, or game content because the domain has
concepts that general-purpose control flow obscures.

A DSL gains power by refusing to discuss most computation. An authorization
language speaks of principals, actions, resources, and conditions, not sockets
and database clients. A build language speaks of inputs, outputs, dependencies,
and actions, not interactive user sessions. This restriction makes analysis
possible.

It also makes language design expensive. Mernik, Heering, and Sloane's survey
notes that DSLs can offer substantial gains in expressiveness and use within a
domain, but require both domain knowledge and language-development
expertise.[^dsl] A bad DSL preserves the wrong theory more efficiently than
ordinary code.

Before creating syntax, answer:

1. What recurring decisions will authors express?
2. Who are the authors and reviewers?
3. Which invalid programs must be rejected?
4. What does each valid construct mean?
5. Which composition laws are required?
6. How will the language be interpreted, compiled, or checked?
7. How will versions migrate?
8. How can a running decision be explained in source terms?

Start with an internal representation and examples. A JSON object or library
API may be enough to learn the domain. Add custom syntax only when it materially
improves reading, writing, or analysis. Syntax is the visible edge of the work;
semantics, tooling, migration, and governance are most of its cost.

## FHIR: a language shared across institutions

FHIR shows how ambitious a domain model can become. Healthcare data must cross
organizations, vendors, specialties, jurisdictions, and decades. It includes
patients, observations, medications, consent, encounters, identities,
terminologies, and many other concepts whose meanings affect clinical work and
privacy.

FHIR `StructureDefinition` records describe resources and data types,
extensions, constraints, cardinalities, terminology bindings, derivation from
base definitions, versions, publishers, and jurisdictions.[^fhir] A profile
might narrow an optional element from `0..*` to `1..1`, bind a coded field to a
named value set, and require support for selected fields; it may not contradict
the base resource. Each definition has a canonical URL, so a data instance can
name the profile it claims to satisfy. Validators, comparison tools,
documentation, and code generators consume the same artifact.

The difficulty is not serializing a medical record as JSON. It is deciding
which concepts can be shared, which variation must remain open, and how a local
profile can become narrower without becoming incomprehensible elsewhere. A
`Patient`, `Observation`, or `Consent` resource is an engineered claim about a
difficult world.

An LLM can generate classes and adapters from these definitions. It can compare
profiles or find inconsistent cardinalities. That productivity increases the
authority of the definitions: an error in the model can be replicated into
many artifacts instantly. Clinicians, institutions, standards bodies, and
engineers must still decide whether the categories describe their world.

## Cedar: a small language at a consequential boundary

Cedar takes the opposite scope. It isolates authorization. A policy can say:

```cedar
permit(principal in Group::"instructors",
       action == Action::"changeGrade",
       resource is CourseRecord);
```

For one request, Cedar evaluates every policy. Any matching `forbid` overrides
all matching `permit` rules; with no matching permit, the default is deny. The
result includes the policies that determined it and any evaluation errors.[^cedar]
A schema supplies the legal principal, action, resource, context, attributes,
and entity relationships for static validation; it is not consulted during the
authorization decision.

Without such a surface, generated authorization checks may be scattered across
routes, UI controls, queries, and middleware. A reviewer has to reconstruct the
effective policy from paths through the program. Separating the rules makes
them readable, testable, and analyzable without reading every implementation
site.

The language does not decide which permissions are right. It lets people pose
exact questions: Can any contractor read a payroll record? Do these two rules
conflict? Which policy allowed this request? A narrow language makes normative
choices visible without pretending to make them.

FHIR and Cedar are ambitious in different ways. FHIR builds a broad shared
ontology with controlled local specialization. Cedar encloses one
high-consequence decision in a small analyzable language. The right measure of
a specification is not its size. It is the leverage it gives over the claim.

## Build a specification surface

The implementation underneath may be too large for a person to read. Its
specification surface cannot be. A useful surface is:

- **small enough to inspect as a whole;**
- **precise about consequences;**
- **clear about requirements and deliberate freedom;**
- **connected to the artifact by checking, generation, or trace evidence;**
- **bidirectional, so runtime results speak its vocabulary;**
- **versioned, tested, and migrated;** and
- **owned by someone with authority to decide.**

A generated specification that nobody examines only moves machine-written code
up one level. The engineer must choose its distinctions, review their semantics,
and keep independent evidence that the implementation honors them.

Use the agent to search for candidate concepts and contradictory usages. Ask it
for alternate models and minimal cases that separate them. Once a choice is
made, move it out of the conversation into the smallest durable language that
can reject a violation. Make the system report decisions in that language. A
denial should cite a policy; a failed transition should name the old state,
requested event, and permitted alternatives.

Static relationships are only one kind of claim. Many failures arise because
individually valid states occur in the wrong order. For those systems, the
language needs verbs, messages, and time. We turn next to state machines and
protocols.

## Notes

[^codd]: E. F. Codd, [“A Relational Model of Data for Large Shared Data Banks”](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks), *Communications of the ACM* 13, no. 6 (1970), 377–387.

[^uml]: Object Management Group, [*OMG Unified Modeling Language, Version 2.5.1*](https://www.omg.org/spec/UML/2.5.1/), 2017.

[^dsl]: Marjan Mernik, Jan Heering, and Anthony M. Sloane, [“When and How to Develop Domain-Specific Languages”](https://ir.cwi.nl/pub/10893/10893D.pdf), *ACM Computing Surveys* 37, no. 4 (2005), 316–344.

[^fhir]: HL7, [FHIR R5 `StructureDefinition`](https://hl7.org/fhir/R5/structuredefinition.html). The resource describes FHIR resources, data types, extensions, and constraints and records machine-facing and governance metadata.

[^cedar]: Cedar Policy Language, [reference guide](https://docs.cedarpolicy.com/), especially [authorization](https://docs.cedarpolicy.com/auth/authorization.html) and [schema validation](https://docs.cedarpolicy.com/policies/validation.html). Cedar's validation implementation and its soundness theorem were developed together using a verification-guided process.
