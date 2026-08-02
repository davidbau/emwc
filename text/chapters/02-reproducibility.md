# Chapter 2: Reproducibility

An LLM agent can make a program large before lunch.

When we write a small program by hand, we usually carry an informal model of
it in our heads. We know where it reads the clock and where execution depends
on an arrival order. We may not have written this down, but we remember where
the uncertain parts are. If the program behaves differently on Tuesday, we
have some idea where to look.

That intuition weakens as a system grows. Eventually no programmer knows every
source of variation that can affect an execution. A large organization can
reach this point over several years. With machine-written code, one person can
reach it in a day.

An agent writes more code than we can review and creates more interactions
than we can remember. A retry loop changes timing; an unordered traversal
changes execution order; a new dependency brings hidden state. Each change may
be reasonable. Together they create a system whose behavior cannot be
explained by reading the prompt that produced it.

One response is to treat the whole system statistically. Run it many times.
Measure how often it works. Generate another implementation. Keep the version
whose score is better. This can be a legitimate way to develop a statistical
model. It is a poor foundation for ordinary software.

Software engineering begins with *reproducibility*.

## Why an AI system still needs ordinary software

It is tempting to imagine that learned systems will replace ordinary
programs. Why implement all those rules when a model can learn what to do?

A neural network can generate an HTTP response, but ordinary software must
still authorize the request and commit the transaction.

A neural network in a car can recognize a pedestrian or predict another
driver's motion, but ordinary control mechanisms must enforce the limits on
steering, braking, and power.

A coding model can propose a shell command, but the agent harness must validate
the request, authorize it, confine its execution, and record the result.

The division between machine-learned and traditional software is not between
artificially intelligent and unintelligent code. It is a distinction between
two different types of promises.

A machine-learned system is a statistical model trained to achieve some level
of performance over a distribution:

\[
\mathbb{E}_{x \sim D}[\operatorname{score}(M,x)] \geq \alpha.
\]

This promise permits individual cases to vary or fail. We evaluate it by its
aggregate behavior under the distribution represented by \(D\).

An ordinary software mechanism promises to enforce a property for every
admitted operation:

\[
\forall x \in A,\quad I(\operatorname{run}(P,x)).
\]

The software might not fulfill this promise. The promise might be modest, with
a restricted \(A\) and a simple invariant \(I\). Nevertheless, the hallmark
of software engineering is organization around explicit rules: an
unauthorized request is rejected, a balance never falls below its permitted
limit, a parser never writes outside its buffer, and a change is accepted only
if it passes a well-defined gate.

Unlike a machine-learned system, ordinary software is built from mechanisms
that can extend worst-case guarantees: types, assertions, resource limits,
transactions, access controls, independent interlocks, and proofs. These
mechanisms let us compose local rules into systems whose complexity exceeds
what any one person can understand.

Most useful AI systems combine the two promises. A statistical component
handles judgments that tolerate uncertainty. A deterministic envelope
enforces rules the system cannot waive. The mistake is to use a statistical
claim where the surrounding system needs a rule.

Machine learning begins with variable examples and seeks predictable aggregate
performance. Software engineering begins with explicit invariants and composes
mechanisms that preserve them. Statistical questions return at the system
boundary, where variable workloads produce distributions of latency and
failure. They should not be our first refuge when we can no longer explain an
execution.

## Reproducibility comes before correctness

For this book, a program is **reproducible** when a declared artifact, input
trace, and execution environment produce the same relevant observable
behavior.

The artifact is more than the source files we meant to edit: it includes the
machinery and configuration that produce what runs. The input is a trace, not
necessarily one function argument; requests, deliveries, timers, and failures
arrive over time. The environment is declared because a different library,
locale, or processor can change the result. The observation is declared so
that two executions may count as equivalent when irrelevant details differ.

Scientific and metrological standards divide the words *repeatability*,
*replicability*, and *reproducibility* differently.[^nasem] This book uses one
software-specific definition: identify what must be held fixed before two runs
can serve as a comparison.

Reproducibility is not correctness. A program that returns the wrong answer
every time is perfectly reproducible. A deadlock that occurs on every run is
still a deadlock. The National Academies makes the same point about
computational research: an error in code can reproduce the same erroneous
result.[^nasem]

Reproducibility gives us a stable experiment.

Suppose an agent changes ten files and a test fails. The agent reads the
failure, forms a hypothesis, edits one file, and runs the test again. If the
second run passes, it will naturally attribute the changed outcome to its
edit. That conclusion is justified only if the experiment held the other
causes fixed. If the test depends on a race, a changing clock, a remote
service, or random data, the two results are not a comparison. They are two
samples from an uncontrolled process.

This failure is especially dangerous for agents because they can conduct
experiments so quickly. A human may stop after two contradictory results and
investigate the test. An agent can rerun the command, add a delay, and make
another compensating edit before anyone notices the contradiction. Soon the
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
by hand: generate, score, keep the candidate that happened to look better. It
lacks even the discipline of actual machine learning: a declared distribution
and an independent evaluation.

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

Treat \(n\) as an input rather than as magic. It contains the choices made by
clocks, random sources, schedulers, message delivery, failures, and allocation.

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
the identity function and every output byte must match. Sometimes two traces
are equivalent despite differences outside the property being studied.
Reproducibility is always relative to this observation boundary.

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
systemic failure across software, interface design, hardware protection, and
institutional response—not a single spectacular typo.[^therac]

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

A rare or destructive event cannot always be safely reenacted. But inability
to reproduce a failure is evidence about the investigation, not evidence that
the failure was impossible.

Reproducibility cannot carry the burden alone. A repeatable overdose would
still be an overdose. Independent interlocks could have constrained the
consequence; better observability and incident records could have connected
the machine's state to reports across sites. Reproducibility supports those
methods. It does not replace them.

## Evidence that can accumulate

A failure that repeats can become a test. A test with stable behavior can
become a gate. A gate can protect every later machine-written change. A
recorded trace can be reduced, compared, and studied by agents that never saw
the original failure.

Without reproducibility, engineering effort evaporates. An engineer spends a
day understanding a race, but the only durable artifact is a comment saying
“timing sensitive.” The next agent inserts a sleep, sees a pass, and moves on.
The organization has paid for the insight and failed to keep it.

With reproducibility, one investigation can change the system permanently.
Recorded inputs, a declared environment, and a comparator turn the insight
into an experiment. The prose explanation remains useful, but the experiment
does not depend on a future reader finding and believing it.

Reproducibility is also an organizational property. A named team must own the
replay system and keep it valid as the software changes. A team that treats
flaky checks as background noise will not gain reproducibility from a testing
library. A release process that permits reruns until green will convert a
deterministic-looking dashboard into statistical selection.

The mechanisms therefore need policy as well as code:

- A failed required check remains failed until its cause is accounted for.
- A retry is recorded as another result, not allowed to erase the first one.
- A useful counterexample leaves behind a durable replay where practical.
- The acceptance gate identifies the exact artifact and environment it judged.

An LLM does not need to generate the same patch twice. Insisting on identical
model output would discard much of what makes the model useful. The goal is to
make each candidate face a stable process.

Later chapters will ask whether the system observes the right facts and
enforces the right rules. Their answers cannot accumulate unless the evidence
stays put.

With hand-written code, a programmer can sometimes carry the boundary between
the reproducible and nonreproducible parts in memory. Machine-written code
removes that luxury. From the first day, the system may already be too large
for intuition to serve as its control plane.

The next chapter turns uncontrolled variation into declared input. It
preserves a trace and makes the same failure happen twice.

Only then do we ask the machine to fix it.

## Source notes

[^nasem]: National Academies of Sciences, Engineering, and Medicine, [*Reproducibility and Replicability in Science*](https://doi.org/10.17226/25303), 2019, especially the summary definitions and recommendations on computational artifacts and environments. NIST measurement terminology uses a different repeatability/reproducibility distinction; see [NIST Technical Note 1297, Appendix D1](https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-d1-terminology).

[^lamport]: Leslie Lamport, [“A High-Level View of TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html), and [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html). Lamport describes programs and concurrent systems as state machines with initial conditions and next-state relations.

[^therac]: Nancy G. Leveson and Clark S. Turner, [“An Investigation of the Therac-25 Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf), *Computer* 26(7), 1993. The paper documents the accidents, responses, timing-sensitive software faults, safety assumptions, and eventual reproduction of the Tyler failure.
