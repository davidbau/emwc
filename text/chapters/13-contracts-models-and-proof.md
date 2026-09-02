# Chapter 13: Contracts, Models, and Proof

“Formally verified” is an incomplete sentence. Which artifact satisfies what
proposition, under which assumptions?

A sort may return an ordered permutation. A modeled protocol may never
acknowledge a write that can disappear. A compiler may preserve behavior
through its verified passes. None says “the software is correct.”

## Contracts assign ownership

Hoare gave program reasoning a compact form: if precondition \(P\) holds and
command \(C\) terminates, postcondition \(Q\) holds afterward.[^hoare] The
caller owns the precondition. The callee owns the postcondition.

A binary search can require a `SortedSequence` whose constructor establishes
order. A comment leaves the boundary negotiable at every call. This is why
the notation matters even when the formula is simple. It tells us exactly
where to look when the promised result does not follow. Either the caller
supplied an invalid value or the callee broke its contract.

An assertion marks a boundary in reasoning. Before it, the program
establishes a fact. After it, code may rely on that fact.

An unavailable network needs handling rather than an assertion. We want
assertions for states the program says are impossible. If the world
can produce the condition routinely, a crash has not made it impossible.

Refinement types put predicates on values. `{ i: Int | 0 <= i && i < n }`
can discharge an array-bounds obligation. Liquid Haskell checked more than
10,000 lines of libraries this way.[^liquid] Automation drops when a property
needs induction or a complicated heap. Every `assume` adds trust rather than
evidence.

## Model checking searches the modeled behaviors

Model checking explores every reachable state of an abstract system. Two
clients and three servers can expose a race if they preserve the necessary
interactions. Exploration of the wrong model is exhaustive only in
typography. Its states and transitions still need a maintained relationship
to code.

The checker can tell us that no modeled history violates the property. It
cannot tell us that the omitted sixth server or recovery step was irrelevant.
That judgment belongs at the model boundary.

## Proof, and what it assumes

A proof assistant checks a theorem about formal semantics and an artifact.
The seL4 proof assumes its hardware, boot code, assembly, and specification.
CompCert begins with a C syntax tree after preprocessing and parsing. It ends
with assembly before assembling and linking.[^compcert]

Its observable behavior includes I/O and termination but excludes time and
memory. The preprocessor, assembler, and hardware remain separate
obligations. When we say these systems are verified, the omissions are not
embarrassments to hide. They are the map of what the theorem actually bought
us.

Proof cost shapes architecture. seL4 was designed for verification. Adding a
proof to an unconstrained million-line system is a redesign. Different
methods can address different claims: proof for a ledger core, model checking
for replication, and tests for the interface. We want the narrowest strong
claim that can see the consequence we care
about, not the method with the grandest name.

An agent can draft contracts, models, and routine proof steps. A mechanical
checker rejects invalid steps without trusting their author. It will also
accept a vacuous postcondition, a convenient new axiom, or a clean model
unrelated to the program. The claim, model boundary, and admitted assumptions
remain separate judgments. A deliberate defect can test whether the proof
sees the intended property.

This is the formal version of testing the test. If we break conservation and
the proof remains green, the beautiful theorem is about something else.

## Source notes

[^hoare]: C. A. R. Hoare, [“An Axiomatic Basis for Computer
    Programming”](https://doi.org/10.1145/363235.363259), *Communications of
    the ACM* 12(10), 1969.

[^liquid]: Niki Vazou, Eric L. Seidel, and Ranjit Jhala, [“LiquidHaskell:
    Experience with Refinement Types in the Real
    World”](https://doi.org/10.1145/2633357.2633366), Haskell Symposium 2014.

[^compcert]: CompCert, [user manual](https://compcert.org/man/manual001.html).
