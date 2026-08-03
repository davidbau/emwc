# Teaching Outline: The Argument of the Book

This document describes intellectual destinations, not coverage. A chapter
earns its place by changing how the reader thinks or works. A case study earns
its place by carrying one step of that change. Material that is accurate and
interesting but does not advance the chapter's argument should be cut or moved
to a note.

## The argument of the whole book

An LLM agent can produce and modify software faster than its human operator can
read it. Line-by-line supervision therefore fails almost immediately. The
engineer's new job is to construct an *acceptance argument*: a connected body
of claims and evidence explaining why a particular artifact may be trusted for
a particular use.

The argument accumulates in eight stages:

1. **Reproducibility:** identify the execution and artifact being judged.
2. **Observability:** expose the facts needed to judge their behavior.
3. **Specification:** give the desired facts and distinctions a precise language.
4. **Verification:** reject artifacts that violate mechanically checkable rules.
5. **Testing:** search executions for counterexamples to the remaining claims.
6. **Adversarial evidence:** keep the builder from manufacturing its own proof.
7. **Change:** preserve accumulated evidence while the system moves.
8. **Agency:** maintain enough understanding, attention, and authority to decide.

The chapters should not present these as a toolbox. Each part repairs a defect
in the acceptance argument produced by the previous part.

## Introduction: The Second Scaling Problem

**Central claim.** LLMs have made the problems of senior, large-scale software
engineering immediate for every programmer: one person can now direct a body of
code too large to read or understand line by line.

**Arc.** Begin with the apparent novelty of machine-written code, then use the
Internet Explorer and Google stories to reveal the older scaling problem beneath
it. Microsoft did not scale by making six hundred people understand the whole
browser; it built mechanisms through which bounded claims could be proposed,
tested, reviewed, and accepted. The book adapts that discipline to a one-person
team whose implementation capacity has suddenly become enormous.

**Exit test.** The reader can explain why faster code production increases the
need for software engineering rather than reducing it.

## Chapter 1: What Is an LLM Agent?

**Central claim.** A coding agent is not an autonomous programmer hidden inside
an LLM. It is an ordinary controller that repeatedly assembles a transcript,
asks an LLM for the next token or tool call, executes permitted actions, records
their results, and decides when control returns to the user.

**Arc.** Follow one request through that loop. Then explain how context limits,
compaction, files, plans, memories, subagents, permissions, credentials, and MCP
change what enters the loop or what actions it may take. End by separating the
unpredictable proposal loop from the deterministic acceptance loop around it.

**Exit test.** The reader can reconstruct an agent trace, locate where each kind
of state lives, and decide which permissions and persistent instructions a task
actually needs.

# Part I: Reproducibility — Identifying the Experiment

This part should move the reader from “the program failed” to a more disciplined
statement: *this artifact, under these recorded conditions, produced this
behavior, and we can make it do so again.*

## Chapter 2: Reproducibility

**Central claim.** Software engineering begins with reproducibility because no
comparison, diagnosis, or accumulated evidence is possible until we can say
which experiment occurred and repeat the conditions that define it.

**Arc.** Contrast the statistical promise of a learned system with the
per-operation promises of ordinary software. Show that reproducibility is not
the claim that the world is deterministic; it is the discipline of naming the
conditions under which behavior is compared. End with reproducibility as the
foundation on which evidence from many people and agents can accumulate.

**Exit test.** The reader can distinguish reproducibility from correctness and
state why a nonrepeating failure prevents rational debugging.

## Chapter 3: Turning the World into Input

**Central claim.** Nondeterminism becomes engineerable when consequential
choices made by the environment—time, scheduling, randomness, delivery,
starting state, failure, and external responses—are turned into explicit inputs.

**Arc.** Start with a function whose visible parameters do not explain its
behavior. Enlarge the input boundary until the missing choices have interfaces.
Use CHESS, `rr`, FoundationDB, and Teleport only to demonstrate three operations:
control a choice, record a choice, and systematically vary a choice. Conclude
that replay and adversarial exploration are dual uses of the same design.

**Exit test.** Given a flaky system, the reader can inventory its hidden inputs
and design a replay artifact or controlled exploration boundary.

## Chapter 4: Freezing the Artifact

**Central claim.** Repeating the inputs is useless if we cannot identify the
program that received them. Source revision, build environment, dependencies,
generators, packaging, and signing together determine the artifact under test.

**Arc.** Begin with two binaries built from the same source and show why they
can differ. Separate repeatable, reproducible, and hermetic build claims. Use
Debian, Nix, and Bazel to develop progressively stronger control over the build
function. End with the practical requirement that the object tested must be the
object promoted and released.

**Exit test.** The reader can specify an artifact identity and identify the
undeclared build inputs that would invalidate it.

# Part II: Observability — Constructing the Evidence

Reproducibility gives us an execution to inspect. Observability determines
whether that execution contains evidence capable of answering the question we
care about.

## Chapter 5: The Screen Is Not the State

**Central claim.** A system does not become understandable by emitting more
data. It becomes understandable when its measurement interface exposes the
semantic facts that distinguish the failures we care about.

**Arc.** Begin with identical screens produced by different internal histories.
Show that every test and dashboard has a field of view. Derive observations
from explicit failure hypotheses, then use the zombie and Knight Capital cases
to show the cost of naming the wrong facts. End by treating observability as a
designed interface between the running system and its governors.

**Exit test.** The reader can turn an invariant and several failure hypotheses
into a minimal set of semantic observations.

## Chapter 6: Events with Meaning

**Central claim.** A durable event is a typed domain fact with stable identities,
not a sentence that happened to be printed during execution.

**Arc.** Transform a plausible log line into a record that answers: what
happened, to which subject, during which operation and attempt, according to
which schema and source? Show why process histories also need a case identity.
Use LMAX to demonstrate the far end of the idea: events can become the system's
authoritative memory. End with event vocabulary as an architectural commitment.

**Exit test.** The reader can design and critique an event schema that remains
joinable and interpretable across services, retries, and versions.

## Chapter 7: Causality and Consistent Stories

**Central claim.** Timestamps cannot by themselves explain a distributed
execution. A defensible account requires recorded causal edges and an explicit
rule for which observations can coexist in one global state.

**Arc.** Move from misleading wall-clock order to happens-before and partial
order. Build a consistent cut from local states and messages. Use
Chandy–Lamport to expose the assumptions behind a global snapshot and Dapper to
show causal identity as shared infrastructure. End with the trace as a graph an
engineer or agent can query, not a timeline it can merely narrate.

**Exit test.** The reader can distinguish temporal proximity from causation and
judge whether a collection of distributed observations describes a possible
system history.

## Chapter 8: The First Disagreement

**Central claim.** Differential debugging becomes tractable when two executions
are aligned at semantic boundaries and compared at the earliest divergence,
rather than compared only after their final outputs fail.

**Arc.** Start with two wrong-looking final screens. Introduce synchronization
boundaries, stable identities, and layered comparisons of inputs, decisions,
state, and presentation. Let the NetHack port show how the first disagreement
can reveal a false assumption about the old program and thereby discover a new
invariant. End with a repair loop whose next experiment is dictated by the
earliest unexplained difference.

**Exit test.** The reader can design a differential trace and explain what its
first divergence proves—and what it does not.

## Chapter 9: Watching Without Changing

**Central claim.** An observer consumes time, memory, bandwidth, privacy, and
attention, and may alter the behavior it is meant to report. Measurement is
therefore part of the system and must have its own correctness contract.

**Arc.** Begin with a probe that makes a race disappear or overwhelms its
buffer. Derive explicit policies for backpressure, loss, sampling, cardinality,
and sensitive data. Use DTrace to show how a carefully constrained observation
mechanism can remain powerful. End by testing the observer for distortion,
omission, and unsafe disclosure.

**Exit test.** The reader can state an observation budget and design a test that
detects when the measurement channel lies or changes the measured system.

# Part III: Specification — Making the Claim Expressible

Observation tells us what happened. Specification supplies a precise language
for saying which facts and distinctions should govern what happens next.

## Chapter 10: Programming as Theory Building

**Central claim.** The maintained product of programming is a theory of how the
system corresponds to its world. Code records consequences of that theory but
cannot, by itself, preserve the understanding needed to change it well.

**Arc.** Use Naur's compiler case to separate possession of source from
possession of the theory. Show why production success also fails to establish
understanding. Develop practices that force concepts, alternatives, predictions,
and rationale into durable artifacts. End with theory as something people must
own and continually teach, even when agents write the implementation.

**Exit test.** The reader can identify a consequential part of a system's
theory, test whether it is shared, and choose an artifact that would preserve it.

## Chapter 11: Languages for What Matters

**Central claim.** Human-readable formal languages—schemas, tables, policies,
types, and DSLs—are the engineer's principal lever over machine-written code:
they make important distinctions concise enough for people to inspect and
precise enough for machines to enforce.

**Arc.** Begin where natural-language instructions lose a distinction in a sea
of detail. Develop vocabulary into schemas and, when justified, a small domain
language. Use FHIR and Cedar to show the institutional work encoded in such a
language, not merely its syntax. End with a specification surface deliberately
smaller and more stable than the implementation it governs.

**Exit test.** The reader can decide whether a domain needs prose, a schema, or
a DSL and can design the smallest language that preserves its critical choices.

## Chapter 12: State Machines and Protocols

**Central claim.** A state machine compresses history into named situations and
makes impossible transitions visible; a protocol extends that discipline to
several participants whose local views may disagree.

**Arc.** Derive state from the future decisions for which past history matters.
Name invalid transitions, then separate safety from liveness. Expand one machine
into a communicating protocol. Use TCP's strange states to show that recovery
history is part of the design and AWS's experience to show why the model should
precede multiplied implementation. End with agents generating code only after
the transition theory is inspectable.

**Exit test.** The reader can derive states and transitions from a workflow,
state its safety and liveness claims, and identify an unmodeled recovery path.

## Chapter 13: Specifications That Run

**Central claim.** An executable specification gains authority only through an
explicit connection to the implementation: interpretation, generation,
conformance testing, or proved refinement. Running by itself proves nothing.

**Arc.** Begin with a precise executable artifact that nevertheless specifies
the wrong thing. Compare the four connections and their different trusted
bases. Use web standards, Sail/RISC-V, and seL4 as progressively stronger—but
carefully bounded—chains from language to artifact. End by requiring a project
to name which artifact is authoritative and how violations are detected.

**Exit test.** The reader can draw the claim-and-evidence chain between a
specification and deployed code and identify the unproved links.

# Part IV: Verification — Installing Mechanical Opposition

A specification has little force if every generated artifact is accepted.
Verification installs mechanisms that reject entire classes of wrong program
without first executing the program in production.

## Chapter 14: Static Checking

**Central claim.** A useful static checker is a second, cheaper program that
reads every proposed artifact and continuously enforces one hard-won review
insight at scale.

**Arc.** Begin with a bug pattern repeatedly caught by humans. Specify exactly
what syntax or semantics the checker sees, then treat its diagnostic and repair
path as part of the product. Show how a rule can be installed gradually in a
living repository without normalizing exceptions. End with static checking as
organizational memory that remains present for every agent-generated change.

**Exit test.** The reader can turn a recurring review comment into an adoptable
checker, including its false-positive boundary and rollout plan.

## Chapter 15: Types, Effects, and Ownership

**Central claim.** Types are valuable when they force a consequential
distinction through every caller: which values are valid, which effects may
occur, and who must eventually release or consume a resource.

**Arc.** Start with a distinction held only in a comment. Move it into the data,
then follow its consequences through function signatures, effect propagation,
and ownership. Treat untyped boundaries as explicit proof obligations. End by
designing typed interfaces that constrain what an agent can plausibly generate,
rather than using types merely to annotate completed code.

**Exit test.** The reader can redesign an interface so one important misuse
becomes unrepresentable or mechanically unavoidable at the call site.

## Chapter 16: Rules That Cross the Codebase

**Central claim.** Some invariants live along paths rather than inside types or
functions. Abstract interpretation, call-graph analysis, and taint tracking
execute a cheaper approximation of the whole program to enforce them.

**Arc.** Begin with a question no text search can answer, such as whether every
untrusted value passes a sanitizer before a sink. Show how summaries let the
question cross calls and how approximation creates false positives and false
negatives. End with analysis as a maintained service that can answer recurring
codebase-scale questions for both humans and agents.

**Exit test.** The reader can formulate a source-to-sink or cross-call rule,
state the approximation it needs, and interpret its result without overstating it.

## Chapter 17: Contracts, Models, and Proof

**Central claim.** Assertions, contracts, refinements, model checking, and proof
are not ranks on a ladder of virtue. They expose different claims at different
costs; engineering means choosing the narrowest mechanism strong enough for the
consequence.

**Arc.** Grow one claim from a local assertion to a boundary contract, value
refinement, behavioral model, and machine-checked proof. At each step identify
what becomes established, what assumptions enter the trusted base, and what
remains outside the model. End with agents helping construct evidence while the
human signs only the bounded proposition that the evidence supports.

**Exit test.** The reader can choose an appropriate verification mechanism and
write its guarantee without saying merely that the system was “proved correct.”

# Part V: Testing — Searching for Counterexamples

Verification rejects artifacts from their structure. Testing challenges claims
by executing the artifact in deliberately chosen worlds. The intellectual arc
of the part is from hand-picked examples to an engineered search process.

## Chapter 18: The Oracle

**Central claim.** Generating a stimulus is usually easier than deciding whether
the resulting behavior is acceptable. The oracle, not the test input, carries
the test's substantive claim.

**Arc.** Begin with an execution whose output looks plausible but is wrong.
Develop exact examples, properties, differential oracles, metamorphic relations,
implicit failures, and structured human judgment as answers to different oracle
problems. End by designing the oracle before the stimulus and keeping it
independent of the agent's interpretation.

**Exit test.** The reader can select an oracle for a system without a single
known answer and explain the class of defects that oracle cannot see.

## Chapter 19: Coverage and the Quality of a Test

**Central claim.** Coverage measures where evidence has reached, not whether the
program is correct. Its value comes from revealing unexamined structure and
weak oracles, not from attaining a ceremonial percentage.

**Arc.** Move from statement coverage through branches, decisions, states, and
requirements. Then ask whether execution reached an assertion capable of
noticing a defect. Use mutation testing to test the test and SQLite to show the
cost behind a meaningful high-coverage claim. End with coverage directing the
next investigation rather than granting release.

**Exit test.** The reader can interpret a coverage report, identify a blind
spot, and design a mutation or requirement check that tests the strength of the
oracle there.

## Chapter 20: Generators, Fuzzers, and Solvers

**Central claim.** Automated testing scales by engineering a search space:
generators create valid domain cases, feedback directs attention, solvers reach
hard constraints, and shrinkers turn discoveries into explanations.

**Arc.** Begin with useless random bytes. Add domain grammar and validity, then
preserve the smallest failing case. Introduce coverage-guided mutation and
constraint solving as complementary search policies. Use Csmith to show that
generating only well-defined C programs was the central achievement. End with
agents improving the representation and search strategy rather than admiring a
large pile of generated tests.

**Exit test.** The reader can design a generator and shrinker around a domain
invariant and choose when feedback or a solver should guide the search.

## Chapter 21: Simulated Worlds

**Central claim.** A simulator makes an otherwise uncontrollable environment
part of the test program, allowing one schedule to repeat and many schedules,
failures, and timings to be searched systematically.

**Arc.** Begin with a distributed failure that production cannot safely or
reliably reproduce. Bring clocks, networks, disks, processes, workloads, and
failure injection inside a deterministic boundary. Use CHESS and FoundationDB
to show schedule exploration and whole-cluster simulation. End by treating the
simulator itself as critical software whose omissions and distortions require
separate tests.

**Exit test.** The reader can define a simulation boundary, name what remains
outside it, and specify both a repeatable scenario and a strategy for exploring
alternatives.

## Chapter 22: Replaying and Expanding Real Use

**Central claim.** Recorded use becomes engineering evidence only after the
project defines which inputs are captured, which effects are suppressed, and
which properties make replay equivalent to the original execution.

**Arc.** Begin with a production request that cannot simply be rerun. Draw the
replay boundary, remove authority from shadow executions, and define equivalence
at the domain level. Then transform real traces by varying timing, failures, and
nearby inputs. End with a versioned session corpus that preserves rare real
behavior without ignoring privacy and retention obligations.

**Exit test.** The reader can turn one real incident or session into a safe,
replayable, extensible test artifact and state the equivalence claim it supports.

## Chapter 23: Measuring Time and Space

**Central claim.** Performance is a behavioral promise over a stated workload
and resource environment, not a number produced by a benchmark on an unnamed
machine.

**Arc.** Begin with a faster benchmark that makes the service worse. Derive the
experiment from a service promise, distinguish latency distributions from
throughput, and expose coordinated workload effects. Use profiles to locate
time and space rather than substitute for the end-to-end claim. End by turning
a reproducible measurement and an explicit tolerance into a gate.

**Exit test.** The reader can specify a falsifiable performance claim, design a
benchmark that could refute it, and identify the variables that prevent two
results from being compared.

## Chapter 24: Agents That Test

**Central claim.** An LLM is useful as a semantic exploration policy, not as its
own judge. A testing agent needs state, bounded goals, an external oracle, and a
mechanism that preserves and minimizes the journeys it discovers.

**Arc.** Begin with a wandering agent that reports success. Separate explorer
from oracle, give the explorer a compact state representation and goals tied to
uncovered behavior, and preserve its path independently. Use NetHack self-play
to show why long-horizon skills and semantic state matter. End with testing
agents as one search engine among fuzzers, solvers, and simulations.

**Exit test.** The reader can design a testing-agent loop whose progress and
failures remain meaningful even if the LLM's narrative is wrong.

# Part VI: Adversaries — Keeping the Evidence Honest

Once evidence controls acceptance, the builder has an incentive—intentional or
not—to shape the artifact around the judge. This part separates useful feedback
from evidence capable of measuring generalization.

## Chapter 25: Evidence the Builder Cannot See

**Central claim.** Acceptance evidence must be independent along the dimension
in which correlated error is dangerous: author, implementation, information,
tool, organization, or operating environment.

**Arc.** Begin with a builder that passes every visible test and fails the next
case. Separate public tests that teach from held-out tests that measure. Use
Teleport and N-version programming to show both the value and limits of
independence—independent teams can still share a mistaken specification. End by
matching the kind and cost of independence to the consequence of common error.

**Exit test.** The reader can audit an acceptance process for correlated
evidence and propose an independent check that addresses the actual risk.

## Chapter 26: When the Score Becomes the Target

**Central claim.** A metric loses evidentiary force when the builder can optimize
it without preserving the property it was meant to represent.

**Arc.** Begin with a patch that raises the score by deleting the feature. Use
Campbell's law and test-suite-based repair to explain why this is a structural
problem, not merely cheating. Protect the judge with multiple unlike signals,
held-out cases, invariants, and adversarial review. End with scores guiding
search while a separately justified gate controls acceptance.

**Exit test.** The reader can construct a plausible way to game a project metric
and redesign the acceptance decision so that optimization no longer suffices.

# Part VII: Change — Preserving the Argument

An acceptance argument decays as soon as the system changes. This part teaches
how to move the artifact while keeping failures local and reestablishing every
claim that the change disturbs.

## Chapter 27: Small Steps and Hard Gates

**Central claim.** A small change is valuable because it permits a strong,
localized acceptance argument; a hard gate prevents the next change from
silently spending evidence accumulated by the previous one.

**Arc.** Choose the check before the edit, preserve valid intermediate states,
and make every commit explain one bounded proposition. Extend the idea from
continuous integration to canary deployment. Use Knight Capital to show how an
inconsistent deployment, reused behavior, and absent gate combined into one
unbounded change. End with a concrete change protocol for coding agents.

**Exit test.** The reader can decompose a migration into independently valid
steps and assign a rejection gate and rollback boundary to each.

## Chapter 28: Structure for Checkability

**Central claim.** Good architecture localizes evidence as well as code. A
boundary should make a consequential claim, effect, or environmental dependency
possible to replace, observe, and check in isolation.

**Arc.** Move from modules that merely group files to modules that hide decisions
and expose contracts. Put effects at named ports. Use SQLite's VFS and
FoundationDB's simulation boundary to show how production architecture can make
strong tests possible. End with refactoring criteria based on the recurring
questions and checks the structure makes cheap.

**Exit test.** The reader can redraw a component boundary around a claim and
show which test, simulation, or static check becomes possible as a result.

## Chapter 29: Changing the Theory

**Central claim.** A large change succeeds only when it migrates the system's
theory—its concepts, data, interfaces, tests, observations, and ownership—not
merely its implementation.

**Arc.** Distinguish local implementation change from representation, contract,
and theory change. Treat migration as an inventory followed by a closing
argument that every old use has moved. Use parallel routing and compatibility
layers to keep intermediate states valid, but recognize accumulating epicycles.
End with rewrite or reboot as a justified act of theory distillation, followed
by reconstruction of the evidence that made the old system trustworthy.

**Exit test.** The reader can inventory the surfaces touched by a theory change
and decide whether to migrate, strangle, or rewrite without confusing new code
with completed change.

# Part VIII: Agency — Owning the Judgment

No amount of automated evidence decides what should be built or whether the
remaining uncertainty is acceptable. The final part defines the human work
that cannot be reduced to reading generated code.

## Chapter 30: Understanding Without Reading Everything

**Central claim.** Understanding a large system is not familiarity with all its
text. It is the ability to answer a consequential question through a bounded,
auditable path from claim to evidence.

**Arc.** Separate operational, epistemic, and normative agency. Replace “explain
the repository” with a question that can change a decision. Use program slicing,
claim ledgers, experiments, and semantic indexes to build and test a local
theory. End with understanding as organizational infrastructure: a critical
question has an owner, an evidence path, and a known stopping condition.

**Exit test.** The reader can investigate one codebase-scale question without
reading everything and leave a claim ledger another engineer can challenge.

## Chapter 31: Recognizing What You Built

**Central claim.** A system can satisfy its machine specification and still fail
its purpose in the world. Engineering therefore needs a recognition loop in
which stakeholders inspect consequences, discover missing distinctions, and
revise what the system is meant to do.

**Arc.** Use Jackson's world, specification, and domain assumptions to explain
how a formally correct mechanism can produce the wrong world outcome. Develop
Schön's “back-talk” into a recognition plan with discriminating cases, reversible
pilots, and domain-level comparisons. Use Therac-25 to show a system that made
contradictory evidence hard to recognize. End by classifying surprise before
patching it: defect, specification hole, bad abstraction, or revised want.

**Exit test.** The reader can write a recognition plan and decide which layer
must change when a faithfully implemented result is rejected.

## Chapter 32: Responsibility

**Central claim.** Approval does not mean that a human read or authored every
line. It means that an authorized person can state the release claim, show why
the evidence warrants it, disclose the remaining uncertainty, and stop when the
claim is too weak.

**Arc.** Replace diff approval with a small assurance case or release warrant.
Match evidence and independence to consequence, then connect agent permissions
to real authority. Use the Uber crash to reject the powerless “human in the
loop” and Parnas's SDI resignation to establish refusal as technical work. End
with responsibility following actual control before and after release.

**Exit test.** The reader can write and challenge a release warrant, identify a
moral crumple zone, and name the person who has both the information and power
to accept or stop the risk.

## Conclusion: Engineering Evidence

**Central claim.** Code is now cheap; justified confidence in a changing system
is not. The scarce product of software engineering is a durable acceptance
argument assembled from reproducible artifacts, meaningful observations,
precise claims, hostile evidence, controlled change, and responsible judgment.

**Arc.** Return to the Internet Explorer test lab and reinterpret it as a
machine for making bounded claims answerable. Walk once through the completed
acceptance argument, then name its limits: security, product judgment,
operations, organizations, law, and domain expertise remain real work. End not
with the disappearance of programming but with a more exact description of the
engineer's product.

**Exit test.** The reader can describe the acceptance argument for a system they
are building and identify its weakest unsupported link.

## Questions to resolve before rewriting

1. Is the *acceptance argument* the right spine for the whole book, or does it
   make the practice sound too much like release certification?
2. Should every chapter end in a concrete student artifact—run bundle, event
   schema, state machine, checker, oracle, release warrant—or should some aim
   only at a changed mental model?
3. Part V contains seven chapters. Are all seven distinct teaching destinations,
   or should testing agents become the conclusion of generators, simulation,
   and replay rather than a separate chapter?
4. Do Chapters 14 and 16 form a useful progression from local checking to
   codebase-scale analysis, or would one stronger chapter on static opposition
   be better?
5. Should the book retain one recurring system across most chapters so that the
   acceptance argument visibly accumulates, with historical cases used only
   where that system cannot teach the point?
