# Chapter 20: Contracts, Models, and Proof

“Formally verified” is incomplete: which artifact satisfies what proposition,
under which assumptions?

A sort routine may be proved to return an ordered permutation of its input. A
replication protocol may be checked never to acknowledge a write that can later
disappear, within a model of five servers and a specified failure bound. A
compiler may be proved to preserve the observable behavior of source programs
through its verified passes. Each is a substantial result. None says “the
software is correct” without qualification.

Verification connects an artifact to a claim. Choose the method by consequence,
artifact stability, tractability, and ownership of the evidence.

## Assertions: make the assumption executable

An assertion states a fact that must hold at one program point:

```text
assert(buffer.length <= capacity)
```

Assertions are often treated as debugging debris. They are more useful when
they mark a boundary in the engineer's reasoning. Before this point the program
establishes the fact; after it, code may rely on the fact. If the assertion is
checked in tests or production, an invalid assumption becomes a localized
failure rather than corruption discovered later.

Choose assertions that express semantic impossibility: an index derived from a
validated record lies within the record; the current node appears in the
membership set; a transaction being committed is still open. Avoid assertions
that merely restate the line above or reject an ordinary environmental error.
An unavailable network is not an impossible state. It needs handling.

An assertion proves nothing about executions that never reach it, and an
assertion compiled out proves nothing at runtime. It still serves as an
executable proposition for tests, fuzzers, static analyzers, and future readers.
Its owner must decide whether failure terminates the process, rejects one
request, records telemetry, or triggers recovery. That operational policy is
part of the mechanism.

## Contracts: reason across a boundary

C. A. R. Hoare gave program reasoning a compact form:[^hoare]

```text
{P} C {Q}
```

If precondition `P` holds, and command `C` terminates, then postcondition `Q`
holds afterward. A loop invariant supplies the fact preserved across every
iteration. Rules for assignment, sequence, and branches let a proof of a whole
program be assembled from proofs of its parts.

This notation forces an important ownership decision. The caller establishes
the precondition. The callee establishes the postcondition. If a binary search
requires sorted input, either the caller proves the input sorted, the function
checks and rejects it, or the interface accepts a `SortedSequence` whose
constructor establishes the property. Leaving the requirement in prose makes
the failure boundary negotiable at every call site.

Contracts can be checked at runtime, statically, or both. Runtime checks see
concrete values but cover only executions that occur. Static proof covers the
program model but may need annotations and invariants that a solver cannot
infer. A practical design mixes the two: validate facts entering from the
world, represent them in a stronger internal type, and prove or check
compositions within the controlled core.

Be explicit about termination. A partial-correctness proof says what follows if
the computation finishes. A total-correctness proof also establishes that it
does. For a server loop intended to run forever, termination is the wrong
property; progress or response obligations must be stated differently.

## Refinements: put predicates on values

Ordinary types distinguish integers from strings. A refinement type can
distinguish integers satisfying a predicate:

```text
type Index(n) = { i: Int | 0 <= i && i < n }
```

A function accepting `Index(length(xs))` may index `xs` without a separate
bounds obligation. Liquid Haskell writes such refinements in comments, lowers
Haskell through GHC to Core, generates logical constraints, and sends them to
an SMT solver. Its introductory division contract requires a nonnegative
dividend and positive divisor and promises a nonnegative result no larger than
the dividend; satisfying it excludes divide-by-zero.[^liquid]

The 2014 evaluation checked more than 10,000 lines from `bytestring`, `text`,
`containers`, `vector-algorithms`, `xmonad`, and other libraries. It expressed
totality, termination, memory bounds, and data-structure invariants—not merely
toy arithmetic. Invalid constraints were mapped back from Core to source
locations, because a proof obligation that developers cannot locate is not a
usable checker.[^liquid]

Refinements sit between ordinary types and full program proofs. They preserve
a programming language's functions and modules while admitting arithmetic
relationships, lengths, ordering, and domain predicates. Automation is high
when the property fits the solver's logic. It drops sharply when reasoning
requires arbitrary induction, complex heaps, floating-point behavior, or
opaque libraries.

The result inherits a trusted base: source-to-constraint translation, logic,
theories, axioms, and solver or proof checker. `assume valid(x)` closes an
obligation by adding trust, not evidence. Count such assumptions.

## Model checking: search all the modeled behaviors

Testing chooses executions of an implementation. Model checking explores the
reachable states of an abstract system, usually exhaustively within the model.
Concurrent protocols are a natural target because a few operations and
failures produce many orderings.

The workflow is concrete:

1. define state variables and initial states;
2. define allowed transitions, including failures and retries;
3. state safety properties and, where appropriate, progress properties;
4. bound or abstract unbounded data enough to make exploration feasible;
5. run the checker; and
6. interpret a counterexample as a path through model states.

The hard work lies in the fourth step. Two clients and three servers are not a
small production deployment. They may nevertheless expose the essential race
if the abstraction preserves symmetry and the interactions on which the
property depends. Conversely, a large state space can omit the one transition
that reality contains. Exhaustive exploration of the wrong model is exhaustive
only in typography.

Beginning in 2011, AWS engineers used TLA+ on the difficult protocols inside
critical services, not entire implementations. As Chapter 12 described, TLC
found failure traces that stress tests and review had missed, while the model
gave reviewers one precise design to discuss.[^ch16-aws]

That bridge remains an obligation. Record which code states correspond to model
states, which events implement transitions, which implementation details were
abstracted away, and how changes to either side trigger review of the other.
Chapter 13 called this a conformance claim. Model checking strengthens one end
of the chain; it does not create the missing link automatically.

## Machine-checked proof: make every step inspectable

For the highest assurance, a proof assistant can check a theorem about a formal
semantics and an artifact. The human and automation construct definitions,
lemmas, invariants, and proof terms. A small proof-checking kernel verifies that
each step follows from the rules.

The seL4 microkernel shows how ambitious this can become. Its verification
connects an abstract kernel specification through an executable design and the
C implementation, with additional security theorems and, on supported
configurations, a connection to generated machine code. The work is maintained
as the kernel and its supported platforms evolve.[^ch16-sel4]

The value of this case is not the incantation “seL4 is proved correct.” It is the
published proof boundary. The project explains assumptions about hardware,
boot code, direct memory access, assembly, the specification, and physical
faults.[^sel4-assumptions] The resulting assurance claim names a theorem, an
artifact, the refinement chain, and the excluded mechanisms.

Proof cost shapes architecture. seL4 was designed for verification. Interfaces,
implementation language, kernel size, abstraction layers, and change process
were selected partly to make the claims tractable. Adding a proof after an
unconstrained million-line system is built is usually not the same project at a
higher quality setting. It is a redesign.

The trusted base never reaches zero. CompCert states its boundary with unusual
precision. Its theorem starts with a CompCert C abstract syntax tree *after*
preprocessing, parsing, type checking, and elaboration, and ends with an
assembly abstract syntax tree *before* assembly and linking. If compilation
succeeds, the target's observable behavior must be one allowed by—or an
improvement of—the source behavior.[^compcert] “Observable” includes I/O,
volatile accesses, termination, divergence, and runtime error, but excludes
time and memory consumption. Thus the verified passes preserve any source
property defined over those behaviors; the preprocessor, parser, assembler,
linker, and hardware remain separate obligations.

## Choose the narrowest strong claim

Assurance methods form a ladder, but a project need not climb it uniformly.

- Use assertions for cheap, local facts whose violation should stop or expose
  an execution.
- Use contracts and stronger types where obligations align with interfaces.
- Use static analysis where the property is a flow over many components.
- Use model checking where a small algorithm generates a dangerous temporal
  state space.
- Use deductive proof where the consequence justifies a stable formal model and
  sustained specialist ownership.

A payment system might prove the conservation rule in its ledger core, model
check its replication protocol, statically track untrusted data, assert internal
state transitions, and test the user interface. Using different methods is not
inconsistency. Each method is aimed at the claim it can see economically.

Start from consequence. What failure must be excluded? Write that proposition
before choosing a tool. Identify the artifact to which the proposition applies.
Then list the assumptions and gaps between that artifact and deployment. This
prevents an impressive technique from substituting for a relevant theorem.

## Proof in the agent loop

LLMs change the cost curve of formal methods. An agent can draft contracts,
translate a protocol into a model, fill routine proof steps, search a library of
lemmas, and respond to counterexamples. A mechanical checker can reject invalid
proofs without trusting the model that proposed them. This division is
promising: abundant proof construction paired with a small, deterministic proof
checker.

It also makes bad formalism cheap. An agent can prove a vacuous postcondition,
remove the transition that produces a counterexample, add an axiom equal to the
desired result, or verify a clean model unrelated to the implementation. The
proof checker will correctly accept the proposition it was given.

Keep three reviews separate:

1. **The claim:** Is the theorem consequential, nonvacuous, and stated in terms
   stakeholders recognize?
2. **The model:** Do its states, transitions, environment, and faults cover the
   intended system boundary?
3. **The evidence:** Does the checker accept without new assumptions, admitted
   lemmas, disabled cases, or an enlarged trusted base?

Have the agent report changes to each category explicitly. Mutation is useful:
break the implementation or model in ways the property should detect and
confirm that verification fails. Preserve counterexamples as regression cases.
Require a human owner for the theorem and its conformance map, not merely for
the proof files.

Verification can establish that every artifact inside a model satisfies a
claim. It cannot tell us whether users will accept the result, whether a picture
looks right, whether a ranking is useful, or whether an undocumented behavior
has become important. Its contribution to the improvement process is narrower
and durable: selected knowledge now constrains artifacts nobody has tested or
read.

Part IX asks how to change such a system without discarding the knowledge,
behavior, and control established by the previous change.

## Notes

[^hoare]: C. A. R. Hoare, “An Axiomatic Basis for Computer Programming,”
    *Communications of the ACM* 12, no. 10 (1969), pp. 576–580, 583,
    <https://doi.org/10.1145/363235.363259>.

[^liquid]: Niki Vazou, Eric L. Seidel, and Ranjit Jhala, “LiquidHaskell:
    Experience with Refinement Types in the Real World,” *Haskell Symposium
    2014*, <https://doi.org/10.1145/2633357.2633366>.

[^ch16-aws]: Chris Newcombe, Tim Rath, Fan Zhang, Bogdan Munteanu, Marc Brooker, and
    Michael Deardeuff, “Use of Formal Methods at Amazon Web Services,” 2014,
    <https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf>.

[^ch16-sel4]: Gerwin Klein et al., “Comprehensive Formal Verification of an OS
    Microkernel,” *ACM Transactions on Computer Systems* 32, no. 1 (2014),
    <https://trustworthy.systems/publications/nicta_full_text/7371.pdf>.

[^sel4-assumptions]: seL4 Foundation, “What the Proofs Assume,”
    <https://sel4.systems/Verification/assumptions.html>.

[^compcert]: CompCert, “A Formally Verified Compiler,” user manual,
    <https://compcert.org/man/manual001.html>.
