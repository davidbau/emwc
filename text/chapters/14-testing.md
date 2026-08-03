# Chapter 14: Testing

The specification and oracle tell us what a test can reject. Testing asks a
different question: which executions should we try?

Uniformly random bytes are excellent at testing the first three lines of a file
parser. The magic number is wrong, so the parser rejects the file. Repeat a
billion times and we have tested one shallow path with unusual confidence.

Automated input generation succeeds when it balances three forces:

- **validity**: enough inputs pass shallow checks and reach meaningful logic;
- **diversity**: inputs explore genuinely different structures and behaviors;
- **pressure**: feedback directs effort toward boundaries the corpus has not
  reached.

Different testing traditions choose different balances. Property-based tools
generate from a model of valid data. Coverage-guided fuzzers mutate examples
and retain variants that reveal new behavior. Symbolic executors solve path
conditions to manufacture an input for a chosen route. In a mature test system,
they exchange seeds and counterexamples.

At the scale of machine-written code, this search is the center of the
engineering process. People cannot enumerate the cases and agents should not
grade their own patches. We build a process that generates situations capable
of contradicting the current artifact, preserves every useful contradiction,
and turns it into the next, sharper test.

## Generate from the domain

QuickCheck made a simple arrangement influential: the programmer writes a
property as an executable Boolean claim, and the tool supplies many generated
arguments.[^ch19-quickcheck]

```text
property reverse_twice(xs):
    reverse(reverse(xs)) == xs
```

The apparent work is writing the property. The lasting work is designing the
generator. A uniform integer generator almost never selects `0`, `-1`, the
largest representable value, or two values whose sum overflows. A uniform list
length wastes time on sizes too large to diagnose. A generator should mix:

- ordinary representatives;
- exact boundaries and their neighbors;
- empty, singleton, duplicate, and maximum-sized structures;
- semantically related values, such as overlapping intervals;
- invalid values by named invalidity class; and
- recursive structures under an explicit size budget.

Record the distribution. If a property discards inputs whose precondition is
false, report the discard rate and classify successful cases. A test that
claims to cover balanced trees may have generated only leaves. Randomness does
not guarantee variety; it conceals a distribution unless we measure it.

Use separate generators for valid and invalid data. Generating arbitrary
objects and filtering for validity becomes exponentially wasteful as constraints
accumulate. Constructing a valid object from its grammar or state machine lets
the test reach deep logic. Invalid generators should violate one understood
constraint at a time when the oracle needs to predict the rejection.

## Shrink the counterexample

A generated failure is often too large to understand. Property-based systems
therefore *shrink*: they search for a smaller input that still fails. A list can
lose chunks, integers can move toward zero, trees can replace nodes with
children, and action sequences can delete steps.

Shrinking is a semantic operation. Removing a setup action may make every later
action invalid. Simplifying a program may introduce undefined behavior. The
shrinker must preserve enough validity to keep the failure meaningful.

Shrinking yields a local minimum under its reductions and search order, not
necessarily the smallest case. Preserve the original input and seed, generator
version, and minimized case.

Minimization changes the economics of debugging. A 40,000-byte crashing file is
a security report. A 17-byte file with one malformed length is an explanation.
An agent can often repair the latter without loading the fuzzer, corpus, and
parser implementation into one context.

## Let execution guide mutation

A coverage-guided fuzzer begins with a corpus of seeds. It flips bits, changes
integers, deletes and inserts blocks, splices inputs, and runs the target under
lightweight instrumentation. If a mutation reaches a previously unseen edge or
edge-frequency class, it becomes a new seed. Crashes, sanitizer failures,
timeouts, and explicit invariants are saved as findings.

American Fuzzy Lop made this loop fast enough for routine use.[^afl] Compile-time
instrumentation hashed each control-flow edge into a shared bitmap and bucketed
its hit count. The parent retained any input that set a new edge or count bucket.
An in-process fork server paused after initialization and forked test children,
avoiding fresh startup for every mutation. AFL knew no file format: seeds
provided valid footholds, mutations variation, and edges the selection signal.

Coverage is only a proxy. Two inputs can reach the same edge and put radically
different values into a data structure. A checksum can block all mutations from
reaching the next stage. Stateful protocols may require ten valid messages
before one interesting transition. Improve the feedback signal when the risk
demands it: parser states, allocation-size buckets, protocol transitions,
comparison operands, semantic event types, or application invariants.

Instrument a narrow harness. Parse one object without starting the whole
server; invoke one protocol handler with a virtual transport; expose an in-memory
database transaction. Faster executions buy more search, but only if the harness
preserves the behavior and checks cleanup. Run sanitizers and assertions. Treat
hang detection carefully: slow input is not necessarily deadlock.

Deduplicate the corpus by behavior and failure signature. Keep small seeds for
distinct regions and preserve historical failures outside the exploratory
queue; near-duplicates add storage, not evidence.

## Ask a solver for the branch

Symbolic execution replaces an input value with a symbol and executes operations
as expressions over that symbol. At a branch such as `x * x == 144`, it forks
paths and accumulates constraints. A solver can produce concrete `x` values for
a feasible branch.

This sounds like perfect path coverage. Three problems intervene. Branching
creates an exponential number of paths. Loops and recursion may be unbounded.
System calls, floating point, cryptography, concurrency, and large library
models strain the solver or the execution engine. Symbolic tools prioritize,
merge, bound, approximate, and concretize just as other analyses do.

Concolic execution mixes one concrete run with symbolic tracking. When the run
takes a branch, the engine negates a collected condition and solves for an input
that should take the other direction. Concrete behavior gets through difficult
operations; constraints provide direction.

KLEE symbolically executed LLVM bitcode while modeling symbolic command-line
arguments, files, and selected system calls.[^klee] On all 89 GNU Coreutils
programs in the study, it generated concrete tests for paths it reached. Across
452 applications totaling more than 430,000 lines, it found 56 serious bugs;
three Coreutils defects had survived for more than fifteen years. Search
heuristics and environment models bounded the result: a solver-generated input
proves reachability in KLEE's modeled path, not completeness in deployment.

## Csmith: validity is the engineering achievement

Compilers are ideal for differential testing: many implementations accept the
same language, and a wrong optimized result can be compared with another
compiler or optimization level. Random C, however, easily invokes undefined or
unspecified behavior. Then disagreement is permitted and the oracle collapses.

Csmith generated complex, terminating C while avoiding the 191 kinds of
undefined behavior cataloged by C99, as well as unspecified behaviors that
defeat comparison.[^csmith] During generation it tracked pointer validity,
initialized objects, integer ranges, and side effects; safe wrappers prevented
division by zero and signed overflow. Each program checksummed its global state,
so compilers and optimization levels supplied the oracle. Over three years the
authors reported more than 325 previously unknown defects; every tested compiler
both crashed and silently miscompiled some valid input.

The random choices were easy. A faithful executable model of C validity made
them evidence; the generator was a specification artifact.

The same principle applies to API sequences, database workloads, games, and
agent tools. A generator needs to know which operations are available, which
preconditions make them meaningful, and which state transitions keep future
actions possible. Otherwise it tests validation wrappers forever.

## Performance claims need generated workloads

Latency, throughput, and resource promises have a case space too. “Make it
faster” does not define one. State the workload as data: input sizes and shapes,
read/write mix, concurrency, cache state, dependency delay, skew, and duration.
Include boundary and adversarial shapes implied by the algorithm. An average
over tiny arrays cannot expose an accidental quadratic path at a million
elements.

A useful claim names the consequence and the conditions: p99 latency below 200
ms at 2,000 requests per second under a specified request mix; peak resident
memory below 500 MB while importing a named corpus; recovery within 30 seconds
after one process fails. The benchmark is then an end-to-end test with a
quantitative oracle.

Construct it so it can disagree with the implementation. Consume the result so
an optimizer cannot delete the work. Vary inputs enough to expose accidental
caching. Check correctness during the performance run. State whether startup
and warm-up are included. For a service, distinguish a closed workload, in
which a fixed population waits for each response, from open arrivals that
continue while the system pauses; the former can hide overload by reducing the
offered rate.

Pin the artifact and machine class, interleave candidates, retain the raw
observations, and report dispersion rather than a naked speedup. Mytkowicz and
colleagues changed only environment size or object-file link order and reversed
apparent optimization results on SPEC CPU2006 programs because memory layout
altered cache and alignment behavior.[^bias] The response is not to demand
identical nanoseconds. It is to name the variation and design an experiment
whose uncertainty is smaller than the decision.

A benchmark establishes that a workload meets or misses a service promise. A
profile, introduced in Chapter 16, maps where time or space went. Do not use a
profile as the benchmark or a benchmark as an explanation.

## Combine the engines

No single search strategy dominates.

1. Begin with hand-written boundary cases and real examples.
2. Define structural generators and properties for the domain.
3. Feed generated and historical examples into a coverage-guided corpus.
4. Use symbolic or concolic execution on stubborn local branches.
5. Minimize every discovery with a validity-preserving reducer.
6. Turn the minimized case into a deterministic regression test with a named
   oracle.

Exchange artifacts: solver inputs become fuzzer seeds, fuzzer findings expose
missing grammar productions, and incident prefixes let every technique reach
deep state.

## Put agents on generator design, not random output

Ask an LLM reading types, schemas, parsers, and old failures to state a
generator's distribution, boundaries, recursive size controls, preconditions,
and shrink rules. Then measure the generated population.

Keep randomness reproducible. Log the seed, generator and target revisions,
configuration, schedule, and environmental inputs. When an agent reports a
failure, its first task is to replay it; its second is to minimize it without
changing the oracle. Only then should it edit production code.

Do not allow generated volume to stand in for search quality. A billion cases
behind the same parser rejection are one experiment. Reward novel semantic
states, killed mutants, newly exercised requirements, and distinct failures.

Testing improves the artifact visible to its cases. That creates a new danger:
the builder may learn the entire judge. Chapter 15 reserves some evidence
outside the optimization loop, so a rising test score can still reveal whether
the method generalizes.

## Notes

[^ch19-quickcheck]: Koen Claessen and John Hughes, “QuickCheck: A Lightweight Tool
    for Random Testing of Haskell Programs,” *ICFP 2000*, pp. 268–279,
    <https://doi.org/10.1145/351240.351266>.

[^afl]: Michal Zalewski, “American Fuzzy Lop,” project documentation,
    <https://github.com/google/AFL>.

[^klee]: Cristian Cadar, Daniel Dunbar, and Dawson Engler, “KLEE: Unassisted
    and Automatic Generation of High-Coverage Tests for Complex Systems
    Programs,” *OSDI 2008*,
    <https://www.usenix.org/conference/osdi-08/presentation/klee-unassisted-and-automatic-generation-high-coverage-tests-complex>.

[^csmith]: Xuejun Yang, Yang Chen, Eric Eide, and John Regehr, “Finding and
    Understanding Bugs in C Compilers,” *PLDI 2011*,
    <https://users.cs.utah.edu/~regehr/papers/pldi11-preprint.pdf>.

[^bias]: Todd Mytkowicz, Amer Diwan, Matthias Hauswirth, and Peter F. Sweeney,
    “Producing Wrong Data Without Doing Anything Obviously Wrong!” *ASPLOS
    2009*, <https://doi.org/10.1145/1508244.1508275>.
