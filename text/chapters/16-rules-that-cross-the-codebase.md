# Chapter 16: Rules That Cross the Codebase

A security rule says that every route which changes an account must first check
the caller's authority. In one route, the check and the change sit six lines
apart. In another, the route calls a controller, which calls a service, which
places a command on a queue, which is consumed by a worker, which finally
updates the account.

No syntax-tree pattern can recognize the second case. The rule is about a path
through the system.

Large-scale static analysis begins when we stop treating the program as a
collection of files and construct graphs of possible computation: which call
can reach which function, which assignment can influence which use, which
module can depend on which other module, which state can arrive at which
operation. The analysis then asks a graph question. Can untrusted data travel
from a request to a shell? Can an open resource reach a function exit? Can a
call to `updateAccount` be reached without an authorization fact?

These questions are powerful because they follow consequences farther than a
reviewer usually can. They are difficult because the graph is not the program.
It is a model of executions the program might have.

## Execute a cheaper program

Imagine analyzing this loop:

```text
x = input()
while x < 100:
    x = x + 7
use(x)
```

The concrete value of `x` might be any integer, and a real execution may pass
through the loop many times. A checker interested in initialization does not
need the integer. It can use the two-value domain `{uninitialized,
initialized}`. A range checker might use intervals such as `[-infinity, 99]`
and `[100, infinity]`. A taint checker might track `{trusted, untrusted}`.

The analyzer executes the control-flow graph using these abstract values. At a
join, it combines information from incoming paths. At a loop, it repeats until
another trip produces no new abstract fact: a fixed point. Patrick and Radhia
Cousot's theory of abstract interpretation gave a general mathematical account
of this move—interpret the program over an abstract domain that safely
approximates the concrete computations.[^cousot]

Abstraction loses distinctions on purpose. An interval represents many
integers. A call graph edge may mean that a function *could* be called, not
that it will be. If the approximation leaves out a real execution, a checker
can miss a bug. If it includes impossible executions, it can report a bug that
cannot happen. Analyses choose their compromises according to the claim.

A compiler proving definite initialization should be conservative: if it is
unsure, reject the read. A security scanner used for investigation may accept
more speculative findings. A code-review gate needs high precision or it will
lose authority. The terms *sound* and *complete* are incomplete descriptions
until we say with respect to which property, language model, external code, and
failure policy.

## Across a function call

Intraprocedural analysis ends at the function boundary. Interprocedural
analysis must decide which functions a call might invoke and what each one
does. Direct calls are easy. Interfaces, function values, callbacks,
reflection, dependency injection, and dynamically loaded code make the call
graph an approximation.

The naive method repeatedly reanalyzes every callee in every calling context.
It soon becomes unusable. Practical analyzers compute summaries: compact facts
about a function's requirements and effects. A summary might say:

```text
requires: argument 0 is non-null
ensures:  return is non-null if argument 1 is true
effects:  may close the resource reachable from argument 2
```

Callers can use the summary without reopening the function body. If the body
does not change, the summary can be cached. Analysis becomes compositional and
incremental, at the cost of whatever information the summary omits.

Infer is an ambitious production example. Its underlying work on separation
logic and bi-abduction inferred memory requirements and effects from function
bodies, enabling summaries that could be composed across calls. Facebook ran
the analyzer incrementally during review on Android and iOS applications.
The team reported interprocedural null and resource bugs in projects including
DuckDuckGo and OpenSSL, and thousands of fixes in Facebook's own rapidly
changing, million-line mobile code.[^infer]

The result was not obtained by applying a theoretically pure whole-program
algorithm after development finished. The analysis was redesigned around
summaries, changed code, cached results, and a developer response loop. Scale
changed the verification method.

## Flow and taint

Ordinary dataflow follows values through assignments, arguments, returns, and
fields. Taint analysis follows influence even when a value changes. If an
untrusted query parameter is concatenated with a constant, the result is a new
string but remains influenced by the request.

A useful taint rule names three things:

- **sources**, where a property enters, such as request data or a secret;
- **sinks**, where the property matters, such as a shell invocation, HTML
  response, log, or network client; and
- **sanitizers**, transformations that establish the condition required by a
  particular sink.

This last qualification prevents a common mistake. HTML escaping does not make
a string safe as an SQL identifier. Removing `..` does not prove that a path is
relative. “Sanitized” is not a universal data state. It is a relationship
between a transformation and a use.

CodeQL expresses global flow in essentially these terms and distinguishes
value-preserving flow from broader taint propagation. Its documentation is
frank about the engineering problems: library implementations may be missing,
runtime dispatch obscures call targets, aliases connect apparently separate
values, and the graph can be expensive to compute.[^codeql] Library models are
therefore part of the checker. An incorrect model of a framework can create
thousands of false alarms or one dangerous blind spot.

Good output shows a path, not merely two endpoints. The engineer needs to see
where the value entered, which calls and fields carried it, which presumed
sanitizer failed to apply, and where it was used. A path is still an explanation
of the analyzer's model, not proof that the runtime will take it. But it gives a
human or agent a causal object to inspect.

## More than security

The same machinery can enforce project rules that no general-purpose language
knows.

An asynchronous migration can start at a newly promise-returning API and walk
the reverse call graph, finding callers that neither await nor transfer the
obligation. A transaction checker can track whether every path from `begin`
reaches exactly one of `commit` or `rollback`. A database rule can forbid a
query built from request-controlled fragments. A UI rule can ensure that an
operation requiring the main thread is reachable only under the proper thread
context.

Architecture can also be checked as a graph. Suppose the intended dependency
direction is

```text
presentation -> application -> domain
                         \-> infrastructure
```

Imports and calls can be mapped to these components and forbidden reverse
edges rejected. This prevents a generated convenience function in `domain`
from quietly reaching into a web framework. Yet architecture checking is only
as accurate as the mapping from code entities to components and the extraction
of dependencies. Comparative research on architecture-conformance tools has
found meaningful differences in which dependencies they detect and how they
report violations.[^architecture] A clean diagram does not validate a faulty
extractor.

For any cross-codebase rule, write down:

1. the semantic property;
2. the graph nodes and edges used to approximate it;
3. the entry facts or sources;
4. the operations that transform or discharge those facts;
5. the conditions that produce a finding; and
6. the known blind spots.

This separates the invariant from today's analyzer implementation. It also
makes replacement possible when the language, framework, or cost changes.

## Build an analysis service, not a heroic query

A clever query run once can find a memorable bug. A verification mechanism
must survive the next thousand changes.

Google's Tricorder work treated static analysis as an ecosystem. A small
platform team integrated many analyzers into the existing review workflow,
collected developer feedback, supported contributors across the company, and
provided common presentation and fix machinery. The 2015 report described
about 93,000 analysis results per day.[^tricorder] Its unit of success was not
the number of warnings emitted. It was whether developers acted on findings and
whether analyzer writers could improve them.

The owner of a large analysis needs to maintain at least four products:

- the extracted program model;
- the rule and its library or framework summaries;
- the incremental computation and cache invalidation scheme; and
- the diagnostic, suppression, and feedback experience.

Measure each one. Keep a corpus of known true findings, known false findings,
and tricky non-findings. Test changes to summaries against it. Track acceptance
or fix rates, but inspect the reasons: a high dismissal rate may indicate poor
precision, an obsolete rule, or a team that has learned a suppression ritual.
Budget analysis time separately for the edit loop, review gate, and exhaustive
scheduled scan.

Rollout should use the same ratchet as local checks. Analyze the baseline.
Repair safe categories in bulk. Gate clean components or new flows first.
Record legacy findings rather than hiding them behind a broad exclusion. When a
framework model changes, stage it and inspect the delta before it can block the
repository.

## Giving an agent a codebase-scale question

LLM agents are unusually good consumers of path-based diagnostics. A source
location, ordered flow path, rule definition, and nearby code give the agent a
bounded repair problem. Without that evidence, “make sure all inputs are safe”
invites a repository-wide search followed by a confident guess.

Agents can also write queries and framework summaries quickly. This makes a
new failure mode likely: the project accumulates many plausible analyzers whose
semantic assumptions nobody has reviewed. Treat an analysis contribution like
a new API. Require positive, negative, and adversarial cases. Review the source,
sink, and sanitizer definitions. Ask which dynamic features it ignores. Run it
against historical defects and a broad baseline. Assign an owner.

Never ask the same agent to define the rule, generate all its fixtures, repair
every finding, and declare the rule successful without independent evidence.
It can make the code and checker agree by weakening either side. The invariant
must remain the stable third object.

Static analysis explores possible execution abstractly. It can reject every
artifact for which its model finds a forbidden path, including paths no test
happens to execute. But some important claims demand a richer specification
than a source, a sink, or a function summary. We may need to state a
precondition, prove a loop invariant, exhaust a protocol state space, or connect
machine code to a mathematical model. Chapter 17 climbs that assurance ladder.

## Notes

[^cousot]: Patrick Cousot and Radhia Cousot, “Abstract Interpretation: A
    Unified Lattice Model for Static Analysis of Programs by Construction or
    Approximation of Fixpoints,” *POPL 1977*, pp. 238–252,
    <https://www.di.ens.fr/~cousot/COUSOTpapers/POPL77.shtml>.

[^infer]: Peter O'Hearn, Sam Blackshear, Dino Distefano, Martino Luca, and Jules
    Villard, “Finding Inter-procedural Bugs at Scale with Infer Static
    Analyzer,” Meta Engineering, September 6, 2017,
    <https://engineering.fb.com/2017/09/06/android/finding-inter-procedural-bugs-at-scale-with-infer-static-analyzer/>;
    see also Cristiano Calcagno et al., “Moving Fast with Software Verification,”
    *NASA Formal Methods 2015*, <https://doi.org/10.1007/978-3-319-17524-9_1>.

[^codeql]: GitHub, “About Data Flow Analysis,” CodeQL documentation,
    <https://codeql.github.com/docs/writing-codeql-queries/about-data-flow-analysis/>.

[^architecture]: Leo Pruijt, Christian Köppe, Jan Martijn van der Werf, and
    Sjaak Brinkkemper, “The Accuracy of Dependency Analysis in Static
    Architecture Compliance Checking,” *Software: Practice and Experience* 47,
    no. 2 (2017), pp. 273–309, <https://doi.org/10.1002/spe.2421>.

[^tricorder]: Caitlin Sadowski, Jeffrey van Gogh, Ciera Jaspan, Emma Söderberg,
    and Collin Winter, “Tricorder: Building a Program Analysis Ecosystem,”
    *ICSE 2015*, <https://research.google/pubs/tricorder-building-a-program-analysis-ecosystem/>.
