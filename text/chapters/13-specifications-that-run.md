# Chapter 13: Specifications That Run

A state diagram says that `Authorized` may become `Captured`. The implementation
sets a database field to `captured` before calling the provider. Does that
follow the diagram?

The words are the same. The causal order is not. A human may notice the error
in a small handler. Across dozens of generated services, we need a maintained
connection between the compact specification and the artifact.

There are several ways to build that connection:

```text
specification --interpret--> decision
specification --generate---> implementation
specification --derive-----> tests and documentation
specification --compare----> conformance result
implementation --refine----> abstract behavior
execution ------trace------> specified event or transition
```

Each arrow is a claim with a mechanism, owner, and boundary. No arrow covers
everything. The engineering task is to choose a chain strong enough for the
consequence at stake.

## Executable does not mean correct

An executable specification is a program at a deliberately chosen level of
abstraction. It may be an interpreter for a policy, a reference model of an
instruction, a state-machine simulator, a mathematical model that a checker can
explore, or a slow implementation used as an oracle.

Execution removes one source of ambiguity. Given an input, the artifact has
defined behavior. It does not establish that the behavior is wanted. The model
can omit a state, encode the wrong policy, contain a bug, or silently assume
reliable delivery. Executability answers “What does this text imply?” It does
not answer “Did we choose the right text?”

A reference implementation also risks overspecification. If consumers treat
every byte, iteration order, error message, and timing detail as authoritative,
the reference's accidents become requirements. State which observations form
the contract and which implementation details may differ.

The reference should be simpler than the production candidate along the
dimension under test. A slow integer model can be a good oracle for optimized
vector code. A second copy of the same complicated algorithm, translated by
the same agent, is weak independence.

## Four ways to connect a specification

### Interpret it directly

A policy engine can evaluate the policy source used in review. A workflow
runtime can execute the state-machine definition. The distance between
specification and behavior is small: the interpreter's semantics are the main
connection.

This creates a critical trusted component: parser, evaluator, version
selection, and input mapping need independent tests. If application code
performs half the authorization before calling the policy engine, the policy
source is not authoritative.

### Generate the implementation

A schema can generate types, serializers, validators, database migrations, and
API clients. An instruction definition can generate a simulator. Generation
eliminates repetitive hand translation and makes regeneration cheap.

Generated files are not authoritative. Pin and identify the generator, test it
on known cases, review source and generator changes separately, and summarize
the semantic change hidden by a large regenerated diff.

Generation works best for structural mappings. Do not hide unexpressed domain
decisions in generator hooks.

### Test conformance

A conformance suite supplies inputs and checks observations promised by the
specification. Independent implementations can run the same suite. The suite
also makes disputed wording concrete: a small example can show exactly which
result a clause requires.

Tests are finite and implementations can share a misunderstanding. Link each
test to a named requirement; cover negative cases, boundaries, invalid inputs,
and feature interactions; measure requirement and transition coverage.

Keep candidates from rewriting their judge. Treat changed expected results as
specification review: the fault may be in the implementation, test, or standard.

### Prove refinement

A refinement proof shows that every behavior of a lower-level artifact
corresponds to an allowed behavior of a higher-level specification, under
stated assumptions. This can cover whole classes of input and execution that a
test suite cannot enumerate.

The word *under* carries the important work. Which compiler semantics connect
source to binary? Is assembly included? What is assumed about hardware, memory,
boot code, and concurrency? Which functional and security properties are
actually stated? A proof is powerful because its claim is exact, not because
the word “verified” makes boundaries disappear.

Most projects will not prove their whole system. They can still use refinement
thinking. For every layer, ask what relation should connect its states and
outputs to the layer above, and what evidence checks that relation.

## The web: several artifacts under one institution

The web platform could not rely on one reference browser. Its value depends on
independent engines agreeing closely enough that the same pages work across
them.

The ECMAScript specification defines syntax and algorithms using abstract
operations and specification-only values such as Completion Records. Test262
turns individual normative claims into small programs with metadata naming the
language feature, edition, flags, and expected positive or negative outcome.[^test262]
At repository revision `b363f29d3c43` (July 31, 2026), its `test` tree held
53,869 JavaScript files. The maintainers still say coverage is incomplete and
tests can be wrong; proposals need tests before advancing to maturity.

HTML and related web standards combine definitions, algorithms, state
machines, security rules, and decades of compatibility behavior. Web Platform
Tests supplies shared tests that run across browsers, with public cross-browser
results.[^wpt] A test accepted by several engines may reveal established web
behavior; a specification clause may show that all of them are wrong; a new
edge case may require both prose and tests to change.

Web compatibility is maintained by an institution, not by a one-way document
handoff. Prose, algorithmic notation, tests, implementations, issue discussion,
and governance correct one another.

The LLM-era lesson is direct. Cheap implementations increase the value of a
common contract. An agent can write another parser or browser subsystem. It
cannot create interoperability by claiming to have followed the standard. Run
the independent suite, preserve unexpected differences, and send ambiguities
back to the specification process.

## Sail and RISC-V: one semantics, several products

An instruction-set architecture must say what machine instructions do while
serving hardware designers, compiler writers, operating-system authors,
simulator builders, verification engineers, and test developers. Traditional
vendor pseudocode is readable but often lacks a precise executable semantics.

The Sail RISC-V model, adopted by RISC-V International, specifies instruction
formats, encoders, decoders, and instruction behavior in the Sail language.[^sail]
The toolchain can type-check the model and use it to generate executable
emulators, documentation fragments, specification-coverage information,
instruction-sequence tests, models for relaxed-memory tools, and definitions
for theorem provers.

The emulator and proof definitions are both generated from the Sail semantics
rather than independently reinterpreted from prose. A changed instruction
semantics can flow into several products. Disagreement among those products can
also expose a generator, translation, or environmental error.

One source does not eliminate trust. The Sail compiler, backends, handwritten
runtime support, configuration, and surrounding prose remain part of the
claim. The benefit is that the boundaries are concrete enough to test and
improve.

## seL4: follow the claim down the stack

The seL4 microkernel verification shows how far a refinement chain can go.
The project constructed a high-level abstract specification of kernel behavior,
an executable specification, and a C implementation, then used machine-checked
proofs to establish that the implementation followed the abstract behavior.[^sel4]
The reported C implementation was 8,700 lines, with another 600 lines of
assembler. Constructing its functional-correctness proof took about twenty
person-years over four years and produced roughly 200,000 lines of Isabelle
proof script—a useful scale comparison with the kernel being proved.[^sel4-effort]

The original result explicitly assumed correctness of the compiler, assembly,
hardware, and boot code. Later translation-validation work extended the chain
from covered C functions to their compiled binary, including compilation and
linking for stated GCC versions and optimization settings.[^sel4-binary] It
continued to exclude assembly routines and volatile hardware accesses.

Do not summarize a large verification claim as “proved correct.” Ask:

```text
which abstract property
which implementation layer
which refinement relation
which tool and trusted base
which environmental assumptions
which code and configurations excluded
```

The precisely bounded claim remains remarkable and makes the unproved work
visible.

## Design the chain before generating code

For a project using an LLM agent, decide the specification connection before
the implementation grows:

1. Name the consequential claim and its human owner.
2. Choose the smallest authoritative representation.
3. Decide whether it will be interpreted, generated, tested, proved, or
   connected by some combination.
4. Version every artifact and tool along the chain.
5. Create positive, negative, boundary, and interaction cases.
6. Make runtime evidence cite specification concepts and versions.
7. Put changes to the specification surface under stricter review than routine
   generated implementation changes.
8. Record assumptions and uncovered gaps beside the result.

Agents are good at writing adapters from a schema, translating model traces
into tests, generating test matrices from requirements, and maintaining
cross-references. Give those tasks mechanical acceptance checks. Do not ask the
same unconstrained generation step to invent the requirement, implement it,
and declare the result conforming.

When the specification changes, rerun the chain. Regenerate derived artifacts,
execute old and new conformance suites, inspect compatibility, and record which
previously valid behaviors have become invalid. A living specification has a
release process.

The four chapters in this part have moved from tacit theory to vocabulary,
static structure, temporal models, and executable connections. They have not
established that an implementation follows the specification. The next part
begins with the most practical way to find out: generate cases capable of
contradicting it. Verification comes later, after testing, holdouts, coverage,
and simulation have made the limits of sampled evidence clear.

## Notes

[^test262]: TC39, [*ECMAScript Language Specification*](https://tc39.es/ecma262/) and [Test262](https://github.com/tc39/test262/tree/b363f29d3c43), the official ECMAScript conformance suite. The file count is for `.js` paths under `test` at the pinned revision, not a claim that each file corresponds to one requirement or one runtime case.

[^wpt]: WHATWG, [*HTML Living Standard*](https://html.spec.whatwg.org/); [Web Platform Tests documentation](https://web-platform-tests.org/) and [results](https://wpt.fyi/).

[^sail]: RISC-V International, [*Formal Specification of the RISC-V ISA*](https://github.com/riscv/sail-riscv), Sail model and documentation.

[^sel4]: Gerwin Klein et al., [“seL4: Formal Verification of an Operating-System Kernel”](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract), *Communications of the ACM* 53, no. 6 (2010), 107–115.

[^sel4-binary]: Thomas Sewell, Magnus Myreen, and Gerwin Klein, [“Translation Validation for a Verified OS Kernel”](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract), *PLDI* (2013), 471–481.

[^sel4-effort]: Gerwin Klein et al., [“Comprehensive Formal Verification of an OS Microkernel”](https://pmc.ncbi.nlm.nih.gov/articles/PMC5597727/), *ACM Transactions on Computer Systems* 32, no. 1 (2014), retrospective effort figures discussed in the authors' later analysis.
