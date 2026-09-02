# Chapter 8: Searching for Counterexamples

Uniformly random bytes are excellent at testing the first three lines of a
file parser. The magic number is wrong, so the parser rejects the file.
Repeat a billion times and we have tested one shallow path with unusual
confidence.

A specification and oracle say what a test can reject. Testing asks which
executions to try. With machine-written code, people cannot enumerate the
cases. The test generator must search for contradictions. We are not trying
to make the computer busy. Shallow activity can look like broad evidence.

## Generate from the domain

In QuickCheck, a programmer writes an executable property such as
`reverse(reverse(xs)) == xs`, and the tool generates arguments.[^quickcheck]
A uniform integer generator almost never produces zero, negative one, or two
values whose sum overflows. Useful generators mix ordinary values with
boundaries, empty structures, and recursive forms. A tree generator can claim
thousands of trials while producing only leaves.
When we measure the generated population, the generator itself becomes a
testable part of the specification.

QuickCheck also *shrinks* a failure by trying shorter lists and smaller
integers. Shrinking is heuristic and must preserve validity. A 40,000-byte
crashing file is a report. A 17-byte file with one malformed length is an
explanation. We can see the rule
in the small case without carrying the whole fuzzer and corpus into the
investigation.

## Let execution guide mutation

A coverage-guided fuzzer mutates a seed corpus and keeps inputs that reach new
control-flow edges. American Fuzzy Lop hashed edges into a shared bitmap and
used a fork server to avoid repeated startup.[^afl] AFL knew nothing about
file formats. The feedback loop remembers every input that teaches it a new
route. That is
why a crude bit flip can accumulate into a structured test rather than
starting again at the parser's first rejection.

Edges are still a crude signal. Two inputs can reach one edge with very
different values. A checksum can block every mutation from the code behind
it, and a protocol may require a long valid exchange. When the bitmap stops
helping, we can observe parser states, protocol transitions, or invariants
instead.

Coverage is only a proxy. A checksum may block mutation, and a protocol may
need ten valid messages before one interesting transition. Symbolic execution
can solve directly for inputs that cross stubborn branches. KLEE applied it
to 89 GNU Coreutils programs and found three old defects.[^klee] Exponential
paths keep it a scalpel rather than a replacement for fuzzing. No one search
signal sees the whole behavior.

## Validity is the achievement

Compilers are ideal for differential testing because many implementations
accept the same language. But random C easily invokes undefined behavior, so
disagreement may be legal. Csmith generated terminating programs while
avoiding 191 kinds of undefined behavior cataloged by C99.[^csmith]

It tracked valid pointers, initialized objects, and integer ranges. Each
program checksummed its global state so compilers could judge one another.
The authors reported more than 325 unknown bugs. Every compiler tested both
crashed and silently miscompiled some valid input.

The random choices were easy. The achievement was an executable model of a
valid C program. A generator for APIs or database workloads has the same
burden. Without preconditions and transitions, it tests validation wrappers
forever. Volume does not equal search.

Csmith could ask compilers to judge one another because it had first removed
undefined behavior from the dispute. The oracle depended on that domain
work. Without it, every disagreement had an easy explanation and proved
nothing.

A billion cases behind the same parser rejection are one experiment.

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
