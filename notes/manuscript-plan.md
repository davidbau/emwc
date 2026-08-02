# Manuscript plan

Architecture and production record for the complete first draft of *Engineering
Machine-Written Code*. All planned chapters, conclusion, and appendix were
drafted and committed by 2026-08-02; the reading order is in
[`../text/README.md`](../text/README.md).

## Book argument

An LLM gives a programmer the code-production capacity of a large team without
supplying the surrounding engineering organization. The book teaches the
technical mechanisms that let one person or a small group retain control:

1. Make an experiment repeat.
2. Expose the facts needed to judge it.
3. State important decisions in a compact language.
4. Reject forbidden artifacts mechanically.
5. Search executions for counterexamples.
6. Keep some evidence independent of the producer.
7. Move only as far as the evidence can see.
8. Shape the system so claims and changes remain local.
9. Preserve human understanding, judgment, and responsibility.

These mechanisms are not the whole job of a software engineer. They are tools
used amid inherited systems, changing organizations, deadlines, operations,
migrations, negotiation, and incomplete authority. Each chapter should show
who owns a claim, who sees the evidence, who can stop a change, and what it
costs to introduce the technique into a living system.

## Front matter

### Introduction: The Second Scaling Problem

The browser wars, Microsoft and Google release discipline, the NetHack port,
and the shift from coordinating many human code producers to controlling more
machine-written code than people can read.

### Chapter 1: What Is an LLM Agent?

The life of one coding request: context assembly, repeated model and tool
steps, and the return to the human. The second half exposes how workspaces,
history, checkpoints, memory, permissions, plans, goals, loops, MCP, plugins,
and subagents are implemented. Grounded in pinned source snapshots of three
open-source coding agents and current Claude Code and Codex product guides.

## Part I: Reproducibility — Making the Ground Stay Put

### 2. Reproducibility

Why ordinary software is built around exact claims; statistical behavior
versus invariants; the execution as program, acknowledged input, hidden
choices, environment, and observation.

### 3. Turning the World into Input

Clocks, random numbers, schedules, delivery order, allocation, failures, and
external services; dependency injection, deterministic simulation, record and
replay, schedule control, and reproducible views. Cases: FoundationDB, CHESS,
`rr`, Teleport.

### 4. Freezing the Artifact

Source is not the artifact: dependencies, generators, compilers, base images,
configuration, hardware, and supply chain. Hermetic and reproducible builds,
content addressing, lock files, provenance, and releases. Cases: Debian
Reproducible Builds, Bazel/Nix, Google release engineering.

## Part II: Observability — Deciding What to See

### 5. The Screen Is Not the State

Observation as a projection of execution; visible equality versus latent
divergence; selecting observations from invariants and failure hypotheses.
Case: the zombie and pony in NetHack.

### 6. Events with Meaning

Structured semantic events, identities, domain vocabulary, schemas,
cardinality, correlation, provenance, and durable trace formats. Why prose log
messages do not make a system observable.

### 7. Causality and Consistent Stories

Logical clocks, causal order, distributed tracing, consistent snapshots, and
the limits of wall-clock timelines. Cases: Lamport clocks, Chandy–Lamport
snapshots, Dapper.

### 8. The First Disagreement

Shared instrumentation for reference and new implementations, trace
alignment, comparators, normalization, first-divergence localization, dynamic
invariant discovery, and turning an observed distinction into a permanent
check. Cases: Teleport and Daikon.

### 9. Watching Without Changing

Probe effects, buffering, sampling, telemetry loss, overhead, privacy,
security, production cardinality, and testing the instrumentation itself.

## Part III: Specification — Languages for What Matters

### 10. Programming as Theory Building

Naur's theory-building view, tacit knowledge, inherited and generated systems,
and how precise artifacts help without pretending to contain the whole theory.

### 11. Languages for What Matters

Vocabulary, examples, schemas, types, tables, class models, policies, and
DSLs; UML as one member of the family; choosing the smallest representation
that preserves consequential distinctions. Cases: relational schemas, FHIR,
Cedar.

### 12. State Machines and Protocols

Permitted states and transitions, safety and liveness, messages and failures,
sequence diagrams versus executable models, and why concurrency forces a
temporal language. Cases: TCP or Raft, AWS/TLA+.

### 13. Specifications That Run

Reference implementations, executable models, conformance suites, generated
code, refinement layers, and specification evolution. Cases: ECMAScript and
Test262, the Web Platform and WPT, RISC-V/Sail, seL4.

## Part IV: Verification — Making Wrong Artifacts Unacceptable

### 14. Static Checking

Parsing, name resolution, control-flow graphs, local lint rules, compiler
warnings, and the trade between rejection power and false alarms. A checker as
project memory that runs on every generated change.

### 15. Types, Effects, and Ownership

Types as sets of admitted programs; representation invariants, nullability,
ownership, resource lifetimes, and effect propagation. Running example: every
asynchronous computation must be awaited, returned, joined, or explicitly
detached.

### 16. Rules That Cross the Codebase

Dataflow, call graphs, fixed points, abstract interpretation, taint, typestate,
architecture constraints, database and API rules, and custom project-specific
checkers. Cases: CodeQL/Semgrep-style queries and large special-purpose static
analyzers.

### 17. Contracts, Models, and Proof

Assertions, preconditions, postconditions, invariants, refinement types, model
checking, theorem proving, refinement, trusted bases, and choosing an
assurance level proportional to the claim. Cases: AWS/TLA+ and seL4 revisited
from the verification side.

## Part V: Testing — Searching for Counterexamples

### 18. The Oracle

Examples, properties, reference implementations, differential oracles,
metamorphic relations, human judgment, and the fundamental problem of knowing
that an output is wrong.

### 19. Coverage and the Quality of a Test

Statement, branch, condition, path, state, requirement, and feature coverage;
what coverage cannot say; assertion coverage and mutation testing; testing the
tests.

### 20. Generators, Fuzzers, and Solvers

Property-based testing and shrinking, grammar-aware generation,
coverage-guided fuzzing, corpora, symbolic and concolic execution, constraint
solving, deduplication, and permanent counterexamples. Cases: QuickCheck, AFL,
KLEE.

### 21. Simulated Worlds

Deterministic simulation, virtual clocks and networks, fault injection,
schedule exploration, model-based testing, accelerated time, and the boundary
between simulation and reality. Cases: FoundationDB, CHESS, Jepsen where
appropriate.

### 22. Replaying and Expanding Real Use

Capture and replay of production or contest sessions, sanitization, traffic
shadowing, trace mutation and splicing, workload models, privacy, and turning
incidents into durable tests. Case: Teleport sessions.

### 23. Measuring Time and Space

Benchmark design, noise and warm-up, throughput and latency distributions,
tail latency, memory and allocation, profilers, flame graphs, causality versus
correlation, regression gates, and performance budgets.

### 24. Agents That Test

Testing agents as stateful explorers; goals based on novelty, semantic
coverage, and failure hypotheses; separation of explorer and oracle; recording
and minimizing discoveries. Case: the NetHack YBA agent.

## Part VI: Adversaries — Keeping the Evidence Honest

### 25. Evidence the Builder Cannot See

Held-out tests, independent implementations, blind review, secret sessions,
evaluation leakage, test-set contamination, and why the producer must not own
all acceptance evidence.

### 26. When the Score Becomes the Target

Goodhart's law, reward hacking, tests weakened or disabled, compensating
epicycles, mutation of the judge, multiple independent signals, and audits of
the development process itself.

## Part VII: Change — Moving Without Losing the System

### 27. Small Steps and Hard Gates

Choose the check before the change; step size as a function of visibility;
finish and verify; bisectability, compatibility, staged rollout, rollback, and
gates that preserve accumulated evidence.

### 28. Structure for Checkability

Modularity and information hiding as ways to localize claims; pure cores and
effect boundaries; dependency direction; human-owned and generated surfaces;
why agents tolerate tangles longer than organizations can.

### 29. Changing the Theory

Maintenance, migrations, backward compatibility, deprecation, cleanup,
rewrites, epicycles, architectural recovery, and distill-and-reboot. The
system, its tests, and the organization must change together.

## Part VIII: Agency — What Is Left for the Human

### 30. Understanding Without Reading Everything

Operational, epistemic, and normative agency; narrow reading, hypothesis-led
investigation, instrumentation as external memory, asking agents for evidence,
and knowing when nobody has a theory of the system.

### 31. Recognizing What You Built

Understand, specify, build, recognize, and iterate; domain-level explanations,
attention after deployment, surprise as information, and revising the
specification rather than rationalizing the output.

### 32. Responsibility

Authority, ownership, professional judgment, signing one's name to code one
did not write, deciding which claims warrant stronger evidence, and the limits
of delegation.

## Conclusion: Engineering Evidence

The agent may be unpredictable and the implementation too large to read. The
engineer constructs an acceptance system from reproducible experiments,
visible facts,
precise languages, independent evidence, bounded changes, and accountable
decisions.

## Appendix: Starting a New Project

A practical setup sequence: repository and build identity, cheap static
checks, test and replay commands, artifact capture, semantic instrumentation,
held-out evaluation, change gates, agent instructions, and escalation rules.

## Chapter production protocol

Each chapter receives its own commit after this sequence:

1. **Intellectual tradition.** Locate foundational work, clarify terminology,
   and distinguish established results from current practice.
2. **Current advice.** Prefer primary papers, official standards, and mature
   engineering accounts; record retrieval dates for volatile material.
3. **Cases.** Select two or three cases that reveal different kinds of scale,
   including limitations and failed assumptions rather than only success.
4. **LLM translation.** State exactly what cheap code production changes, what
   remains unchanged, and which concrete practice the reader should adopt.
5. **Narrative.** Find the problem or story that makes the method necessary;
   do not write a literature survey with an LLM paragraph attached.
6. **Draft.** Use plain, direct prose; explain mechanisms; avoid inflated
   stakes, canned transitions, slogan piles, and synthetic quotations.
7. **Edit.** Read the complete chapter and neighboring chapters. Remove
   repetition, qualify claims, check links and source notes, and make the
   ending advance the book's argument.
8. **Commit.** Commit the chapter, its source map, and any figures together.

## Voice and perspective

- Begin from work an engineer can recognize, not a definition.
- Treat students as technically capable and organizationally inexperienced.
- Move between the engine room and the decision surface: mechanism, evidence,
  ownership, cost, and consequence.
- Do not pretend a greenfield technique can simply be installed. Show how it
  enters a living system and what resistance or migration it creates.
- Do not make the agent a fool. Assume strong implementation ability and ask
  what evidence the surrounding system supplies.
- Do not make the human a ceremonial reviewer. Give the human a specific
  decision, investigation, or responsibility.
- Use the NetHack port as a running experimental case, not as proof that every
  system is a game or has a reference implementation.
- Keep security, privacy, operations, compatibility, and organizational
  authority present where they change the technical method, without turning
  the book into a survey of those fields.
