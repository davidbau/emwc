# Chapter 20: Generators, Fuzzers, and Solvers

Uniformly random bytes are excellent at testing the first three lines of a file
parser. The magic number is wrong, so the parser rejects the file. Repeat a
billion times and we have tested the rejection path with unusual confidence.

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

The minimal result is not guaranteed to be globally smallest. It is a local
counterexample under the shrink relation and search order. Preserve the original
seed, random seed, generator version, and minimized case. A later shrinker may
produce a better explanation, but it should not erase the evidence first found.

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

American Fuzzy Lop popularized this feedback loop in a practical, efficient
form.[^afl] The fuzzer does not understand the input domain. The corpus provides
footholds, mutation provides variation, and coverage approximates novelty.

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

Curate the corpus. Deduplicate by behavior and failure signature, keep small
seeds that reach distinct regions, retire inputs made redundant, and retain
historical failures permanently outside the exploratory queue. A terabyte of
near-duplicates is not institutional memory.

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

KLEE demonstrated the ambition of this approach on systems software. It
symbolically executed LLVM code, generated tests for hundreds of programs, and
reported high aggregate coverage and defects in GNU Coreutils.[^klee] Its
results also relied on models of the environment and search strategies for an
enormous path space. Solver-generated input is evidence for the modeled path,
not evidence that the model included deployment.

## Csmith: validity is the engineering achievement

Compilers are ideal for differential testing: many implementations accept the
same language, and a wrong optimized result can be compared with another
compiler or optimization level. Random C, however, easily invokes undefined or
unspecified behavior. Then disagreement is permitted and the oracle collapses.

Csmith was built to generate complex C programs while avoiding these traps. It
tracked facts needed to prevent invalid pointer use, division by zero, signed
overflow, and other undefined behavior, then emitted deterministic terminating
programs whose results could be compared. Over three years, its authors reported
more than 325 previously unknown compiler bugs; every compiler they tested both
crashed and silently generated wrong code on some valid input.[^csmith]

The case reverses the usual emphasis. Calling a random-number generator was
easy. Building a generator with a sufficiently faithful model of C semantics
made the campaign useful. The generator was a specification artifact.

The same principle applies to API sequences, database workloads, games, and
agent tools. A generator needs to know which operations are available, which
preconditions make them meaningful, and which state transitions keep future
actions possible. Otherwise it tests validation wrappers forever.

## Combine the engines

No single search strategy dominates.

1. Begin with hand-written boundary cases and real examples.
2. Define structural generators and properties for the domain.
3. Feed generated and historical examples into a coverage-guided corpus.
4. Use symbolic or concolic execution on stubborn local branches.
5. Minimize every discovery with a validity-preserving reducer.
6. Turn the minimized case into a deterministic regression test with a named
   oracle.

Share artifacts in both directions. A solver-generated input may become an
excellent fuzzer seed. A fuzzer finding may reveal a grammar production missing
from the property generator. A real incident may supply the state prefix that
lets all three techniques reach deep behavior.

## Put agents on generator design, not random output

An LLM can read types, parsers, schemas, protocol code, and old failures to
draft a generator quickly. Ask it to state the distribution and coverage model,
not merely produce “random cases.” Have it identify boundary constants,
recursive size controls, validity preconditions, and shrink rules. Then measure
the resulting population.

Keep randomness reproducible. Log the seed, generator and target revisions,
configuration, schedule, and environmental inputs. When an agent reports a
failure, its first task is to replay it; its second is to minimize it without
changing the oracle. Only then should it edit production code.

Do not allow generated volume to stand in for search quality. A billion cases
behind the same parser rejection are one experiment. Reward novel semantic
states, killed mutants, newly exercised requirements, and distinct failures.

So far the environment has been a passive provider of one input. Many systems
fail only after clocks advance, packets vanish, processes restart, and actors
interleave. Chapter 21 turns the environment itself into a generated,
controllable world.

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
