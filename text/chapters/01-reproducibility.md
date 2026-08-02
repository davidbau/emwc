# Reproducibility: Making the Ground Stay Put

An LLM agent can make a program large before lunch.

When we write a small program by hand, we usually carry an informal model of
it in our heads. We know that one function reads the clock, another samples a
random number, and a third depends on which network reply arrives first. We may
not have written any of this down, but we remember where the uncertain parts
are. If the program behaves differently on Tuesday, we have some idea where to
look.

That intuition weakens as a system grows. Eventually no programmer knows all
the clocks, random generators, background processes, caches, external
services, and unspecified orderings that can affect an execution. A large
organization can reach this point over several years. With machine-written
code, one person can reach it in a day.

The problem is not merely that an agent can write more code than we can review.
It can create more interactions than we can remember. The agent may introduce
a retry loop, a background task, a timestamp, an unordered traversal, a second
random-number generator, or a dependency with its own hidden state. Each
change is reasonable in isolation. Together they create a system whose
behavior cannot be explained by reading the prompt that produced it.

One response is to treat the whole system statistically. Run it many times.
Measure how often it works. Change something. Keep the version whose score is
better. This can be a legitimate way to develop a statistical model. It is a
poor foundation for ordinary software.

Software engineering begins by making an execution repeat. Only then can a
comparison tell us anything.

The agent is allowed to be unpredictable. The artifact is not.

## Why an AI system still needs ordinary software

It is tempting to imagine that learned systems will replace ordinary
programs. Why implement all those rules when a model can learn what to do?

A model could generate the text of an HTTP response, but we would not normally
ask it to notice every incoming packet, enforce every authorization rule,
maintain every transaction, account for every byte, and decide whether a
process may access a credential. A model in a car may recognize a pedestrian
or predict another driver's motion. We still want ordinary mechanisms to
enforce limits on steering, braking, power, and access to safety-critical
controls. A coding model can propose a shell command. The agent harness decides
whether that command exists, whether its arguments are valid, whether the user
authorized it, where it may run, and what evidence must be captured afterward.

The division is not between intelligent and unintelligent code. Nor is it
between neural networks, which are supposedly random, and programs, which are
supposedly deterministic. Neural-network inference can be deterministic.
Ordinary programs can contain random choices, races, approximate calculations,
and unpredictable inputs.

The useful distinction is between two kinds of claims.

A statistical model is commonly selected using a claim about performance over
a distribution:

\[
\mathbb{E}_{x \sim D}[\operatorname{score}(M,x)] \geq \alpha.
\]

The claim permits individual cases to vary or fail. What matters is aggregate
behavior under the distribution represented by \(D\).

An ordinary software mechanism is where we try to enforce a property for every
admitted operation:

\[
\forall x \in A,\quad I(\operatorname{run}(P,x)).
\]

The set \(A\) might be restricted. The property \(I\) might be modest. Tests
do not prove that the formula is true. Nevertheless, the program is organized
around an explicit rule: an unauthorized request is rejected; a balance never
falls below its permitted limit; a parser never writes outside its buffer; an
accepted change passes a fixed gate.

Ordinary software does not supply worst-case guarantees automatically. It
gives us mechanisms with which to construct them: types, assertions, resource
limits, transactions, access controls, independent interlocks, and, in some
systems, proofs. Statistical measurement tells us how often bad cases appeared
in a sample. An enforced invariant can make a class of bad cases impossible or
contain their consequences when they occur.

Most useful AI systems are hybrids of the two. A statistical component can
recognize, estimate, rank, generate, or propose. A deterministic envelope can
record, authorize, limit, commit, and reject. The mistake is to use a
statistical claim where the surrounding system needs a rule.

There is a useful duality here. Machine learning begins with variable examples
and tries to produce predictable aggregate performance. Software engineering
begins with predictable transitions and composes them into systems far more
complex than any one person can understand. At the outer edge we still ask
statistical questions about workloads, latency, component failure, and user
behavior. But statistical behavior should not be our first refuge when we have
lost the ability to explain an execution.

## Reproducibility comes before correctness

For this book, a program is **reproducible** when a declared artifact, input
trace, and execution environment produce the same relevant observable
behavior.

Every word in that definition matters.

The artifact includes more than the source files we meant to edit. The
compiler, generated code, build rules, dependency versions, configuration, and
sometimes the hardware are part of what runs. The input is a trace, not
necessarily one function argument: requests arrive over time, users press
keys, packets are delivered, timers fire, disks fail, and processes restart.
The environment must be declared because a different library or locale can
change the result. Finally, “relevant observable behavior” allows us to decide
that two executions are equivalent even if some unimportant details differ.

The terminology is not universal. The National Academies uses
*reproducibility* for obtaining consistent computational results with the same
data, code, methods, and conditions, and *replicability* for a new study that
collects new data to answer the same scientific question.[^nasem] Metrology
standards often use *repeatability* for agreement under the same measurement
conditions and *reproducibility* for agreement under changed conditions. This
book declares a software-specific meaning because the engineering problem is
the same whichever label wins: identify what must be held fixed before two
runs can serve as a comparison.

Reproducibility is not correctness. A program that returns the wrong answer
every time is perfectly reproducible. A deadlock that occurs on every run is
still a deadlock. The National Academies makes the same point about
computational research: an error in code can reproduce the same erroneous
result.[^nasem]

Reproducibility gives us something more basic than correctness. It gives us a
stable experiment.

Suppose an agent changes ten files and a test fails. The agent reads the
failure, forms a hypothesis, edits one file, and runs the test again. If the
second run passes, it will naturally attribute the changed outcome to its
edit. That conclusion is justified only if the experiment held the other
causes fixed. If the test depends on a race, a changing clock, a remote
service, or random data, the two results are not a comparison. They are two
samples from an uncontrolled process.

This failure is especially dangerous for agents because they can conduct
experiments so quickly. A human may stop after two contradictory results and
investigate the test. An agent can run the command again, add a delay, broaden
a tolerance, catch an exception, or make another compensating edit. Soon the
visible test passes and nobody knows which change mattered.

Rerunning until green is a statistical selection procedure. If a broken change
has probability \(p\) of passing a flaky check, then after \(k\) tries the
probability of seeing at least one passing run is

\[
1-(1-p)^k.
\]

The code did not become more correct because the producer was patient. The
evaluation was sampled until it gave a favorable answer.

When this becomes the normal development loop, we are doing machine learning
by hand: generate, score, keep the candidate that happened to look better. The
process has no gradient, no carefully defined distribution, and usually no
held-out evaluation. It is the worst of both disciplines.

## An execution has more inputs than its function signature

A deterministic Turing machine is a clean mathematical example of
reproducibility, but it is not the most useful model for a real system. A
state-transition system makes the hidden choices easier to see.[^lamport]

Write an execution as

\[
\tau = \operatorname{run}(P,x,n,e),
\]

where:

- \(P\) is the program artifact;
- \(x\) is the input we normally acknowledge;
- \(n\) is the sequence of choices we normally call nondeterminism;
- \(e\) is the build and execution environment;
- \(\tau\) is the resulting execution trace.

The crucial move is to stop treating \(n\) as magic. It is another input. It
can include the value returned by the clock, the next random number, the thread
chosen by the scheduler, the order in which messages arrive, the point at
which a disk fails, or the address selected by a memory allocator.

Consider a camera. We expect two photographs of the same scene to contain
slightly different pixels. This does not show that the image-processing
program is nondeterministic. It shows that “take another photograph” did not
preserve the input. If we record the original pixels and feed them into the
program again, we can ask a reproducible question about the software.

The same reframing works for timing. A service running in the real world sees
unpredictable delays. A testable service can obtain time and delivery events
through an interface. A test then supplies the exact sequence of times and
deliveries. We have not claimed that deployment will be predictable. We have
made one execution repeatable enough to study.

Finally, define the observation

\[
o = \pi(\tau).
\]

The projection \(\pi\) selects the facts we care to compare. Sometimes it is
the identity function and we require every output byte to match. Sometimes two
traces are equivalent even though their timestamps, process identifiers, log
interleavings, or internal memory addresses differ. Reproducibility is always
relative to this observation boundary.

This model gives us three jobs:

1. **Capture:** identify and record the choices in \(n\) and the relevant facts
   in \(e\).
2. **Control:** arrange for a later execution to consume the recorded choices.
3. **Compare:** define \(\pi\), the view in which two executions should agree.

These jobs are the practical content of reproducibility.

```mermaid
flowchart LR
  W[Variable world<br/>time · schedules · randomness · failures · tools]
  C[Capture and control]
  I[Declared execution inputs<br/>x · n · e]
  P[Program artifact P]
  T[Execution trace τ]
  V[Observable view π of τ]
  E[Comparable evidence]

  W --> C --> I --> P --> T --> V --> E

  I -->|hold choices fixed| R[Replay one world<br/>diagnose a counterexample]
  I -->|vary choices deliberately| X[Explore many worlds<br/>check an invariant]
```

*Figure 1. Reproducibility does not require the world to stop varying. It
requires the relevant variation to cross a boundary where it can be named and
controlled. The same boundary supports both exact replay and deliberate
exploration.*

## When a failure would not repeat

Between 1985 and 1987, the Therac-25 radiation therapy machine was involved in
six known massive overdoses. Nancy Leveson and Clark Turner documented a
systemic failure involving software races, weak error reporting, inadequate
safety analysis, removed hardware interlocks, poor incident communication, and
organizational overconfidence—not a single spectacular typo.[^therac]

Reproducibility played a disturbing role in the response. After an early
accident, the manufacturer could not reproduce the malfunction and suspected a
transient hardware failure. It made changes without having established the
cause. After a later overdose in Tyler, Texas, the machine displayed
“Malfunction 54,” but the documentation did not tell operators what that meant.
The manufacturer again could not reproduce the behavior.

The hospital physicist and an experienced operator kept investigating. They
eventually found that editing treatment data with a particular rapid sequence
of keystrokes could reproduce the error. The speed mattered: the bug involved
concurrent tasks and a narrow timing window. Once they had a repeatable input
sequence, the failure could be connected to the program's state and corrected.

The lesson is not that every rare report can be made to repeat. Some evidence
is incomplete, equipment may be unavailable, and a destructive event should
not be reenacted on a live system. The lesson is that inability to reproduce a
failure is evidence about the investigation, not evidence that the failure was
impossible.

The case also shows why reproducibility cannot carry the burden alone. A
repeatable overdose would still be an overdose. Independent interlocks could
have constrained the consequence even before the software fault was
understood. Better observability could have made the internal state and error
meaning visible. Better incident records could have connected reports across
sites. Reproducibility is the ground under those methods, not a substitute for
them.

## Evidence that can accumulate

A failure that repeats can become a test. A test with stable behavior can
become a gate. A gate can protect every later machine-written change. A
recorded trace can be reduced, compared, and studied by agents that never saw
the original failure.

Without reproducibility, engineering effort evaporates. An engineer spends a
day understanding a race, but the only durable artifact is a comment saying
“timing sensitive.” The next agent inserts a sleep, sees a pass, and moves on.
The organization has paid for the insight and failed to keep it.

With reproducibility, one investigation can change the system permanently. A
seed, input trace, controlled schedule, environment description, and comparator
turn the insight into an experiment. The prose explanation remains useful, but
the experiment does not depend on a future reader finding and believing it.

This is also an organizational property. Somebody must own the replay system,
pay its storage and runtime costs, decide how long artifacts remain valid, and
repair it when dependencies or environments change. A team that treats flaky
checks as background noise will not gain reproducibility from a testing
library. A release process that permits reruns until green will convert a
deterministic-looking dashboard into statistical selection.

The mechanisms therefore need policy as well as code:

- A failed required check remains failed until its cause is accounted for.
- A retry is recorded as another result, not allowed to erase the first one.
- A newly discovered nondeterministic input becomes infrastructure work.
- Every useful counterexample leaves behind a durable replay where practical.
- The acceptance gate identifies the exact artifact and environment it judged.

An LLM does not need to generate the same patch twice. Insisting on identical
model output would discard much of what makes the model useful. The goal is to
make each candidate face a stable process.

That distinction determines the order of this book. Reproducibility does not
prove that an input set is complete, an invariant is correct, a comparator
observes the right facts, or a simulation resembles deployment. Those are the
subjects of later chapters. But none of those questions can improve the system
unless their evidence stays put.

Machine learning starts with a distribution of cases and tries to obtain
predictable performance in the aggregate. Software engineering starts by
making individual transitions repeatable and explicit, then composes them
until a large system behaves predictably enough to depend on. Both disciplines
eventually meet uncertainty. They approach it from opposite directions.

With hand-written code, a programmer can sometimes carry the boundary between
the reproducible and nonreproducible parts in memory. Machine-written code
removes that luxury. From the first day, the system may already be too large
for intuition to serve as its control plane.

So we begin by making the ground stay put. In the next chapter, we will turn
clocks, schedules, randomness, failures, and external services into declared
inputs. We will preserve the trace and make the same failure happen twice.

Only then do we ask the machine to fix it.

## Source notes

[^nasem]: National Academies of Sciences, Engineering, and Medicine, [*Reproducibility and Replicability in Science*](https://doi.org/10.17226/25303), 2019, especially the summary definitions and recommendations on computational artifacts and environments. NIST measurement terminology uses a different repeatability/reproducibility distinction; see [NIST Technical Note 1297, Appendix D1](https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-d1-terminology).

[^lamport]: Leslie Lamport, [“A High-Level View of TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html), and [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html). Lamport describes programs and concurrent systems as state machines with initial conditions and next-state relations.

[^therac]: Nancy G. Leveson and Clark S. Turner, [“An Investigation of the Therac-25 Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf), *Computer* 26(7), 1993. The paper documents the accidents, responses, timing-sensitive software faults, safety assumptions, and eventual reproduction of the Tyler failure.
