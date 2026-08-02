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

This is attractive when the language is narrow and runtime cost is acceptable.
It creates a critical trusted component. The interpreter, parser, evaluator,
version selection, and input mapping must be tested and, for consequential
decisions, independently analyzed. If application code performs half the
authorization before calling the policy engine, the apparent single source is
not the effective policy.

### Generate the implementation

A schema can generate types, serializers, validators, database migrations, and
API clients. An instruction definition can generate a simulator. Generation
eliminates repetitive hand translation and makes regeneration cheap.

The generated files are not the source of authority. Pin the generator and its
dependencies, record their identities in the build, and test the generator
against known inputs and outputs. Review changes to the specification and the
generator separately. When regeneration produces a giant diff, summarize the
semantic change and verify that no hand edits are being overwritten.

Generation works best when the mapping is structural. It becomes harder when
the target requires domain decisions the source language cannot express. Do
not hide those decisions in generator hooks no one reviews.

### Test conformance

A conformance suite supplies inputs and checks observations promised by the
specification. Independent implementations can run the same suite. The suite
also makes disputed wording concrete: a small example can show exactly which
result a clause requires.

Tests are finite. Passing every case does not imply conformance outside the
cases, and two implementations can share the same misunderstanding. Track each
test to a specification clause or named requirement. Include negative cases,
boundary values, invalid inputs, and interactions among features. Measure
coverage of requirements and model transitions, not only lines in one
implementation.

Keep the suite independent enough that a candidate cannot rewrite its judge.
Changes to expected results require specification review. A failing new test
may expose an implementation bug, a test bug, or an ambiguity in the standard;
the process needs a way to resolve all three.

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

The ECMAScript specification defines syntax, abstract operations,
specification-only types, and algorithms in precise pseudocode. Test262 is its
implementation conformance suite.[^test262] The suite aims to cover observable
behavior in the standard and, as of May 2025, reported more than 50,000 test
files. Its maintainers also say plainly that coverage is incomplete and tests
may contain omissions or errors. Mature new language proposals require tests
before advancing.

HTML and related web standards combine definitions, algorithms, state
machines, security rules, and decades of compatibility behavior. Web Platform
Tests supplies shared tests that run across browsers, with public cross-browser
results.[^wpt] A test accepted by several engines may reveal established web
behavior; a specification clause may show that all of them are wrong; a new
edge case may require both prose and tests to change.

This is a living specification system, not a one-way document handoff. Prose,
algorithmic notation, tests, implementations, issue discussion, and governance
correct one another. Compatibility is maintained by the whole institution.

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

This is specification reuse at a high level. The emulator and proof definitions
need not be independently reinterpreted from prose. A changed instruction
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
assembler.

The original result explicitly assumed correctness of the compiler, assembly,
hardware, and boot code. Later translation-validation work extended the chain
from covered C functions to their compiled binary, including compilation and
linking for stated GCC versions and optimization settings.[^sel4-binary] It
continued to exclude assembly routines and volatile hardware accesses.

This is the right way to read a large verification claim. Do not ask whether
the system is simply “proved correct.” Ask:

```text
which abstract property
which implementation layer
which refinement relation
which tool and trusted base
which environmental assumptions
which code and configurations excluded
```

The answer is still remarkable. Its precision makes the remaining work
visible rather than diminishing the achievement.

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
static structure, temporal models, and executable connections. The next part
changes direction. Instead of describing what should exist, we build machinery
that rejects artifacts which cannot satisfy the rules. We begin with the most
ordinary and scalable form of that machinery: static checking.

## Notes

[^test262]: TC39, [*ECMAScript Language Specification*](https://tc39.es/ecma262/) and [Test262](https://github.com/tc39/test262), the official ECMAScript conformance suite.

[^wpt]: WHATWG, [*HTML Living Standard*](https://html.spec.whatwg.org/); [Web Platform Tests documentation](https://web-platform-tests.org/) and [results](https://wpt.fyi/).

[^sail]: RISC-V International, [*Formal Specification of the RISC-V ISA*](https://github.com/riscv/sail-riscv), Sail model and documentation.

[^sel4]: Gerwin Klein et al., [“seL4: Formal Verification of an Operating-System Kernel”](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract), *Communications of the ACM* 53, no. 6 (2010), 107–115.

[^sel4-binary]: Thomas Sewell, Magnus Myreen, and Gerwin Klein, [“Translation Validation for a Verified OS Kernel”](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract), *PLDI* (2013), 471–481.
