# Chapter 12: Rules the Repository Enforces

An agent changes a call from `saveDocument(document)` to
`saveDocumentAsync(document)`. The new function returns a promise. The
caller ignores it. The code parses, the ordinary tests pass, and the agent
reports success. In production, the process sometimes exits before the save
completes.

A reviewer might notice. A test might arrange the timing. A static checker
rejects the change every time. It knows that a call returns a promise, though
not that the process will exit two milliseconds later. Its narrow claim is
cheap enough to apply to every change.

## A second reader for the program

Stephen Johnson wrote `lint` to check what fast C compilers did not:
declarations across files, portability, and legal but error-prone
constructions.[^lint] He also warned that speculative messages can obscure
better ones. A checker with hundreds of false alarms teaches engineers to
skim, suppress, or disable it.

A compiler decides whether a program belongs to the language. A project
checker decides whether it belongs *here*. The language may permit an ignored
return or a system clock in business logic. A project may forbid both. That
is where a team's experience becomes machinery.

Google's Error Prone reused the Java compiler's trees and types and made
selected findings compile errors.[^errorprone] Reverse Guava's
`checkNotNull(reference, message)` arguments and it tests a string literal.
The checker sees the literal and proposes the swap. Six early checks repaired
302 instances, including empty `if` statements and self-assignments. The
checker compares symbols where a reader sees plausible code.

## Move the distinction into the types

A lint rule recognizes a forbidden pattern. A type can make the pattern
inexpressible. A deployment record with a string `state`, an `approved`
Boolean, and optional approver fields admits deployments in state `"turnip"`
and unapproved deployments with approvers. A tagged union gives the real
alternatives different shapes:

```typescript
type Deployment =
  | { state: "draft" }
  | { state: "approved"; approvedBy: UserId }
  | { state: "running";  approvedBy: UserId; startedAt: Instant }
  | { state: "succeeded"; startedAt: Instant; finishedAt: Instant }
  | { state: "failed";   startedAt: Instant; finishedAt: Instant; error: ErrorId };
```

This does not prove that the approver had authority. It excludes contradictory
records, and adding a state identifies every consumer that must handle it.
Types can also distinguish parsed input from raw input or bytes from
milliseconds. Ownership types capture obligations such as closing a file or
releasing a lock exactly once.

When we choose a type, we choose which mistakes the rest of the program can
express. The compiler then carries that choice farther than a comment can.
The rule survives long after the prompt that introduced it.

The ignored promise shows how obligations propagate. If `saveDocument`
becomes asynchronous, a caller must await, return, join, or detach it.
Marking that caller `async` moves the choice outward. `no-floating-promises`
catches the discarded value, but the invariant concerns the whole chain.

## Rules that cross the codebase

A route that changes an account must check the caller's authority. The route
may call a controller, service, queue, and worker before the change. A syntax
pattern cannot recognize that path.

Large-scale analysis asks which calls and values can reach which uses. A
taint rule names sources, sinks, and sink-specific sanitizers. HTML escaping
does not make a string a safe path.

Infer composes summaries of each procedure's requirements and effects. After
a one-line change it reanalyzed 300,000 lines of OpenSSL in 41 seconds instead
of 22 minutes.[^infer] One report followed 61 steps through eight procedures
and six files. The path is a claim from the analyzer's model, but it gives an
agent a bounded object to inspect. We can read it and dispute the exact edge
that looks wrong.

## Installing a rule in a living repository

Turning on a new check may reveal ten thousand violations. Failing every
build teaches nobody, while permanent grandfathering enforces nothing. A
ratchet blocks new violations in clean files and records the remaining
baseline. Google's dependency checker first warned, then became an error one
target at a time as each was cleaned.[^errorprone]

The count can now move only in one direction. Each cleaned target makes the
claim stronger without pretending the old repository became clean overnight.
A suppression is a design decision. A static rule also needs positive,
negative, and near-miss tests. Otherwise it may memorize the shape of one
incident instead of its invariant.

An engineer carries thousands of warnings about locks, clocks, and unchecked
returns. On a team they spread by review and decay when people leave. A
checker stores the recognizable part beside the code and repeats it on every
change. It changes what the repository will accept.

## Source notes

[^lint]: Stephen C. Johnson, [“Lint, a C Program
    Checker”](https://www.silicon-russia.com/wp-content/uploads/2019/02/lint_1978_stephen_johnson.pdf),
    Bell Laboratories, 1978.

[^errorprone]: Edward Aftandilian et al., [“Building Useful Program Analysis
    Tools Using an Extensible Java
    Compiler”](https://research.google/pubs/building-useful-program-analysis-tools-using-an-extensible-java-compiler/),
    SCAM 2012.

[^infer]: Peter O'Hearn et al., [“Finding Inter-procedural Bugs at Scale
    with Infer Static
    Analyzer”](https://engineering.fb.com/2017/09/06/android/finding-inter-procedural-bugs-at-scale-with-infer-static-analyzer/),
    Meta Engineering, 2017.
