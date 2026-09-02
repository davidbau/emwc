# Chapter 8: Searching for Counterexamples

Uniformly random bytes are excellent at testing the first three lines of a
file parser. The magic number is wrong, so the parser rejects the file.
Repeat a billion times and we have tested one shallow path with unusual
confidence.

A specification and an oracle tell us what a test can reject. Testing asks a
different question: which executions should we try? At the scale of
machine-written code this search is the center of the process. People cannot
enumerate the cases, and agents should not grade their own patches. The
project must generate situations capable of contradicting the current
artifact, keep every contradiction it finds, and turn each into the next,
sharper test.

## Generate from the domain

QuickCheck made a simple arrangement influential.[^quickcheck] The
programmer writes a property as an executable claim, such as
`reverse(reverse(xs)) == xs`, and the tool supplies generated arguments. The
apparent work is the property. The lasting work is the generator. A uniform
integer generator almost never produces zero, negative one, the largest
representable value, or two values whose sum overflows. A good generator
mixes ordinary values, exact boundaries and their neighbors, empty and
maximal structures, and recursive structures under a size budget. And it
measures its own output, because randomness does not guarantee variety. A
property that claims to cover balanced trees may have generated only leaves.

When a generated case fails, it is usually too large to understand.
QuickCheck therefore *shrinks*: it tries simpler candidates, shorter lists
and smaller integers, and keeps only those that still fail. Shrinking is a
heuristic search, not a proof of minimality, and it must preserve enough
validity to keep the failure meaningful. But it changes the economics of
debugging. A 40,000-byte crashing file is a security report. A 17-byte file
with one malformed length is an explanation, and an agent can often repair
the latter without loading the fuzzer, the corpus, and the parser into one
context.

## Let execution guide mutation

A coverage-guided fuzzer starts from a corpus of seeds, mutates them by
flipping bits and splicing blocks, and runs the target under lightweight
instrumentation. If a mutant reaches a control-flow edge no earlier input
reached, it joins the corpus. American Fuzzy Lop made this loop fast enough
for routine use: compile-time instrumentation hashed each edge into a shared
bitmap, and a fork server paused the target after initialization so that each
trial did not pay for startup.[^afl] AFL knew nothing about any file format.
The seeds gave it valid footholds, and the edges told it when a mutation had
found something new.

Coverage is only a proxy. Two inputs can reach the same edge with radically
different values, a checksum can block every mutation from the next stage,
and a stateful protocol may need ten valid messages before one interesting
transition. When the risk justifies it, improve the signal: parser states,
allocation sizes, protocol transitions, application invariants. Symbolic
execution attacks the stubborn branches directly, by treating an input as a
symbol, collecting the conditions along a path, and asking a solver for a
concrete value that takes the other side. KLEE applied this to all 89 GNU
Coreutils programs and found three defects that had survived for more than
fifteen years.[^klee] Paths multiply exponentially and solvers strain on
floating point and system calls, so the technique is a scalpel rather than a
replacement for the fuzzer.

## Validity is the achievement

Compilers are ideal for differential testing: many implementations accept
the same language. But random C easily invokes undefined behavior, and then
disagreement is permitted and the oracle collapses.

Csmith generated complex, terminating C programs while avoiding the 191
kinds of undefined behavior cataloged by C99.[^csmith] During generation it
tracked pointer validity, initialized objects, and integer ranges, and it
wrapped arithmetic so that division by zero and signed overflow could not
occur. Each program checksummed its global state, so the compilers judged
each other. Over three years the authors reported more than 325 previously
unknown bugs, and every compiler they tested both crashed and silently
miscompiled some valid input.

The random choices were easy. What made them evidence was a faithful
executable model of what a valid C program is. The generator was a
specification artifact, and the same is true of a generator for API
sequences, database workloads, or agent tool calls. It has to know which
operations are available, which preconditions make them meaningful, and
which transitions keep future actions possible. Otherwise it tests
validation wrappers forever.

That is the right place to put an agent. Ask an LLM that has read the types,
the schema, and the old failures to state a generator's distribution, its
boundaries, its preconditions, and its shrinking rules, and then measure the
population it produces. Do not let volume stand in for search. A billion
cases behind the same parser rejection are one experiment.

## Source notes

[^quickcheck]: Koen Claessen and John Hughes, [“QuickCheck: A Lightweight
    Tool for Random Testing of Haskell
    Programs”](https://doi.org/10.1145/351240.351266), ICFP 2000.

[^afl]: Michal Zalewski, [American Fuzzy Lop](https://github.com/google/AFL),
    project documentation.

[^klee]: Cristian Cadar, Daniel Dunbar, and Dawson Engler, [“KLEE:
    Unassisted and Automatic Generation of High-Coverage Tests for Complex
    Systems
    Programs”](https://www.usenix.org/conference/osdi-08/presentation/klee-unassisted-and-automatic-generation-high-coverage-tests-complex),
    OSDI 2008.

[^csmith]: Xuejun Yang, Yang Chen, Eric Eide, and John Regehr, [“Finding and
    Understanding Bugs in C
    Compilers”](https://users.cs.utah.edu/~regehr/papers/pldi11-preprint.pdf),
    PLDI 2011.
