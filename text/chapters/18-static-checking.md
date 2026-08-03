# Chapter 18: Static Rules and Types

Suppose an agent changes a call from

```javascript
saveDocument(document);
```

to

```javascript
saveDocumentAsync(document);
```

The new function returns a promise. The caller ignores it. The code parses,
the ordinary cases in the test suite pass, and the agent reports success. In
production, the process sometimes exits before the save completes.

A reviewer might notice. A test might arrange the unlucky timing. A static
checker can reject the change every time.

Static checking turns a fact about a program into an artifact gate. It reads
source, or a representation derived from it, without reproducing an execution.

The word *static* can make this sound more powerful than it is. A checker knows
only what its representation and analysis expose. It may know that a call
returns a promise. It generally cannot know that the process will exit two
milliseconds later. Its value comes from stating a narrow claim exactly,
checking it cheaply, and applying it to every change, with any exceptions made
explicit.

## A second reader for the program

Stephen Johnson wrote `lint` at Bell Laboratories while C and Unix were being
moved among machines. The command `lint file1.c file2.c` compared declarations
across separately compiled files, which the fast C compilers did not. Its `-p`
option imposed portable C restrictions; `-h` reported wasteful or error-prone
constructions that remained legal C.[^lint] Johnson called the analyzer's
slower, global pass a “more leisurely view” of the program. He also stated the
product constraint plainly: speculative warnings are useful only in proportion
to the real bugs they uncover, or they obscure the better messages.

This division remains useful. A language compiler answers whether a program is
admissible under the language. A project checker answers whether it is
admissible *here*. The language may permit an ignored return value, an unbounded
retry loop, a direct dependency on an internal package, or a call to the system
clock from business logic. A particular system may forbid each one.

Compiler and lint errors are both claims about another program. The language
designers own one set; the project owns the other. A local convention with
correctness weight is not merely style.

Google's Error Prone reused OpenJDK's `javac` trees, symbols, types, and flow
information, then emitted selected findings as compiler errors. Consider
Guava's `checkNotNull(reference, message)`: reversing the two arguments makes
the check test a string literal that cannot be null. The early checker matched
the fully qualified method, verified that its first argument was a literal,
and proposed swapping the arguments.[^errorprone]

Six early checks found and repaired 302 instances in Google's Java repository:
9 empty `if` statements, 22 exceptions constructed but not thrown, 26
self-comparisons, 103 autoboxing mistakes in `checkNotNull`, 82 reversed
`checkNotNull` arguments, and 60 self-assignments.[^errorprone] These narrow
patterns had survived review and tests because each looked locally plausible.

A human reviewer can read `this.value = value` as sensible and miss that the
parameter was actually named `vaule`. The checker compares the symbols.

## What the checker sees

Static checks can be arranged by the amount of program structure they use.

A textual check sees characters. It can find a forbidden function name or an
obsolete header. Text searches are fast and sometimes entirely adequate. They
also confuse comments with code, definitions with calls, and two unrelated
functions that share a name. A regular expression is a poor substitute for a
language parser.

A syntax-tree check sees expressions, statements, declarations, and their
nesting. It can distinguish a call from a comment and an assignment from an
equality test. Most linter rules live comfortably here. ESLint, for example,
invokes rule code while walking JavaScript's abstract syntax tree. A rule can
report the exact node that violated it and may offer a repair.[^eslint]

A resolved-tree check also sees what names denote and what types expressions
have. It can distinguish `database.open` from an unrelated method called
`open`, even if the source imported it under an alias. Building this information
well is much harder than walking syntax, which is why serious tools reuse the
compiler rather than grow a second, almost-correct parser and type checker.
Clang-Tidy and Error Prone follow this pattern.[^clang]

A local control-flow check sees possible routes through a function. The source
is no longer merely a tree; branches rejoin, loops return to earlier points,
and exceptional exits jump elsewhere. A control-flow graph lets a checker ask
whether every reachable exit returns a value, whether a variable may be read
before assignment, or whether cleanup is skipped along one path.

Each step supports stronger questions and costs more to implement and run. It
also introduces new approximations. Reflection, dynamic loading, native code,
configuration, and calls through unknown libraries can conceal facts from the
analysis. “Static analysis says this cannot happen” is meaningful only after
we know which analysis, which inputs, and which assumptions.

## A diagnostic is a product

A checker that produces hundreds of false alarms teaches engineers to skim,
suppress, or disable it. True findings then disappear in the same output.

For a finding that blocks a build, the standard should be demanding:

- identify the violated rule by a stable name;
- point to the smallest relevant source location;
- explain the evidence, not merely announce a conclusion;
- say what change would satisfy the rule;
- offer an automatic fix only when that fix preserves intended semantics; and
- provide a visible, reviewable escape hatch for genuine exceptions.

The wording must match the strength of the analysis. A pattern matcher may say
“this promise is discarded here.” It should not say “the save will be lost”
unless it has established the rest of that causal chain. Precise modesty makes
a diagnostic easier to trust.

Suppressions are part of the design, not an embarrassment added at the end.
There will be compiler tests containing deliberately invalid forms, adapters
around old interfaces, and exceptional code whose semantics fall outside the
checker's analysis. A suppression should name the rule, state the reason, have a
narrow scope, and be owned like other debt. A global “ignore warnings” switch
does none of these things.

The check itself needs tests. Give it positive examples, negative examples, and
near misses: an aliased import, a nested expression, a shadowed name, an unusual
but valid syntax form. Test the diagnostic location and the proposed rewrite.
Then run the rewritten artifact through the compiler and tests. A generated fix
is code generation, with the same obligations as any other generator.

## Move an important distinction into the program's vocabulary

A lint rule recognizes a forbidden pattern. A type can prevent the pattern from
being expressed in ordinary code.

Consider a deployment record with a string `state`, an `approved` Boolean, and
optional approver and timestamp fields. It admits deployments in state
`"turnip"`, completed deployments that never started, and unapproved
deployments with approvers. A tagged union gives the real alternatives
different representations:

```typescript
type Deployment =
  | { state: "draft" }
  | { state: "approved"; approvedBy: UserId }
  | { state: "running"; approvedBy: UserId; startedAt: Instant }
  | { state: "succeeded"; startedAt: Instant; finishedAt: Instant }
  | { state: "failed"; startedAt: Instant; finishedAt: Instant; error: ErrorId };
```

This type does not prove that the approver had authority or that the finish
time follows the start. It excludes broad families of contradictory records
and makes a new state produce a mechanically discovered list of consumers.
Use types for distinctions that affect behavior: parsed and unparsed input,
bytes and milliseconds, user and order identifiers, present and absent values.
“Make illegal states unrepresentable” is a direction, not a literal promise;
the world will always contain conditions deeper than a practical type system.

Functions also do more than return values. The type `Bytes -> Document` does
not say whether parsing can fail, block, read global state, or start work that
outlives the call. Effect systems, checked exceptions, `Result` types,
capabilities, and `async` markers put selected obligations in the signature.

The ignored promise from the opening illustrates why propagation is useful. If
`saveDocument` becomes asynchronous, every caller must await it, return its
promise, join it under an owning task, or explicitly detach it through a
facility that handles failure and shutdown. Marking the immediate caller
`async` moves the obligation outward; its callers now have the same decision.
A rule such as `no-floating-promises` catches discarded promises, but an
explicit `void` escape does not handle rejection or alter runtime behavior.
The desired invariant must name the end state of the whole chain, not merely
“make the checker pass.”[^floating]

Ownership types capture obligations that must be discharged once. A file must
close, a lock release, and a transaction commit or abort. Rust moves an owned
value rather than silently copying its authority; borrows permit temporary
references under lifetime and aliasing restrictions. When the owner leaves
scope, `Drop` runs.[^rust-ownership] The same pattern can represent a lock
guard, transaction token, or capability to write production data. The type
states not only what the value is, but what remains to be done with it.

No substantial system is typed all the way to reality. Treat network bytes,
database rows, reflection, foreign interfaces, generated bindings, `any`,
casts, and `unsafe` as explicit boundaries. Parse and validate once near entry,
then carry the stronger internal type. Measure those boundaries during a
migration; adding annotations while untyped values continue to spread does not
increase the claim.

## Installing a rule in a living repository

It is easy to announce a new invariant in a new project. Existing systems are
already full of history. Turning on a check may reveal ten thousand violations,
some genuine, some harmless, and some that expose a mismatch between the rule
and current architecture. Making all builds fail teaches nobody anything.
Grandfathering the entire repository forever is equally ineffective.

A workable migration is a ratchet.

1. Write the claim in one sentence, including its exceptions.
2. Scan the repository and inspect a sample of both findings and apparent
   non-findings.
3. Repair existing cases mechanically where the transformation is genuinely
   safe. Review the remainder by category.
4. Prevent new violations in files, packages, or targets that are already
   clean.
5. Record remaining violations explicitly and drive their count downward.
6. Make suppressions local and accountable.
7. Promote the rule to a repository-wide gate when the baseline is gone.

Google's Strict Java Dependencies check first warned when a target relied on a
JAR available only through another dependency. Clean targets promoted the
warning to an error while cleanup continued elsewhere; tighter declared
dependencies reduced JAR size and the tests invalidated by a change. Error
Prone used the complementary sequence: attach a source rewrite, apply it across
the repository, then enable the compiler error so the pattern could not
return.[^google-tools]

Installing a static rule is both verification and rollout work. Someone must
own the rule, answer disputes, update it when the language changes, and keep its runtime
inside the build budget. A ten-minute analyzer placed in the edit loop will be
bypassed. A one-second rule with erratic output will be distrusted. Enforcement
depends on operational fit.

Generated code does not deserve an automatic exemption. If generated code is
compiled, shipped, and executed, its defects are real. The cheapest repair may
be to fix the generator or its specification rather than thousands of outputs.
Excluding generated files from a source-style rule can be sensible; excluding
them from safety claims requires an argument.

## Static rules as project memory

An experienced engineer carries thousands of small warnings: never call this
API while holding that lock; use the clock passed in by the caller; check the
return from this parser; do not construct this exception without throwing it.
In a human team, these warnings spread through review, oral tradition, and
painful repetition. They decay when people leave.

A checker stores the mechanically recognizable part of that memory beside the
code and repeats it on every change. An agent can produce a hundred call sites
before a human would have written five. It can also produce the same locally
plausible error with perfect consistency. Telling the agent about a convention
in a prompt is helpful for one session. Encoding the convention in a mandatory
check changes what the repository will accept.

The agent can help build the checker. Give it examples of the forbidden and
permitted forms; have it inspect the compiler's tree representation; ask it to
generate adversarial fixtures; let it propose repairs for the baseline. Do not
let the producer choose the only acceptance examples. A rule that merely
recognizes the code shape the agent happened to emit has memorized an incident,
not captured an invariant.

The most effective loop is short:

```text
agent edits -> parser and local checks -> diagnostic -> agent repairs
```

Place it before expensive builds and tests. Return structured diagnostics with
rule names and source ranges, so the agent need not infer the problem from a
page of prose. Require it to surface new suppressions in its summary. Treat a
suppression as a design decision, never as cleanup.

Static rules do not prove that a system behaves correctly. They exclude classes
of artifact before behavior begins. This is their strength: cheap,
deterministic rejection accumulates. Once a bad form is forbidden, reviewers
and tests can spend attention elsewhere.

Local rules and types work from bounded representations and summaries. Some
invariants live along paths through many functions: every untrusted value must
pass a sanitizer before a shell command, or every request must encounter an
authorization check. Chapter 19 develops the analyses that carry one rule
across the repository.

## Notes

[^lint]: Stephen C. Johnson, “Lint, a C Program Checker,” Bell Laboratories,
    July 26, 1978, <https://www.silicon-russia.com/wp-content/uploads/2019/02/lint_1978_stephen_johnson.pdf>.

[^errorprone]: Edward Aftandilian, Raluca Sauciuc, Siddharth Priya, and
    Sundaresan Krishnan, “Building Useful Program Analysis Tools Using an
    Extensible Java Compiler,” *2012 IEEE 12th International Working Conference
    on Source Code Analysis and Manipulation*, pp. 14–23,
    <https://research.google/pubs/building-useful-program-analysis-tools-using-an-extensible-java-compiler/>.

[^eslint]: ESLint, “Custom Rules,” <https://eslint.org/docs/latest/extend/custom-rules>.

[^clang]: LLVM Project, “Clang-Tidy,”
    <https://clang.llvm.org/extra/clang-tidy/index.html>.

[^google-tools]: Aftandilian et al., “Building Useful Program Analysis Tools,”
    sections III-D and IV.

[^floating]: typescript-eslint, “no-floating-promises,”
    <https://typescript-eslint.io/rules/no-floating-promises/>.

[^rust-ownership]: Steve Klabnik, Carol Nichols, Chris Krycho, and the Rust
    community, “What Is Ownership?” in *The Rust Programming Language*,
    <https://doc.rust-lang.org/stable/book/ch04-01-what-is-ownership.html>.
