# Outline: The Teaching Goals of the Book

This document describes the teaching goals of each chapter, not its contents.
Every chapter should advance a lesson that affects how the reader thinks or
works. Every case study should convey one step of that lesson. Material that is
accurate and interesting but does not advance the chapter's teaching goal
should be cut or moved to a note.

## The teaching goal of the whole book

When machines write more code than people can read, software engineering keeps
the resulting explosion of complexity under intentional human control:
understand the system, express what it should do, expose mismatches, and build a
process that improves both the system and our understanding of it.

The book develops this process through ten disciplines:

1. **Reproducibility:** repeatable executions let us dissect complexity one
   difference at a time.
2. **Observability:** expose behavior in a form that supports meaningful
   comparison and judgment.
3. **Specification:** precise language turns intention into something we can
   inspect and enforce.
4. **Testing:** systematic generation must search for cases at the scale of the
   system's behavioral complexity.
5. **Holdouts:** the builder must not control all the evidence used to judge its
   work.
6. **Coverage:** map what our executions have illuminated and where our
   understanding remains thin.
7. **Simulation:** construct controllable worlds that can reach behavior the
   deployed world rarely reveals.
8. **Verification:** mechanically check increasingly strong parts of the
   specification against the code.
9. **Change:** improvements must accumulate without destroying prior gains.
10. **Agency:** people must remain able to understand and direct the entire
    process.

These disciplines form a cycle rather than a pipeline ending in one approval.
Reproducibility and observability let experience improve our understanding.
Specification preserves what we decide. Testing, holdouts, coverage,
simulation, and verification expose different gaps between intention and
behavior. Controlled change incorporates what we learn without discarding what
already works. Human agency chooses what the process should improve and decides
which discoveries require a different goal rather than a different program.

## Introduction: The Second Scaling Problem

**Central claim.** LLMs have made the problems of senior, large-scale software
engineering immediate for every programmer: one person can now direct a body of
code too large to read or understand line by line.

**Arc.** Begin with the apparent novelty of machine-written code, then use the
Internet Explorer and Google stories to reveal the older scaling problem
beneath it. Microsoft did not scale by making six hundred people understand the
whole browser. It built a process in which thousands of changes could be
observed, tested, challenged, incorporated, and learned from without allowing
the product to dissolve into their sum. The book adapts that discipline to a
single engineer whose implementation capacity has suddenly become enormous.

**Exit test.** The reader can explain why faster code production increases the
need for a process that makes understanding and improvement cumulative.

## Chapter 1: What Is an LLM Agent?

**Central claim.** A coding agent is not an autonomous programmer hidden inside
an LLM. It is an ordinary controller that repeatedly assembles a transcript,
asks an LLM for the next token or tool call, executes permitted actions, records
their results, and decides when control returns to the user.

**Arc.** Follow one request through that loop. Then explain how context limits,
compaction, files, plans, memories, subagents, permissions, credentials, and MCP
change what enters the loop or what actions it may take. End by placing the
agent's short-lived work loop inside the longer engineering process through
which people preserve understanding, expose mistakes, and improve the system
over many sessions.

**Exit test.** The reader can reconstruct an agent trace, locate where each kind
of state lives, and decide what must be kept outside the transient conversation
so that the next session inherits what this one learned.

# Part I: Reproducibility — Making Experience Accumulate

This part moves the reader from “the program failed” to a repeatable experience
from which the project can learn: *this artifact, under these recorded
conditions, produced this behavior; we can reproduce it, change one thing, and
discover whether our explanation and correction hold up.*

## Chapter 2: Reproducibility

**Central claim.** Software engineering begins with reproducibility because an
experience cannot improve either the system or our understanding until we can
say which experiment occurred and repeat the conditions that define it.

**Arc.** Contrast the statistical promise of a learned system with the
per-operation promises of ordinary software. Show that reproducibility is not
the claim that the world is deterministic; it is the discipline of naming the
conditions under which behavior is compared. End with reproducibility as the
reason one failure, one explanation, and one correction can become a lasting
improvement rather than an anecdote.

**Exit test.** The reader can distinguish reproducibility from correctness and
state why a nonrepeating failure cannot reliably improve the next version.

## Chapter 3: Turning the World into Input

**Central claim.** Nondeterminism becomes engineerable when consequential
choices made by the environment—time, scheduling, randomness, delivery,
starting state, failure, and external responses—are turned into explicit
inputs.

**Arc.** Start with a function whose visible parameters do not explain its
behavior. Enlarge the input boundary until the missing choices have interfaces.
Use CHESS, `rr`, FoundationDB, and Teleport to demonstrate three operations:
control a choice, record a choice, and systematically vary a choice. Conclude
that replay tests our explanation of one world while exploration tests whether
the resulting correction generalizes to other possible worlds.

**Exit test.** Given a flaky system, the reader can inventory its hidden inputs
and design an experiment that can reproduce the mismatch, test an explanation,
and challenge the correction under varied conditions.

## Chapter 4: Freezing the Artifact

**Central claim.** Repeating the inputs is useless if we cannot identify the
program that received them. Source revision, build environment, dependencies,
generators, packaging, and signing determine which system our experience is
teaching us about.

**Arc.** Begin with two binaries built from the same source and show why they
can differ. Separate repeatable, reproducible, and hermetic build claims. Use
Debian, Nix, and Bazel to develop progressively stronger control over the build
function. End with the practical requirement that lessons and corrections
apply to an identified object, and that the object tested is the object
promoted and released.

**Exit test.** The reader can specify an artifact identity and identify the
undeclared build inputs that would prevent one experiment from informing the
next.

# Part II: Observability — Making Mismatches Visible

An execution does not explain itself. Observability selects facts from it;
specification supplies expectations; a comparator relates the two; an oracle
turns that relation into a useful judgment. This part begins with the facts a
system must expose and ends with mechanisms that can say exactly where an
observed execution diverged from what mattered.

## Chapter 5: The Screen Is Not the State

**Central claim.** A system does not become understandable by emitting more
data. It becomes understandable when its observation interface exposes the
semantic facts that distinguish behaviors we care about.

**Arc.** Begin with identical screens produced by different internal histories.
Show that every test and dashboard has a field of view: an observation function
that preserves some facts and discards others. Derive observations from
explicit failure hypotheses, then use the zombie and Knight Capital cases to
show the cost of naming the wrong facts. End by defining observability as a
designed semantic interface, not the quantity of telemetry emitted.

**Exit test.** The reader can turn an invariant and several failure hypotheses
into a minimal observation surface and explain which failures it still cannot
distinguish.

## Chapter 6: Events with Meaning

**Central claim.** A durable event is a typed domain fact with stable identities,
not a sentence that happened to be printed during execution. It lets one run
contribute to a shared understanding that outlives the process and conversation.

**Arc.** Transform a plausible log line into a record that answers: what
happened, to which subject, during which operation and attempt, according to
which schema and source? Show why a process history also needs a case identity.
Use LMAX to demonstrate the far end of the idea: events can become the system's
authoritative memory. End with event vocabulary as an architectural commitment
that implementation, tests, operators, and future agents can share.

**Exit test.** The reader can design and critique an event schema that remains
joinable and interpretable across services, retries, versions, and successive
attempts to improve the system.

## Chapter 7: Causality and Consistent Stories

**Central claim.** Timestamps cannot by themselves explain a distributed
execution. A defensible account requires recorded causal edges and an explicit
rule for which observations can coexist in one global state.

**Arc.** Move from misleading wall-clock order to happens-before and partial
order. Build a consistent cut from local states and messages. Use
Chandy–Lamport to expose the assumptions behind a global snapshot and Dapper to
show causal identity as shared infrastructure. End with the trace as a graph an
engineer or agent can query, use to test an explanation, and compare after a
change—not a timeline it can merely narrate.

**Exit test.** The reader can distinguish temporal proximity from causation and
judge whether a collection of distributed observations describes a possible
system history from which a valid lesson can be drawn.

## Chapter 8: Comparators and Oracles

**Central claim.** Observed facts become a test only when a comparator relates
them to an expectation and an oracle decides whether the relation is
acceptable. The comparator defines which differences count and which are
deliberately ignored.

**Arc.** Start with an execution whose output looks plausible but is wrong.
Develop exact expected values, properties, differential comparisons,
metamorphic relations, implicit failures, and structured human judgment as
different forms of oracle. Then align two executions at semantic boundaries
and locate their first disagreement. Use the NetHack port to show how that
first disagreement can reveal a false assumption about the old program and
produce a new invariant, not merely a patch.

**Exit test.** The reader can design an observation format and comparator,
explain the classes of mismatch they cannot see, and state what the first
divergence between two executions actually establishes.

## Chapter 9: Watching Without Changing

**Central claim.** An observer consumes time, memory, bandwidth, privacy, and
attention, and may alter the behavior it is meant to report. Measurement is
part of the improvement process and must have its own correctness contract.

**Arc.** Begin with a probe that makes a race disappear or overwhelms its
buffer. Derive explicit policies for backpressure, loss, sampling, cardinality,
and sensitive data. Use DTrace to show how a carefully constrained observation
mechanism can remain powerful. End by testing the observer for distortion,
omission, and unsafe disclosure.

**Exit test.** The reader can state an observation budget and design a test that
detects when the measurement channel lies or changes the measured system.

# Part III: Specification — Giving Intent Durable Form

Observation tells us what happened. Specification states what should happen.
It begins with human language because the first task is deciding and
communicating what people want. It progresses toward schemas, protocols,
properties, and formal languages that can guide generation, supply assertions
for tests, and eventually support mechanical verification against code.

## Chapter 10: Programming as Theory Building

**Central claim.** The maintained product of programming includes a human
understanding of how the system corresponds to its world. Code records
consequences of that understanding but cannot, by itself, preserve what people
need to change the system well.

**Arc.** Use Naur's compiler case to separate possession of source from
possession of the understanding that produced it. Show why production success
also fails to establish understanding. Develop practices that force concepts,
alternatives, predictions, and rationale into durable artifacts. End with
understanding as something people continually test, revise, and teach while
agents revise the implementation.

**Exit test.** The reader can identify a consequential part of the team's
understanding, test whether it is shared, and choose an artifact or experiment
that would preserve or correct it.

## Chapter 11: Languages for What Matters

**Central claim.** Human-readable formal languages—schemas, tables, policies,
types, and DSLs—are the engineer's principal lever over machine-written code:
they make important distinctions concise enough for people to inspect and
revise, and precise enough for machines to use throughout a growing system.

**Arc.** Begin where natural-language instructions lose a distinction in a sea
of detail. Develop vocabulary into schemas and, when justified, a small domain
language. Use FHIR and Cedar to show the institutional work encoded in such a
language, not merely its syntax. End with a specification surface deliberately
smaller and more stable than the implementation it governs, but designed to
change when experience teaches the project a better distinction.

**Exit test.** The reader can decide whether a domain needs prose, a schema, or
a DSL and design the smallest language in which critical choices can be
preserved, challenged, and improved.

## Chapter 12: State Machines and Protocols

**Central claim.** A state machine compresses history into named situations and
makes impossible transitions visible; a protocol extends that discipline to
participants whose local views may disagree. It is both a design for the system
and a compact statement of the team's current understanding.

**Arc.** Derive state from the future decisions for which past history matters.
Name invalid transitions, then separate safety from liveness. Expand one
machine into a communicating protocol. Use TCP's strange states to show that
recovery history is part of the design and AWS's experience to show why the
model should precede multiplied implementation. End with failures feeding back
into an inspectable transition model rather than disappearing into patches.

**Exit test.** The reader can derive states and transitions from a workflow,
state its safety and liveness claims, and use an unmodeled recovery path to
improve both model and implementation.

## Chapter 13: Specifications That Run

**Central claim.** An executable specification gains authority only through an
explicit connection to implementation: interpretation, generation, conformance
testing, or proved refinement. Running by itself proves nothing.

**Arc.** Begin with a precise executable artifact that nevertheless specifies
the wrong thing. Compare the four connections and their different trusted
bases. Use web standards, Sail/RISC-V, and seL4 as progressively stronger—but
carefully bounded—chains from language to artifact. End by requiring a project
to name which artifact is authoritative, how a revised specification changes
the implementation, and how disagreement between them becomes visible.

**Exit test.** The reader can draw the chain between a specification and
deployed code, identify the unproved links, and trace how a newly learned
requirement would propagate through the chain.

# Part IV: Testing — Generating Cases

Testing is the main engine through which machine-written code and human
understanding improve together. Once the observation and oracle are defined,
testing asks which executions to try. A useful testing process does not merely
accumulate examples; it creates, selects, shrinks, and preserves cases that can
contradict the current implementation or understanding. A case may be an input,
a history, an adversarial action, or a workload used to test a latency,
throughput, or resource promise.

## Chapter 14: Testing

**Central claim.** Testing at LLM scale means engineering a search over cases,
not asking an agent to write a larger pile of conventional unit tests.
Generators create valid domain situations, feedback directs attention, solvers
reach hard constraints, and shrinkers turn discoveries into explanations.

**Arc.** Begin with hand-selected examples and show the limits of enumerating a
large behavior space. Generate cases from domain properties, then preserve the
smallest failure. Introduce coverage-guided mutation and constraint solving as
complementary search policies. Use Csmith to show that generating only
well-defined C programs was the central engineering achievement. Treat
workloads, boundary values, histories, and adversarial inputs as different case
spaces; distinguish an end-to-end performance benchmark from the profile that
will later help explain it. End with the LLM improving representations and
search strategies rather than grading or narrating its own output.

**Exit test.** The reader can identify the case space behind a claim, design a
generator and shrinker for it, choose when feedback or a solver should guide
the search, construct a workload for a quantitative promise, and turn a minimal
failure into a durable regression or revised property.

# Part V: Holdouts — Evidence the Builder Cannot Shape

Visible tests are part of development: they teach the builder what to produce.
They cannot also be the only measure of whether the result generalizes. Some
cases, judges, implementations, or observations must remain outside the
builder's optimization loop.

## Chapter 15: Holdouts

**Central claim.** An improvement process needs evidence independent along the
dimension in which correlated error is dangerous. If the builder can see and
alter every judge, system and evidence can converge on the same mistake while
every score improves.

**Arc.** Begin with a builder that passes every visible test and fails the next
case. Separate public tests that teach from held-out tests that measure, then
examine independence of author, implementation, information, tool,
organization, and environment. Use Teleport and N-version programming to show
both the value and limits of independence: separate teams can share the same
mistaken specification. Bring in Campbell's law and test-suite-based repair to
show how a score becomes a target. End by feeding genuine surprises back into
the public development process only after recording what independence they
provided.

**Exit test.** The reader can identify how a builder might shape its apparent
success, choose a form of independence that addresses the actual correlated
risk, and decide which information a holdout may safely return without ceasing
to be a holdout.

# Part VI: Coverage — Mapping the Blind Spots

Individual tests produce local evidence. Coverage and profiling project one or
many executions onto a map of the whole system. Coverage marks which structures
were reached; profiling weights executed structures by time, allocation,
memory, I/O, or another resource. Neither establishes correctness. Both reveal
where the project's account of the system remains thin.

## Chapter 16: Coverage and Profiles

**Central claim.** A coverage report or profile is a map for directing the next
investigation, not a score or explanation. Its meaning depends on the structure
being mapped, the executions that produced it, and the observations capable of
detecting failure there.

**Arc.** Move from statement coverage through branches, decisions, states,
requirements, and interactions. Ask whether reaching code also reached an
assertion capable of noticing a defect; use mutation testing to test the test
and SQLite to show the work behind meaningful high coverage. Then reinterpret
a profile as weighted coverage: a sampled time profile, allocation profile,
heap profile, and I/O profile reveal different distributions over the executed
system. Distinguish profiles that locate work from benchmarks that establish an
end-to-end service promise. End by using both maps to state a blind spot and
design the next experiment.

**Exit test.** The reader can name the denominator behind a coverage claim,
identify an unexamined region or weak oracle, interpret a time or space profile
without confusing cost with cause, and propose an experiment that would improve
the map.

# Part VII: Simulation — Constructing Test Worlds

Coverage tells us what ordinary executions have missed. Simulation makes the
environment programmable so the project can reach those states deliberately.
A test world may be synthetic, recorded from production, or operated by an
adaptive agent; in each case the engineering problem is to define which parts
of reality are inside the boundary and how discoveries survive the run.

## Chapter 17: Simulation

**Central claim.** A simulator turns otherwise uncontrollable conditions—time,
scheduling, networks, disks, failures, workloads, users, and long action
sequences—into test inputs. It allows one world to repeat and many possible
worlds to be searched.

**Arc.** Begin with a concurrent failure that production cannot safely or
reliably reproduce. Bring clocks, schedules, networks, disks, and processes
inside a deterministic boundary; use CHESS and FoundationDB to show systematic
schedule exploration and whole-cluster simulation. Import real worlds through
record/replay, shadow execution, and versioned session corpora, stating the
equivalence and privacy obligations of each. Finally introduce a testing agent
as an adaptive policy inside the world: the simulator supplies states and
consequences, the agent chooses actions, the oracle judges behavior, and
coverage directs further exploration. Use NetHack to show why semantic state,
long-horizon skills, and preserved journeys matter. End by testing the
simulator against reality and minimizing every discovered journey into a
replayable case.

**Exit test.** The reader can draw a simulation boundary, identify what remains
outside it, specify a repeatable scenario and exploration policy, and explain
how a recorded trace or agent-discovered journey will improve the next run.

# Part VIII: Verification — Making Specifications Enforceable

Testing and simulation inspect selected executions. Holdouts keep some of that
evidence independent. Verification makes a different move: it turns increasingly
precise parts of the specification into mechanical obligations over the
artifact. The progression begins with simple rules that reject recognizable
mistakes and ends with models and proofs connecting code to a formal
specification under stated assumptions.

## Chapter 18: Static Rules and Types

**Central claim.** A static rule turns a distinction people once had to remember
into a durable constraint on every future artifact. Lint rules, types, effects,
and ownership differ in reach, but all force generated code to confront a
general rule before it runs.

**Arc.** Begin with a bug pattern repeatedly caught in review. Specify what a
checker can see, and treat its diagnostic and repair path as part of the
product. Then move a distinction from a comment into data and follow it through
function signatures, effects, and resource ownership. Show how a rule can be
installed gradually in a living repository without normalizing exceptions.
End with the type and checker configuration as organizational memory that
applies to code its original author will never read.

**Exit test.** The reader can turn a recurring review comment into an adoptable
checker or interface constraint, state its false-positive and untyped
boundaries, and plan how the rule will be introduced and revised.

## Chapter 19: Rules That Cross the Codebase

**Central claim.** Some invariants live along paths rather than inside values or
functions. Abstract interpretation, call-graph analysis, and taint tracking
execute a cheaper approximation of the whole program so one system-wide rule
can govern code too large for a person to inspect.

**Arc.** Begin with a question no text search can answer, such as whether every
untrusted value passes a sanitizer before a sink. Show how summaries let the
question cross calls and how approximation creates false positives and false
negatives. Generalize from security to resource, effect, layering, and migration
rules. End with analysis as a maintained service that can answer recurring
codebase-scale questions for both people and agents, and whose approximation
changes as the specification and codebase evolve.

**Exit test.** The reader can formulate a source-to-sink or cross-call rule,
state the approximation it needs, interpret its result without overstating it,
and decide what an inconclusive result requires next.

## Chapter 20: Contracts, Models, and Proof

**Central claim.** Assertions, contracts, refinements, model checking, and proof
are not ranks on a ladder of virtue. They establish different propositions at
different costs. Engineering means choosing a mechanism strong enough for the
consequence and stating exactly what remains outside it.

**Arc.** Grow one claim from a runtime assertion to a boundary contract, value
refinement, behavioral model, and machine-checked proof. At each step identify
what becomes established, what assumptions enter the trusted base, which code
is connected to the specification, and which environmental facts remain
unproved. End with agents helping construct models and proof artifacts while
the human states the bounded proposition they support and treats a
counterexample as information about program, model, or assumptions.

**Exit test.** The reader can choose an appropriate verification mechanism,
write its guarantee without saying merely that the system was “proved
correct,” and identify the discovery that would force the guarantee or model to
be revised.

# Part IX: Change — Making Improvement Cumulative

An improvement is not cumulative if making the next one destroys behavior,
knowledge, or control established by the previous one. This part teaches how to
move the system in steps that remain understandable and how to reorganize it so
local improvements compose into a better whole.

## Chapter 21: Small Steps and Hard Gates

**Central claim.** A small change is valuable because people can understand
what it was meant to improve and what it actually changed. A hard gate keeps
that gain from being silently spent by the next change.

**Arc.** Choose the check before the edit, preserve valid intermediate states,
and make every commit explain one bounded intended improvement. Extend the idea
from continuous integration to canary deployment. Use Knight Capital to show
how an inconsistent deployment, reused behavior, and absent gate made it
impossible to preserve or even identify prior gains. End with a change protocol
through which many agent contributions remain intelligible and cumulative.

**Exit test.** The reader can decompose a migration into independently valid
steps, state what each step teaches or improves, and assign a rejection gate
and rollback boundary to it.

## Chapter 22: Structure for Checkability

**Central claim.** Good architecture lets understanding and improvement scale.
A boundary should make a consequential decision, effect, or environmental
dependency possible to explain, replace, observe, and check in isolation while
preserving the behavior of the whole.

**Arc.** Move from modules that merely group files to modules that hide
decisions and expose contracts. Put effects at named ports. Use SQLite's VFS
and FoundationDB's simulation boundary to show how production architecture can
make strong experiments possible. End with refactoring criteria based on the
recurring questions, simulations, checks, and changes the structure makes
cheap.

**Exit test.** The reader can redraw a component boundary around a claim and
show which explanation, test world, verification rule, or future change becomes
possible as a result.

## Chapter 23: Changing the Theory

**Central claim.** A large change succeeds only when the system and the team's
understanding move together. New concepts must propagate through data,
interfaces, tests, observations, and ownership, not merely implementation.

**Arc.** Distinguish local implementation change from representation, contract,
and theory change. Treat migration as an inventory followed by a systematic
demonstration that every old use has moved. Use parallel routing and
compatibility layers to keep intermediate states valid, but recognize
accumulating epicycles. End with rewrite or reboot as a justified act of theory
distillation, followed by reconstruction of the observations and checks through
which the new system can continue to improve.

**Exit test.** The reader can inventory the surfaces touched by a theory change
and decide whether to migrate, strangle, or rewrite without confusing new code
with completed improvement.

# Part X: Agency — Directing the Improvement Process

No automated process decides what the system should become, which surprise
should change our minds, or which improvement is worth its consequences. The
final part defines the human work of understanding and directing a process that
cannot be reduced to reading generated code.

## Chapter 24: Understanding Without Reading Everything

**Central claim.** Understanding a large system is not familiarity with all its
text. It is the ability to ask a consequential question, follow a bounded path
to evidence, revise the explanation, and preserve enough of what was learned to
guide the next change.

**Arc.** Separate operational, epistemic, and normative agency. Replace “explain
the repository” with a question that can change a decision. Use program slicing,
claim ledgers, experiments, coverage maps, and semantic indexes to build and
test a local explanation. End with understanding as organizational
infrastructure: a critical question has an owner, an evidence path, and a
result that can improve both system and future investigations.

**Exit test.** The reader can investigate one codebase-scale question without
reading everything and leave a claim ledger another engineer can challenge,
extend, and use.

## Chapter 25: Recognizing What You Built

**Central claim.** A system can satisfy its machine specification and still
fail its purpose in the world. Engineering therefore needs a recognition loop
in which stakeholders inspect consequences, discover missing distinctions, and
revise what the system is meant to do. The system improves our understanding of
the problem while that understanding improves the system.

**Arc.** Use Jackson's world, specification, and domain assumptions to explain
how a formally correct mechanism can produce the wrong world outcome. Develop
Schön's “back-talk” into a recognition plan with discriminating cases,
reversible pilots, and domain-level comparisons. Use Therac-25 to show a system
that made contradictory evidence hard to recognize. End by classifying
surprise before patching it: implementation defect, specification hole, bad
abstraction, or revised want.

**Exit test.** The reader can write a recognition plan and decide which part of
the system or development process must change when a faithfully implemented
result is rejected.

## Chapter 26: Responsibility

**Central claim.** Responsibility does not require a human to read or author
every line. It requires people with real authority to direct what the system is
becoming, demand evidence proportionate to its consequences, preserve bad news,
and stop an improvement process that is learning the wrong lesson.

**Arc.** Replace diff approval with a small assurance case or release warrant.
Match evidence and independence to consequence, then connect agent permissions
to real authority. Use the Uber crash to reject the powerless “human in the
loop” and Parnas's SDI resignation to establish refusal as technical work. End
with responsibility following actual control throughout development and after
release.

**Exit test.** The reader can write and challenge a release warrant, identify a
moral crumple zone, and name the person who has both the information and power
to redirect or stop the process.

## Conclusion: Making Improvement Cumulative

**Central claim.** Code is now cheap; coherent improvement is not. The scarce
product of software engineering is a process through which reproducible
experience, meaningful observations, precise intent, hostile evidence,
coverage maps, controlled worlds, mechanical constraints, disciplined change,
and responsible judgment improve both the system and our understanding of it.

**Arc.** Return to the Internet Explorer test lab and reinterpret it as a
machine through which hundreds of changes and discoveries could accumulate
into one coherent product. Walk once through the completed improvement cycle,
then name its limits: security, product judgment, operations, organizations,
law, and domain expertise remain real work. End not with the disappearance of
programming but with a more exact description of the engineer's product: a
system that can continue to become better without escaping human understanding
and intent.

**Exit test.** The reader can describe how a project learns from experience,
preserves what it learns, and turns many local changes into cumulative
improvement—and identify where that cycle currently breaks.

## Questions to resolve before rewriting

1. Does Observability now carry too much—semantic events, causality,
   comparators, and oracles—or do those subjects form the intended progression
   from raw execution to meaningful mismatch?
2. Can Testing sustain one ambitious chapter organized around generation and
   search, or does performance and workload testing require a second chapter?
3. Does *Holdouts* adequately name independent implementations, protected
   evaluation, and metric gaming, or is a broader section name needed?
4. Do coverage and profiling make one coherent chapter as unweighted and
   weighted maps of execution, or does the connection obscure important
   differences in their use?
5. Can Simulation responsibly combine synthetic worlds, replay, shadowing, and
   agent exploration, or should recorded and constructed worlds be taught
   separately?
6. Should one recurring system appear across the central sections so readers
   can watch its oracle, specification, case generator, holdout, coverage map,
   simulator, and verification rules improve together?
