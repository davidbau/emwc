# Chapter 12: Rules the Repository Enforces

An agent changes a call from `saveDocument(document)` to
`saveDocumentAsync(document)`. The new function returns a promise. The
caller ignores it. The code parses, the ordinary tests pass, and the agent
reports success. In production, the process sometimes exits before the save
completes.

A reviewer might notice. A test might arrange the unlucky timing. A static
checker rejects the change every time. Static checking turns a fact about a
program into a gate on the artifact, without running it. A checker knows
only what its representation exposes. It may know that a call returns a
promise; it cannot know that the process will exit two milliseconds later.
Its value comes from stating a narrow claim exactly, checking it cheaply, and
applying it to every change.

## A second reader for the program

Stephen Johnson wrote `lint` at Bell Labs in the 1970s to check what the
fast C compilers did not: declarations across separately compiled files,
portability, and constructions that were legal but error-prone.[^lint] He
also stated the product constraint plainly. Speculative warnings are useful
only in proportion to the real bugs they find, or they obscure the better
messages. That constraint has not changed. A checker that produces hundreds
of false alarms teaches engineers to skim, suppress, or disable it, and then
the true findings vanish in the same output.

The division of labor is also unchanged. A compiler answers whether a
program is admissible under the language. A project checker answers whether
it is admissible *here*. The language permits an ignored return value, a
call to the system clock from business logic, or a dependency on an internal
package. A particular project may forbid each one, and a convention with
correctness weight is not merely style.

Google's Error Prone reused the Java compiler's own trees and types and
emitted selected findings as compile errors.[^errorprone] Consider Guava's
`checkNotNull(reference, message)`. Reverse the arguments and the check
tests a string literal that cannot be null. The checker matched the method,
saw that its first argument was a literal, and proposed the swap. Six early
checks found and repaired 302 instances across Google's Java code: empty
`if` statements, exceptions constructed but never thrown, self-comparisons,
self-assignments. Each had survived review because it looked locally
plausible. A human reads `this.value = value` as sensible and misses that
the parameter was spelled `vaule`. The checker compares the symbols.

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

This does not prove the approver had authority. It excludes whole families
of contradictory records, and adding a state produces a compiler-generated
list of every consumer that must handle it. The same leverage applies to
parsed versus unparsed input, bytes versus milliseconds, and present versus
absent values. Ownership types go further and capture obligations that must
be discharged exactly once: a file must close, a lock must release, a
transaction must commit or abort. Rust moves an owned value instead of
copying its authority, and runs cleanup when the owner leaves scope.

The ignored promise shows why obligations must propagate. If `saveDocument`
becomes asynchronous, every caller must await it, return it, join it, or
explicitly detach it. Marking the immediate caller `async` moves the
obligation outward, and its callers now face the same decision. A rule such
as `no-floating-promises` catches the discarded value, but the invariant that
matters names the end of the whole chain, not the silencing of the checker.

## Rules that cross the codebase

A security rule says that every route which changes an account must first
check the caller's authority. In one route the check and the change are six
lines apart. In another, the route calls a controller, which calls a
service, which enqueues a command, which a worker consumes. No pattern over
a syntax tree recognizes the second case. The rule is about a path.

Large-scale analysis builds graphs of possible computation, which call can
reach which function and which value can flow to which use, and asks graph
questions. A taint rule names sources where a property enters, sinks where
it matters, and sanitizers that establish the condition a particular sink
requires. HTML escaping does not make a string safe as a file path;
“sanitized” is not a universal state. Facebook's Infer computes a summary of
each procedure's requirements and effects and composes them, so that after a
one-line change it reanalyzes 300,000 lines of OpenSSL in 41 seconds
instead of 22 minutes. One accepted report followed 61 steps through eight
procedures in six files to show that a function could return
null.[^infer] Good output shows the path. That path is a claim about the
analyzer's model rather than a proof about the runtime, but it gives a
person or an agent a causal object to inspect, and an agent given a source
location, an ordered path, and a rule definition has a bounded repair
problem instead of an invitation to search the repository and guess.

## Installing a rule in a living repository

It is easy to announce an invariant in a new project. In an existing one,
turning on a check may reveal ten thousand violations. Failing every build
teaches nobody; grandfathering everything forever enforces nothing. The
workable migration is a ratchet. State the claim in one sentence with its
exceptions. Repair the safe categories mechanically and review the rest.
Block new violations in files that are already clean. Record the remaining
violations and drive the count down. Promote the rule to a repository-wide
gate when the baseline is gone. Google's dependency checker first warned,
then became an error target by target as each was cleaned.[^errorprone]

A suppression is a design decision, not cleanup. It should name the rule,
state the reason, and have a narrow scope. And the rule itself needs tests,
positive and negative and near-miss, because a rule that merely recognizes
the shape of code the agent happened to emit has memorized an incident, not
captured an invariant.

An experienced engineer carries thousands of such warnings: never call this
while holding that lock, use the clock the caller passed in, check the
return from this parser. On a human team they spread by review and oral
tradition and decay when people leave. A checker stores the mechanically
recognizable part of that memory beside the code and repeats it on every
change. Telling the agent about a convention in a prompt helps for one
session. Encoding it in a mandatory check changes what the repository will
accept.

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
