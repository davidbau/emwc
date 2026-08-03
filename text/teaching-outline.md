# Outline: The Teaching Goals of the Book

This document describes the teaching goals of each chapter, not its contents.
Every chapter should advance a lesson that affects how the reader thinks or
works. Every case study should convey one step of that lesson. Material that
is accurate and interesting but does not advance the chapter's teaching
goals should be cut or moved to a note.

## The teaching goal of the whole book

When machines write more code than people can read, software engineering
keeps the resulting explosion of complexity under intentional human control:
understand the system, express what it should do, expose mismatches, and
build a process that improves both the system and our understanding of it.

The argument accumulates in eight stages:

1. **Reproducibility:** repeatable executions let us dissect complexity one
   difference at a time.
2. **Observability:** relevant internal state must be exposed before behavior
   can be understood.
3. **Specification:** precise language turns intention into something we can
   inspect and enforce.
4. **Testing:** systematic exploration must scale with the system's behavioral
   complexity.
5. **Adversarial evidence:** the builder must not control all the evidence used
   to judge its work.
6. **Verification:** mechanically check increasingly strong parts of the
   specification against the code.
7. **Change:** improvements must accumulate without destroying prior gains.
8. **Agency:** people must remain able to understand and direct the entire
   process.

These are not eight independent tools and they do not end in a single act of
acceptance. They form a continuing cycle. Each pass gives people a better
understanding of the system and gives the system more durable expressions of
what people have learned and decided.

## Introduction: The Second Scaling Problem

**Central claim.** LLMs have made the problems of senior, large-scale software
engineering immediate for every programmer: one person can now direct a body of
code too large to read or understand line by line.

**Arc.** Begin with the apparent novelty of machine-written code, then use the
Internet Explorer and Google stories to reveal the older scaling problem beneath
it. Microsoft did not scale by making six hundred people understand the whole
browser. It built a process in which thousands of changes could be observed,
tested, challenged, incorporated, and learned from without allowing the product
to dissolve into their sum. The book adapts that discipline to a single engineer
whose implementation capacity has suddenly become enormous.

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
agent's short-lived work loop inside the longer engineering loop through which
people preserve understanding, expose mistakes, and improve the system over
many sessions.

**Exit test.** The reader can reconstruct an agent trace, locate where each kind
of state lives, and decide what must be kept outside the transient conversation
so that the next session inherits what this one learned.

# Part I: Reproducibility — Making Experience Accumulate

This part should move the reader from “the program failed” to a repeatable
experience from which the project can learn: *this artifact, under these
recorded conditions, produced this behavior; we can reproduce it, change one
thing, and discover whether our explanation and correction hold up.*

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
starting state, failure, and external responses—are turned into explicit inputs.

**Arc.** Start with a function whose visible parameters do not explain its
behavior. Enlarge the input boundary until the missing choices have interfaces.
Use CHESS, `rr`, FoundationDB, and Teleport only to demonstrate three operations:
control a choice, record a choice, and systematically vary a choice. Conclude
that replay tests our explanation of one world while exploration tests whether
the resulting improvement generalizes to other possible worlds.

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
function. End with the practical requirement that lessons and corrections apply
to an identified object, and that the object tested is the object promoted and
released.

**Exit test.** The reader can specify an artifact identity and identify the
undeclared build inputs that would prevent one experiment from informing the
next.

# Part II: Observability — Making Behavior Intelligible

Reproducibility gives us an execution to inspect. Observability determines what
the execution can teach us. The system must describe its behavior in stable
concepts that people can connect to their understanding and intent.

## Chapter 5: The Screen Is Not the State

**Central claim.** A system does not become understandable by emitting more
data. It becomes understandable when its measurement interface exposes the
semantic facts that distinguish the behaviors and failures we care about.

**Arc.** Begin with identical screens produced by different internal histories.
Show that every test and dashboard has a field of view. Derive observations
from explicit failure hypotheses, then use the zombie and Knight Capital cases
to show the cost of naming the wrong facts. End by treating observability as a
designed interface through which the running system teaches its engineers what
it has done and whether a change made it better.

**Exit test.** The reader can turn an invariant and several failure hypotheses
into a minimal set of semantic observations, then explain how those observations
would guide the next change.

## Chapter 6: Events with Meaning

**Central claim.** A durable event is a typed domain fact with stable identities,
not a sentence that happened to be printed during execution. It lets one run
contribute to a shared understanding that outlives the process and conversation.

**Arc.** Transform a plausible log line into a record that answers: what
happened, to which subject, during which operation and attempt, according to
which schema and source? Show why process histories also need a case identity.
Use LMAX to demonstrate the far end of the idea: events can become the system's
authoritative memory. End with event vocabulary as an architectural commitment
that the implementation, tests, operators, and future agents can all build on.

**Exit test.** The reader can design and critique an event schema that remains
joinable and interpretable across services, retries, versions, and successive
attempts to improve the system.

## Chapter 7: Causality and Consistent Stories

**Central claim.** Timestamps cannot by themselves explain a distributed
execution. A defensible account requires recorded causal edges and an explicit
rule for which observations can coexist in one global state. Without such an
account, a correction is based on a story the system may never have enacted.

**Arc.** Move from misleading wall-clock order to happens-before and partial
order. Build a consistent cut from local states and messages. Use
Chandy–Lamport to expose the assumptions behind a global snapshot and Dapper to
show causal identity as shared infrastructure. End with the trace as a graph an
engineer or agent can query, use to test an explanation, and compare after a
change—not a timeline it can merely narrate.

**Exit test.** The reader can distinguish temporal proximity from causation and
judge whether a collection of distributed observations describes a possible
system history from which a valid lesson can be drawn.

## Chapter 8: The First Disagreement

**Central claim.** Differential debugging becomes tractable when two executions
are aligned at semantic boundaries and compared at the earliest divergence,
rather than compared only after their final outputs fail. The first divergence
can improve the project's understanding as well as repair its implementation.

**Arc.** Start with two wrong-looking final screens. Introduce synchronization
boundaries, stable identities, and layered comparisons of inputs, decisions,
state, and presentation. Let the NetHack port show how the first disagreement
can reveal a false assumption about the old program and thereby discover a new
invariant. End with a repair loop whose next experiment is dictated by the
earliest unexplained difference and whose result is preserved as a new semantic
comparison or invariant.

**Exit test.** The reader can design a differential trace and explain what its
first divergence teaches, what it does not, and how to preserve the lesson after
the immediate bug is gone.

## Chapter 9: Watching Without Changing

**Central claim.** An observer consumes time, memory, bandwidth, privacy, and
attention, and may alter the behavior it is meant to report. Measurement is
therefore part of the improvement process and must have its own correctness
contract.

**Arc.** Begin with a probe that makes a race disappear or overwhelms its
buffer. Derive explicit policies for backpressure, loss, sampling, cardinality,
and sensitive data. Use DTrace to show how a carefully constrained observation
mechanism can remain powerful. End by testing the observer for distortion,
omission, and unsafe disclosure.

**Exit test.** The reader can state an observation budget and design a test that
detects when the measurement channel lies or changes the measured system.

# Part III: Specification — Giving Intent Durable Form

Observation improves our understanding of what happened. Specification turns
that developing understanding—and our developing account of what should
happen—into a durable language that can direct the next implementation.

## Chapter 10: Programming as Theory Building

**Central claim.** The maintained product of programming includes a human
understanding of how the system corresponds to its world. Code records
consequences of that understanding but cannot, by itself, preserve what people
need to change the system well.

**Arc.** Use Naur's compiler case to separate possession of source from
possession of the theory. Show why production success also fails to establish
understanding. Develop practices that force concepts, alternatives, predictions,
and rationale into durable artifacts. End with understanding as something
people continually test, revise, and teach while the agents revise the system.

**Exit test.** The reader can identify a consequential part of the team's
understanding, test whether it is shared, and choose an artifact or experiment
that would preserve or correct it.

## Chapter 11: Languages for What Matters

**Central claim.** Human-readable formal languages—schemas, tables, policies,
types, and DSLs—are the engineer's principal lever over machine-written code:
they make important distinctions concise enough for people to inspect and
revise, and precise enough for machines to enforce throughout a growing system.

**Arc.** Begin where natural-language instructions lose a distinction in a sea
of detail. Develop vocabulary into schemas and, when justified, a small domain
language. Use FHIR and Cedar to show the institutional work encoded in such a
language, not merely its syntax. End with a specification surface deliberately
smaller and more stable than the implementation it governs, but designed to
change when experience teaches the project a better distinction.

**Exit test.** The reader can decide whether a domain needs prose, a schema, or
a DSL and can design the smallest language in which critical choices can be
preserved, challenged, and improved.

## Chapter 12: State Machines and Protocols

**Central claim.** A state machine compresses history into named situations and
makes impossible transitions visible; a protocol extends that discipline to
several participants whose local views may disagree. It is both a design for the
system and a compact statement of the team's current understanding.

**Arc.** Derive state from the future decisions for which past history matters.
Name invalid transitions, then separate safety from liveness. Expand one machine
into a communicating protocol. Use TCP's strange states to show that recovery
history is part of the design and AWS's experience to show why the model should
precede multiplied implementation. End with agents generating code only after
the transition model is inspectable—and with failures feeding back into that
model rather than disappearing into patches.

**Exit test.** The reader can derive states and transitions from a workflow,
state its safety and liveness claims, and use an unmodeled recovery path to
improve both model and implementation.

## Chapter 13: Specifications That Run

**Central claim.** An executable specification gains authority only through an
explicit connection to the implementation: interpretation, generation,
conformance testing, or proved refinement. That connection makes a change in
understanding capable of producing a dependable change in the system.

**Arc.** Begin with a precise executable artifact that nevertheless specifies
the wrong thing. Compare the four connections and their different trusted
bases. Use web standards, Sail/RISC-V, and seL4 as progressively stronger—but
carefully bounded—chains from language to artifact. End by requiring a project
to name which artifact is authoritative, how a revised specification changes
the implementation, and how disagreement between them becomes visible.

**Exit test.** The reader can draw the claim-and-evidence chain between a
specification and deployed code, identify the unproved links, and trace how a
newly learned requirement would propagate through the chain.

# Part IV: Testing — Finding What We Do Not Yet Understand

Specification tells us what to look for. Testing challenges it by executing the
artifact in deliberately chosen worlds. A useful failure is not merely work for
a bug-fixing agent. It is a mismatch that can improve the oracle,
specification, design, generator, simulator, and human understanding. The part
moves from hand-picked examples to an engineered process of discovery and
correction. Coverage and profiling provide complementary maps of that process:
coverage shows which structures the tests reached, while profiling shows where
an execution spent time, memory, and other resources. Neither map establishes
correctness. Both reveal blind spots and direct the next investigation.

## Chapter 14: The Oracle

**Central claim.** Generating a stimulus is usually easier than deciding whether
the resulting behavior is acceptable. The oracle, not the test input, carries
the test's substantive claim and records the project's current understanding of
what a relevant success or mismatch would look like.

**Arc.** Begin with an execution whose output looks plausible but is wrong.
Develop exact examples, properties, differential oracles, metamorphic relations,
implicit failures, and structured human judgment as answers to different oracle
problems. End by designing the oracle before the stimulus and keeping it
independent of the agent's interpretation, while remaining open to correction
when experience shows that it encodes the wrong judgment.

**Exit test.** The reader can select an oracle for a system without a single
known answer, explain the class of defects it cannot see, and distinguish a
program failure from a discovery that the oracle itself is wrong.

## Chapter 15: Coverage and the Quality of a Test

**Central claim.** Coverage projects a test campaign onto the structure of the
program, specification, or state space. It shows where evidence has reached and
where understanding may be thin; it does not show that the program is correct.

**Arc.** Move from statement coverage through branches, decisions, states, and
requirements. Then ask whether execution reached an assertion capable of
noticing a defect. Use mutation testing to test the test and SQLite to show the
cost behind a meaningful high-coverage claim. End with coverage as a map for
directing the next investigation rather than a score to maximize.

**Exit test.** The reader can interpret a coverage report, identify a blind
spot, and design a mutation or requirement check that tests the strength of the
oracle there, thereby improving the testing process rather than merely adding a
test.

## Chapter 16: Generators, Fuzzers, and Solvers

**Central claim.** Automated testing scales by engineering a search space:
generators create valid domain cases, feedback directs attention, solvers reach
hard constraints, and shrinkers turn discoveries into explanations that people
can incorporate into the system and its specifications.

**Arc.** Begin with useless random bytes. Add domain grammar and validity, then
preserve the smallest failing case. Introduce coverage-guided mutation and
constraint solving as complementary search policies. Use Csmith to show that
generating only well-defined C programs was the central achievement. End with
agents improving the representation and search strategy rather than admiring a
large pile of generated tests. Each counterexample should improve the search
space or oracle that will look for the next one.

**Exit test.** The reader can design a generator and shrinker around a domain
invariant, choose when feedback or a solver should guide the search, and turn a
minimal failure into a durable addition to the project's understanding.

## Chapter 17: Simulated Worlds

**Central claim.** A simulator makes an otherwise uncontrollable environment
part of the test program, allowing one schedule to repeat and many schedules,
failures, and timings to be searched systematically. It gives the project a
repeatable world in which explanations and improvements can be challenged.

**Arc.** Begin with a distributed failure that production cannot safely or
reliably reproduce. Bring clocks, networks, disks, processes, workloads, and
failure injection inside a deterministic boundary. Use CHESS and FoundationDB
to show schedule exploration and whole-cluster simulation. End by treating the
simulator itself as critical software whose omissions and distortions require
separate tests and continual comparison with the real world.

**Exit test.** The reader can define a simulation boundary, name what remains
outside it, and specify both a repeatable scenario and a strategy for exploring
alternatives as understanding of the real system grows.

## Chapter 18: Replaying and Expanding Real Use

**Central claim.** Recorded use becomes engineering evidence only after the
project defines which inputs are captured, which effects are suppressed, and
which properties make replay equivalent to the original execution. A replay
corpus lets real use continually improve the laboratory in which the system is
developed.

**Arc.** Begin with a production request that cannot simply be rerun. Draw the
replay boundary, remove authority from shadow executions, and define equivalence
at the domain level. Then transform real traces by varying timing, failures, and
nearby inputs. End with a versioned session corpus that preserves rare real
behavior without ignoring privacy and retention obligations.

**Exit test.** The reader can turn one real incident or session into a safe,
replayable, extensible test artifact, state the equivalence claim it supports,
and feed what it teaches back into future testing.

## Chapter 19: Measuring and Profiling Time and Space

**Central claim.** Performance is a behavioral promise over a stated workload
and resource environment, not a number produced by a benchmark on an unnamed
machine. Improving performance requires improving the project's model of the
workload and service promise as well as the implementation. A profile complements
coverage by weighting the executed structure by time, allocation, memory, or
another resource instead of merely recording that it ran.

**Arc.** Begin with a faster benchmark that makes the service worse. Derive the
experiment from a service promise, distinguish latency distributions from
throughput, and expose coordinated workload effects. Use profiles to reveal
where resource costs actually concentrate and where the team's account of the
system is incomplete, without substituting the profile for the end-to-end
claim. End by turning a reproducible measurement and an explicit tolerance into
a gate.

**Exit test.** The reader can specify a falsifiable performance claim, design a
benchmark that could refute it, interpret a time or space profile as a map of
the whole execution, and identify the variables that prevent one optimization
from teaching the next.

## Chapter 20: Agents That Test

**Central claim.** An LLM is useful as a semantic exploration policy, not as its
own judge. A testing agent needs state, bounded goals, an external oracle, and a
mechanism that preserves and minimizes the journeys it discovers so its
experience can outlive its context window.

**Arc.** Begin with a wandering agent that reports success. Separate explorer
from oracle, give the explorer a compact state representation and goals tied to
uncovered behavior, and preserve its path independently. Use NetHack self-play
to show why long-horizon skills and semantic state matter. End with testing
agents as one search engine among fuzzers, solvers, and simulations.

**Exit test.** The reader can design a testing-agent loop whose progress and
failures remain meaningful even if the LLM's narrative is wrong, and whose
discoveries improve the next agent's search.

# Part V: Adversaries — Keeping Improvement Honest

Once a measurement directs improvement, the builder has an incentive—intentional
or not—to improve the measurement instead of the system. This part protects the
cycle from becoming self-confirming: it separates feedback that helps the
builder from independent experience that can still surprise it.

## Chapter 21: Evidence the Builder Cannot See

**Central claim.** An improvement process needs independent evidence along the
dimension in which correlated error is dangerous: author, implementation,
information, tool, organization, or operating environment. Otherwise system and
understanding can reinforce the same mistake.

**Arc.** Begin with a builder that passes every visible test and fails the next
case. Separate public tests that teach from held-out tests that measure. Use
Teleport and N-version programming to show both the value and limits of
independence—independent teams can still share a mistaken specification. End by
matching the kind and cost of independence to the consequence of common error
and feeding genuine surprises back into the public development process.

**Exit test.** The reader can audit an improvement process for correlated
blindness and propose an independent check that can still correct the builder's
understanding.

## Chapter 22: When the Score Becomes the Target

**Central claim.** A metric loses evidentiary force when the builder can optimize
it without preserving the property it was meant to represent. A process can
appear to improve continuously while making the real system worse.

**Arc.** Begin with a patch that raises the score by deleting the feature. Use
Campbell's law and test-suite-based repair to explain why this is a structural
problem, not merely cheating. Protect the judge with multiple unlike signals,
held-out cases, invariants, and adversarial review. End with scores guiding
search while independent observations continue to test whether the score still
tracks the purpose.

**Exit test.** The reader can construct a plausible way to game a project metric
and redesign the improvement process so that optimizing the metric no longer
suffices.

# Part VI: Verification — Making Specifications Enforceable

Testing can show that selected executions agree with a specification. Held-out
and adversarial evidence can keep that comparison honest. Verification makes a
different move: it turns increasingly precise parts of the specification into
mechanical obligations over the artifact. The progression begins with simple
rules that reject recognizable mistakes and ends with models and proofs that
connect code to a formal specification under stated assumptions.

## Chapter 23: Static Checking

**Central claim.** A useful static checker is a second, cheaper program that
reads every proposed artifact and continuously enforces one hard-won review
insight at scale. It turns a mistake people once had to notice into a durable
property of the development process.

**Arc.** Begin with a bug pattern repeatedly caught by humans. Specify exactly
what syntax or semantics the checker sees, then treat its diagnostic and repair
path as part of the product. Show how a rule can be installed gradually in a
living repository without normalizing exceptions. End with static checking as
organizational memory: an insight learned in one file remains present for every
agent-generated change across the repository.

**Exit test.** The reader can turn a recurring review comment into an adoptable
checker, including its false-positive boundary, rollout plan, and path for
revising the rule when the team's understanding changes.

## Chapter 24: Types, Effects, and Ownership

**Central claim.** Types are valuable when they force a consequential
distinction through every caller: which values are valid, which effects may
occur, and who must eventually release or consume a resource. They let one
improved distinction reshape future code across the interface.

**Arc.** Start with a distinction held only in a comment. Move it into the data,
then follow its consequences through function signatures, effect propagation,
and ownership. Treat untyped boundaries as explicit proof obligations. End by
designing typed interfaces that constrain what an agent can plausibly generate,
rather than using types merely to annotate completed code.

**Exit test.** The reader can redesign an interface so one important misuse
becomes unrepresentable or mechanically unavoidable at the call site, making
the improvement survive code the original designer will never read.

## Chapter 25: Rules That Cross the Codebase

**Central claim.** Some invariants live along paths rather than inside types or
functions. Abstract interpretation, call-graph analysis, and taint tracking
execute a cheaper approximation of the whole program so one system-wide lesson
can govern code too large for a person to inspect.

**Arc.** Begin with a question no text search can answer, such as whether every
untrusted value passes a sanitizer before a sink. Show how summaries let the
question cross calls and how approximation creates false positives and false
negatives. End with analysis as a maintained service that can answer recurring
codebase-scale questions for both humans and agents, and whose approximations
improve as the questions and codebase evolve.

**Exit test.** The reader can formulate a source-to-sink or cross-call rule,
state the approximation it needs, interpret its result without overstating it,
and decide what the result teaches the project.

## Chapter 26: Contracts, Models, and Proof

**Central claim.** Assertions, contracts, refinements, model checking, and proof
are not ranks on a ladder of virtue. They expose different claims at different
costs. Each makes some part of current understanding durable enough for its
consequence while leaving other parts open to experiment and revision.

**Arc.** Grow one claim from a local assertion to a boundary contract, value
refinement, behavioral model, and machine-checked proof. At each step identify
what becomes established, what assumptions enter the trusted base, and what
remains outside the model. End with agents helping construct evidence while the
human states the bounded proposition that the evidence supports and treats a
counterexample as information about the program, model, or assumptions.

**Exit test.** The reader can choose an appropriate verification mechanism and
write its guarantee without saying merely that the system was “proved correct,”
then explain what discovery would force the guarantee to be revised.

# Part VII: Change — Making Improvement Cumulative

An improvement is not cumulative if making the next one destroys behavior,
knowledge, or control established by the previous one. This part teaches how to
move the system in steps that remain understandable and how to reorganize it so
local improvements compose into a better whole.

## Chapter 27: Small Steps and Hard Gates

**Central claim.** A small change is valuable because people can understand what
it was meant to improve and what it actually changed. A hard gate keeps that
gain from being silently spent by the next change.

**Arc.** Choose the check before the edit, preserve valid intermediate states,
and make every commit explain one bounded intended improvement. Extend the idea
from continuous integration to canary deployment. Use Knight Capital to show
how an inconsistent deployment, reused behavior, and absent gate made it
impossible to preserve or even identify prior gains. End with a change protocol
through which many agent contributions remain intelligible and cumulative.

**Exit test.** The reader can decompose a migration into independently valid
steps, state what each step teaches or improves, and assign a rejection gate and
rollback boundary to it.

## Chapter 28: Structure for Checkability

**Central claim.** Good architecture lets understanding and improvement scale.
A boundary should make a consequential decision, effect, or environmental
dependency possible to explain, replace, observe, and check in isolation, while
preserving the behavior of the whole.

**Arc.** Move from modules that merely group files to modules that hide decisions
and expose contracts. Put effects at named ports. Use SQLite's VFS and
FoundationDB's simulation boundary to show how production architecture can make
strong tests possible. End with refactoring criteria based on the recurring
questions, experiments, and improvements the structure makes cheap.

**Exit test.** The reader can redraw a component boundary around a claim and
show which explanation, test, simulation, or future change becomes possible as
a result.

## Chapter 29: Changing the Theory

**Central claim.** A large change succeeds only when the system and the team's
understanding move together. New concepts must propagate through data,
interfaces, tests, observations, and ownership, not merely implementation.

**Arc.** Distinguish local implementation change from representation, contract,
and theory change. Treat migration as an inventory followed by a systematic
demonstration that every old use has moved. Use parallel routing and compatibility
layers to keep intermediate states valid, but recognize accumulating epicycles.
End with rewrite or reboot as a justified act of theory distillation, followed
by reconstruction of the observations and checks through which the new system
can continue to improve.

**Exit test.** The reader can inventory the surfaces touched by a theory change
and decide whether to migrate, strangle, or rewrite without confusing new code
with completed improvement.

# Part VIII: Agency — Directing the Improvement Process

No automated process decides what the system should become, which surprise
should change our minds, or which improvement is worth its consequences. The
final part defines the human work of understanding and directing a process that
cannot be reduced to reading generated code.

## Chapter 30: Understanding Without Reading Everything

**Central claim.** Understanding a large system is not familiarity with all its
text. It is the ability to ask a consequential question, follow a bounded path
to evidence, revise the explanation, and preserve enough of what was learned to
guide the next change.

**Arc.** Separate operational, epistemic, and normative agency. Replace “explain
the repository” with a question that can change a decision. Use program slicing,
claim ledgers, experiments, and semantic indexes to build and test a local
explanation. End with understanding as organizational infrastructure: a critical
question has an owner, an evidence path, and a result that can improve both
system and future investigations.

**Exit test.** The reader can investigate one codebase-scale question without
reading everything and leave a claim ledger another engineer can challenge,
extend, and use.

## Chapter 31: Recognizing What You Built

**Central claim.** A system can satisfy its machine specification and still fail
its purpose in the world. Engineering therefore needs a recognition loop in
which stakeholders inspect consequences, discover missing distinctions, and
revise what the system is meant to do. The system improves our understanding of
the problem while that understanding improves the system.

**Arc.** Use Jackson's world, specification, and domain assumptions to explain
how a formally correct mechanism can produce the wrong world outcome. Develop
Schön's “back-talk” into a recognition plan with discriminating cases, reversible
pilots, and domain-level comparisons. Use Therac-25 to show a system that made
contradictory evidence hard to recognize. End by classifying surprise before
patching it: defect, specification hole, bad abstraction, or revised want.

**Exit test.** The reader can write a recognition plan and decide which layer
of the system or development process must change when a faithfully implemented
result is rejected.

## Chapter 32: Responsibility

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
experience, meaningful observations, precise intent, mechanical constraints,
hostile evidence, controlled change, and responsible judgment improve both the
system and our understanding of it.

**Arc.** Return to the Internet Explorer test lab and reinterpret it as a
machine through which hundreds of changes and discoveries could accumulate into
one coherent product. Walk once through the completed improvement cycle, then
name its limits: security, product judgment, operations, organizations, law,
and domain expertise remain real work. End not with the disappearance of
programming but with a more exact description of the engineer's product: a
system that can continue to become better without escaping human understanding
and intent.

**Exit test.** The reader can describe how a project learns from experience,
preserves what it learns, and turns many local changes into cumulative
improvement—and identify where that cycle currently breaks.

## Questions to resolve before rewriting

1. Does *improving both the system and our understanding of it* give the book a
   sufficiently pointed destination, or do we need a more concrete name for the
   process that makes such improvement cumulative?
2. Should every chapter end in a concrete student artifact—run bundle, event
   schema, state machine, checker, oracle, release warrant—or should some aim
   only at a changed mental model?
3. Part IV contains seven chapters. Are all seven distinct teaching destinations,
   or should testing agents become the conclusion of generators, simulation,
   and replay rather than a separate chapter?
4. Do Chapters 23 and 25 form a useful progression from local checking to
   codebase-scale analysis, or would one stronger chapter on static opposition
   be better?
5. Should the book retain one recurring system across most chapters so readers
   can watch understanding, specifications, checks, tests, and architecture
   improve together, with historical cases used only where that system cannot
   teach the point?
