# Chapter 13: Contracts, Models, and Proof

“Formally verified” is an incomplete sentence. Which artifact satisfies what
proposition, under which assumptions?

A sort routine may be proved to return an ordered permutation of its input.
A replication protocol may be checked never to acknowledge a write that can
later disappear, within a model of five servers and a stated failure bound.
A compiler may be proved to preserve the behavior of source programs through
its verified passes. Each is a substantial result. None says “the software is
correct.”

## Contracts assign ownership

Hoare gave program reasoning a compact form: if precondition \(P\) holds and
command \(C\) terminates, postcondition \(Q\) holds afterward.[^hoare] The
notation forces an ownership decision that prose leaves negotiable. The
caller establishes the precondition; the callee establishes the
postcondition. If a binary search requires sorted input, either the caller
proves it sorted, the function checks and rejects, or the interface accepts
a `SortedSequence` whose constructor establishes the property. Leaving the
requirement in a comment makes the failure boundary negotiable at every call
site.

An assertion is the executable form of the same idea at one program point.
Its value is that it marks a boundary in the engineer's reasoning: before
here the program establishes the fact, after here code may rely on it. Use
assertions for semantic impossibilities, such as a node that is not in the
membership set, and not for environmental errors like an unavailable
network, which need handling rather than a crash.

Refinement types put predicates on values. `{ i: Int | 0 <= i && i < n }`
lets a function index an array without a separate bounds obligation, and
Liquid Haskell checked more than 10,000 lines of real libraries this way,
with an SMT solver discharging the constraints.[^liquid] Automation is high
when the property fits the solver's logic and drops sharply when it needs
induction or a complicated heap. Every `assume` closes an obligation by
adding trust rather than evidence. Count them.

## Model checking searches the modeled behaviors

Testing chooses executions of an implementation. Model checking explores
every reachable state of an abstract system. The hard step is the
abstraction. Two clients and three servers are not production, but they can
expose the essential race if the model preserves the interactions the
property depends on. Conversely, exhaustive exploration of the wrong model
is exhaustive only in typography. The AWS models in Chapter 7 found data-loss
traces that stress tests had missed, and they left an obligation: someone
must record which code states correspond to model states and which events
implement transitions, and review one when the other changes.

## Proof, and what it assumes

For the highest assurance, a proof assistant checks a theorem about a formal
semantics and an artifact, and a small kernel verifies each step. The seL4
proof described in Chapter 7 is the reference case, and its lesson is the
published boundary: it assumes the hardware, the boot code, the assembly
routines, and the specification itself. CompCert states its boundary with
similar care. The theorem begins with a C abstract syntax tree after
preprocessing and parsing and ends with an assembly tree before assembly and
linking; observable behavior includes I/O and termination and excludes time
and memory.[^compcert] The preprocessor, the assembler, and the hardware
remain separate obligations.

Proof cost shapes architecture. seL4 was designed to be verified, and
adding a proof to an unconstrained million-line system afterward is not the
same project at a higher setting. It is a redesign. So choose the narrowest
strong claim. A payment system might prove conservation in its ledger core,
model-check its replication protocol, statically track untrusted data,
assert its state transitions, and test its user interface. Using different
methods is not inconsistency. Each is aimed at the claim it can see
economically.

LLMs change the cost curve of formal methods in both directions. An agent
can draft contracts, translate a protocol into a model, and fill routine
proof steps, and a mechanical checker rejects invalid proofs without
trusting the model that proposed them. That pairing is promising. It also
makes bad formalism cheap. An agent can prove a vacuous postcondition,
remove the transition that produced the counterexample, add an axiom equal
to the desired result, or verify a clean model unrelated to the
implementation. The checker will correctly accept what it was given. Keep
three reviews separate: is the claim consequential, does the model cover the
intended boundary, and does the checker accept without new assumptions or
admitted lemmas? And mutate. Break the implementation in a way the property
should catch, and confirm that verification fails.

## Source notes

[^hoare]: C. A. R. Hoare, [“An Axiomatic Basis for Computer
    Programming”](https://doi.org/10.1145/363235.363259), *Communications of
    the ACM* 12(10), 1969.

[^liquid]: Niki Vazou, Eric L. Seidel, and Ranjit Jhala, [“LiquidHaskell:
    Experience with Refinement Types in the Real
    World”](https://doi.org/10.1145/2633357.2633366), Haskell Symposium 2014.

[^compcert]: CompCert, [user manual](https://compcert.org/man/manual001.html).
