# Chapter 13: Static Checking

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

That is the attraction of static checking. It turns a fact about a program into
a gate on the program artifact. It does not need to reproduce the failing
execution because it does not run the program at all. It reads the source, or
some representation derived from the source, and decides whether the artifact
belongs to an allowed set.

The word *static* can make this sound more powerful than it is. A checker knows
only what its representation and analysis expose. It may know that a call
returns a promise. It generally cannot know that the process will exit two
milliseconds later. Its value comes from stating a narrow claim exactly,
checking it cheaply, and applying it to every change, with any exceptions made
explicit.

## A second reader for the program

The ancestor of modern lint tools was Stephen Johnson's `lint`, written at Bell
Laboratories for C. The C compiler's job was to produce an executable quickly.
`lint` could take a slower and wider look: it compared declarations across
separately compiled files, enforced type rules more strictly, and reported
constructions that were legal C but suspicious or nonportable.[^lint]

This division remains useful. A language compiler answers whether a program is
admissible under the language. A project checker answers whether it is
admissible *here*. The language may permit an ignored return value, an unbounded
retry loop, a direct dependency on an internal package, or a call to the system
clock from business logic. A particular system may forbid each one.

There is no deep technical boundary between a compiler error and a lint error.
Both are programs making claims about another program. The important difference
is governance. The language designers own one set of claims. The project owns
the other. When a local convention carries real correctness weight, calling it
“style” is a way to evade the decision.

At Google, the Error Prone project made this point concrete. Its authors added
checks to the Java compiler pipeline, after parsing, type attribution, and flow
analysis had already produced the program representation they needed. Findings
selected for enforcement appeared as ordinary compiler errors. The early set
included self-assignment, an exception object constructed but never thrown, and
arguments reversed in a common null-checking function. These were small
patterns. Across a huge repository, they found real defects that had survived
testing and review.[^errorprone]

The scale is part of the lesson. A human reviewer can recognize
`this.value = value` as sensible and miss that the parameter was actually named
`vaule`. A checker is unimpressed by plausible appearance. It asks the same
literal question on the millionth file that it asked on the first.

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

A checker that is right 98 percent of the time may be useless. If it produces
hundreds of false alarms per week, engineers learn to skim its output, add
suppressions, or disable it. The true findings then disappear into the same
noise. False positives are not an academic blemish. They consume attention and
destroy the institution that the checker was meant to create.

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
around old interfaces, and exceptional code whose author knows something the
checker does not. A suppression should name the rule, state the reason, have a
narrow scope, and be owned like other debt. A global “ignore warnings” switch
does none of these things.

The check itself needs tests. Give it positive examples, negative examples, and
near misses: an aliased import, a nested expression, a shadowed name, an unusual
but valid syntax form. Test the diagnostic location and the proposed rewrite.
Then run the rewritten artifact through the compiler and tests. A generated fix
is code generation, with the same obligations as any other generator.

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

Google used this pattern for Java dependency checks. Targets that already had
correct dependencies promoted the warning to an error while cleanup continued
elsewhere. Error Prone used a complementary method: attach a suggested fix,
apply it across the repository, and then enable the compiler error so the defect
could not return.[^google-tools]

This is verification work, but it is also rollout work. Someone must own the
rule, answer disputes, update it when the language changes, and keep its runtime
inside the build budget. A ten-minute analyzer placed in the edit loop will be
bypassed. A one-second rule with erratic output will be distrusted. Enforcement
depends on operational fit.

Generated code does not deserve an automatic exemption. If generated code is
compiled, shipped, and executed, its defects are real. The cheapest repair may
be to fix the generator or its specification rather than thousands of outputs.
Excluding generated files from a source-style rule can be sensible; excluding
them from safety claims requires an argument.

## Static checking as project memory

An experienced engineer carries thousands of small warnings: never call this
API while holding that lock; use the clock passed in by the caller; check the
return from this parser; do not construct this exception without throwing it.
In a human team, these warnings spread through review, oral tradition, and
painful repetition. They decay when people leave.

A checker stores the mechanically recognizable part of that memory beside the
code and repeats it on every change. This is especially important for
machine-written code. An agent can produce a hundred call sites before a human
would have written five. It can also produce the same locally plausible error
with perfect consistency. Telling the agent about a convention in a prompt is
helpful for one session. Encoding the convention in a mandatory check changes
what the repository will accept.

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

Static checking does not prove that a system behaves correctly. It excludes a
class of artifacts before behavior begins. This is its strength: cheap,
deterministic rejection accumulates. Once a bad form is forbidden, reviewers
and tests can spend their attention elsewhere.

The next question is how much meaning we can move into the language itself.
Types can make an invalid value unrepresentable. Effect systems can make a
hidden action visible in a function signature. Ownership systems can reject a
resource lifetime that no local syntax pattern would recognize. These are also
static checks, but they change the vocabulary in which programs are written.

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
