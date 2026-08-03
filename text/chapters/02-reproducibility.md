# Chapter 2: Reproducibility

An LLM agent can make a program large before lunch.

In a small hand-written program, we may remember where it reads the clock or
depends on arrival order. That informal model fails as the system grows. A
large organization reaches this point over years; an agent can add the retry
loops, unordered traversals, and dependencies in a day.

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

Rerunning until green is a statistical selection procedure. If a broken change
has probability \(p\) of passing a flaky check, then after \(k\) tries the
probability of seeing at least one passing run is

\[
1-(1-p)^k.
\]

The evaluation was sampled until it gave a favorable answer. Fast agents make
this easy: rerun, add a delay, and make another compensating edit before anyone
accounts for the contradiction.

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

The machine produced therapeutic electrons in two physically different ways.
For electron treatment it spread a relatively low-current beam with scanning
magnets. For X-ray treatment it aimed a high-current electron beam at a
tungsten target and placed a flattening filter in the beam. Firing the
high-current beam with the turntable in the electron position concentrated an
enormous dose at the patient. Earlier Therac models retained hardware circuits
that prevented this combination. Therac-25 relied mainly on software.

In March 1986 an experienced operator in Tyler, Texas, entered `X` for X-ray,
noticed that the prescription called for electrons, moved the cursor back, and
changed `X` to `E`. She completed the edit quickly, saw `beam ready`, and
turned the beam on. Two concurrent tasks then disagreed. The keyboard task had
updated the displayed mode and the low byte used to position the turntable,
but the treatment task had already copied the old X-ray parameters and missed
the edit while spending about eight seconds setting bending magnets. The
screen described electron treatment while the control table still commanded
the high-current X-ray beam.[^therac-race]

The console reported `Malfunction 54`, displayed an apparent underdose, and
classified the event as a treatment pause. The manual did not explain the
code. The operator followed normal practice and pressed `P` to proceed,
delivering a second pulse. The manufacturer could not reproduce the failure
and said an overdose was impossible. Three weeks later the same editing
sequence preceded another fatal overdose.

Fritz Hager, the hospital physicist, asked the operator to reconstruct exactly
what she had typed. He initially could not type fast enough. With practice he
could produce `Malfunction 54` at will, measured more than 4,000 rads before
his instrument saturated, and told the manufacturer that speed was the missing
condition. AECL then reproduced the fault and measured about 25,000 rads at the
field center. A prescribed treatment had been 180 rads.[^therac]

A rare or destructive event cannot always be safely reenacted. But inability
to reproduce a failure is evidence about the investigation, not evidence that
the failure was impossible.

Reproducibility cannot carry the burden alone. A repeatable overdose would
still be an overdose. Independent interlocks could have constrained the
consequence; better observability and incident records could have connected
the machine's state to reports across sites. Reproducibility supports those
methods. It does not replace them.

## Evidence that can accumulate

A repeating failure can become a test and then a gate. Without that artifact,
an engineer may spend a day understanding a race and leave only a comment
saying “timing sensitive”; the next agent inserts a sleep and discards the
insight. Recorded inputs, an environment, and a comparator preserve it as an
experiment.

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

The LLM need not generate the same patch twice. Each candidate must face the
same process. The next chapter turns uncontrolled variation into declared
input so the same failure can happen twice.

## Source notes

[^nasem]: National Academies of Sciences, Engineering, and Medicine, [*Reproducibility and Replicability in Science*](https://doi.org/10.17226/25303), 2019, especially the summary definitions and recommendations on computational artifacts and environments. NIST measurement terminology uses a different repeatability/reproducibility distinction; see [NIST Technical Note 1297, Appendix D1](https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-d1-terminology).

[^lamport]: Leslie Lamport, [“A High-Level View of TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html), and [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html). Lamport describes programs and concurrent systems as state machines with initial conditions and next-state relations.

[^therac]: Nancy G. Leveson and Clark S. Turner, [“An Investigation of the Therac-25 Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf), *Computer* 26(7), 1993. The paper documents the accidents, responses, timing-sensitive software faults, safety assumptions, and eventual reproduction of the Tyler failure.

[^therac-race]: Leveson and Turner reconstruct the shared `MEOS`, data-entry,
    and magnet-setting state from AECL's report to the FDA. The Therac-20
    contained related software, but its independent hardware interlocks tripped
    breakers instead of permitting the beam. Fritz Hager later gave a
    [first-hand retrospective](https://doi.org/10.1118/1.3469475) on the Tyler
    investigation.
