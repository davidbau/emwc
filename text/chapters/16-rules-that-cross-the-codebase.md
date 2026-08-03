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

The graph follows consequences farther than a reviewer can, but remains a model
of possible executions, not the program.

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

The analyzer executes the control-flow graph over abstract values, joins facts
where paths meet, and repeats loops until facts stop changing: a fixed point.
Patrick and Radhia Cousot's abstract interpretation formalized this as an
interpretation over a domain that safely approximates concrete computation.[^cousot]

Abstraction deliberately loses distinctions. Omitting a real execution can
miss a bug; admitting an impossible one can produce a false alarm.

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

Reanalyzing every callee at every call site is expensive. Practical analyzers
compute summaries of a function's requirements and effects:

```text
requires: argument 0 is non-null
ensures:  return is non-null if argument 1 is true
effects:  may close the resource reachable from argument 2
```

Callers use the summary without reopening the body; unchanged summaries can be
cached. The omitted information sets the analysis boundary.

Infer made this approach concrete with separation logic and bi-abduction. For a
DuckDuckGo Android method, a database lookup returned either null or a
`FeedObject`; a later overload passed that result to a third method that called
`feedObject.getUrl()`. Infer's 18-step trace crossed all three methods. Its
summary of the lookup contained two postconditions—`return == null` or a valid
object—while every summary of the final method required a non-null argument.
The null branch could not satisfy that precondition, so Infer reported the
dereference.[^infer]

The summaries are computed from each procedure rather than separately at every
call site, then cached and composed. That made inter-file analysis incremental.
On 300,000-line OpenSSL 1.0h, a full one-core analysis took about 22 minutes;
after a one-line null check, reactive analysis took 41 seconds. One accepted
report followed 61 steps through eight procedures in six files before showing
that `X509_gmtime_adj` could return null. Facebook integrated the same machinery
into review and reported thousands of developer fixes.[^infer]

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

HTML escaping does not make a string safe as an SQL identifier, and removing
`..` does not prove a path relative. A sanitizer establishes a property for a
particular use; “sanitized” is not a universal data state.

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

Google's Tricorder treated analysis as a service inside code review. A
changelist snapshot triggered file-level analyzers; build dependency discovery
then enabled dependency analyzers; compilation supplied typed trees to deeper
ones. Replicated stateless workers for Java, C++, Python, Go, and linters
returned one common protocol, rendered as ordinary review comments with
ordered fixes.[^tricorder]

In 2015, two or three engineers maintained the platform while teams across
Google contributed about thirty analyzers. It emitted roughly 93,000 results a
day. Developers averaged 716 “Please fix” clicks and 48 “Not useful” clicks;
poorly received analyzers could be put on probation. The counters did not prove
every unclicked result correct. They gave analyzer owners fast, in-workflow
evidence about wording, precision, and adoption.[^tricorder]

The owner of a large analysis maintains four products:

- the extracted program model;
- the rule and its library or framework summaries;
- the incremental computation and cache invalidation scheme; and
- the diagnostic, suppression, and feedback experience.

Keep known true findings, false findings, and tricky non-findings. Test summary
changes against them. Inspect why findings are dismissed, and budget analysis
time separately for editing, review, and exhaustive scheduled scans.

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

Because agents can write queries and framework summaries quickly, a project can
accumulate plausible analyzers whose semantic assumptions nobody has reviewed.
Treat an analysis contribution like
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
