# Reproducibility: Turning Chance into Input

An LLM agent can make a program large before lunch.

When we write a small program by hand, we usually carry an informal model of
it in our heads. We know that one function reads the clock, another samples a
random number, and a third depends on which network reply arrives first. We may
not have written any of this down, but we remember where the uncertain parts
are. If the program behaves differently on Tuesday, we have some idea where to
look.

That intuition weakens as a system grows. Eventually no programmer knows all
the clocks, random generators, background processes, caches, external services,
and unspecified orderings that can affect an execution. A large organization
can reach this point over several years. With machine-written code, one person
can reach it in a day.

This changes the starting conditions of software engineering. The problem is
not merely that an agent can write more code than we can review. It can create
more interactions than we can remember. The agent may introduce a retry loop,
a background task, a timestamp, an unordered traversal, a second random-number
generator, or a dependency with its own hidden state. Each change is reasonable
in isolation. Together they create a system whose behavior cannot be explained
by reading the prompt that produced it.

One response is to treat the whole system statistically. Run it many times.
Measure how often it works. Change something. Keep the version whose score is
better. This can be a legitimate way to develop a statistical model. It is a
poor foundation for ordinary software.

Software engineering begins by making an execution repeat. Only then can a
comparison tell us anything.

The agent is allowed to be unpredictable. The artifact is not.

## Why an AI system still needs ordinary software

It is tempting to imagine that learned systems will replace ordinary programs.
Why implement all those rules when a model can learn what to do?

A model could generate the text of an HTTP response, but we would not normally
ask it to notice every incoming packet, enforce every authorization rule,
maintain every transaction, account for every byte, and decide whether a
process may access a credential. A model in a car may recognize a pedestrian
or predict another driver's motion. We still want ordinary mechanisms to
enforce limits on steering, braking, power, and access to safety-critical
controls. A coding model can propose a shell command. The agent harness decides
whether that command exists, whether its arguments are valid, whether the user
authorized it, where it may run, and what evidence must be captured afterward.

The division is not between intelligent code and unintelligent code. Nor is it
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

The claim permits individual cases to vary or fail. What matters is the
aggregate behavior under the distribution represented by \(D\).

An ordinary software mechanism is where we try to enforce a property for every
admitted operation:

\[
\forall x \in A,\quad I(\operatorname{run}(P,x)).
\]

The set \(A\) might be restricted. The property \(I\) might be modest. Tests do
not prove that the formula is true. Nevertheless, the program is organized
around an explicit rule: an unauthorized request is rejected; a balance never
falls below its permitted limit; a parser never writes outside its buffer; an
accepted change passes a fixed gate.

Ordinary software does not supply worst-case guarantees automatically. It
gives us mechanisms with which to construct them: types, assertions, resource
limits, transactions, access controls, independent interlocks, and, in some
systems, proofs. Statistical measurement tells us how often bad cases appeared
in the sample. An enforced invariant can make a class of bad cases impossible
or contain their consequences when they occur.

This is why ordinary software remains essential in an era of AI. It gives us a
place to put exact distinctions and hard boundaries. A statistical component
can recognize, estimate, rank, generate, or propose. A deterministic envelope
can record, authorize, limit, commit, and reject.

Most useful AI systems are hybrids of the two. The mistake is to use a
statistical claim where the surrounding system needs a rule.

There is a useful duality here. Machine learning begins with variable examples
and tries to produce predictable aggregate performance. Software engineering
begins with predictable transitions and composes them into systems far more
complex than any one person can understand. Only at the outer edge do we ask
statistical questions about workloads, latency, component failure, or user
behavior. In machine learning, statistical behavior is the starting point. In
software engineering, it should not be our first refuge when we have lost the
ability to explain an execution.

## Reproducibility comes before correctness

For this book, a program is **reproducible** when a declared artifact, input
trace, and execution environment produce the same relevant observable
behavior.

Every word in that definition matters.

The artifact includes more than the source files we meant to edit. The compiler,
generated code, build rules, dependency versions, configuration, and sometimes
the hardware are part of what runs. The input is a trace, not necessarily one
function argument: requests arrive over time, users press keys, packets are
delivered, timers fire, disks fail, and processes restart. The environment must
be declared because a different library or locale can change the result.
Finally, “relevant observable behavior” allows us to decide that two executions
are equivalent even if some unimportant details differ.

Reproducibility is not correctness. A program that returns the wrong answer
every time is perfectly reproducible. A deadlock that occurs on every run is
still a deadlock. Reproducibility gives us something more basic: a stable
experiment.

Suppose an agent changes ten files and a test fails. The agent reads the
failure, forms a hypothesis, edits one file, and runs the test again. If the
second run passes, the agent will naturally attribute the change in outcome to
its edit. But that conclusion is justified only if the experiment held the
other causes fixed. If the test depends on a race, a changing clock, a remote
service, or random data, the two test results are not a comparison. They are
two samples from an uncontrolled process.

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
chosen by the scheduler, the order in which messages arrive, the point at which
a disk fails, or the address selected by a memory allocator.

Consider a camera. We expect two photographs of the same scene to contain
slightly different pixels. This does not show that the image-processing program
is nondeterministic. It shows that “take another photograph” did not preserve
the input. If we record the original pixels and feed them into the program
again, we can ask a reproducible question about the software.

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
controlled. The same captured choices support both exact replay and deliberate
exploration.*

## The enemies of reproducibility

Andreas Zeller's *Why Programs Fail* treats reproducing a failure as the first
task of debugging. Its taxonomy includes data, user interaction,
communications, time, randomness, operating environments, schedules, physical
influences, and even the effects of the debugging tools themselves.[^zeller]
Modern systems add layers, but the list has not fundamentally changed.

### Inputs that were not recorded

Requests, files, sensor readings, keystrokes, environment variables, database
contents, feature flags, and responses from external services all affect an
execution. A log line saying “request failed” is not a replayable input. The
original payload, relevant state, configuration, and sequence of preceding
events may all be required.

### Time and scheduling

Programs read wall clocks, monotonic clocks, time zones, and calendars. They
set deadlines and sleep for intervals. Threads race to locks. Processes compete
for CPUs. Transactions commit in different orders. Messages that were sent in
one order may arrive in another.

At a lower level, parallel numerical code can combine partial results in
different orders. Floating-point addition is not associative, so a different
reduction tree can change the final bits. A GPU library may select an algorithm
based on a benchmark whose result varies with other activity on the machine.
PyTorch therefore warns that seeds alone do not ensure identical results across
platforms, releases, or CPU and GPU execution.[^pytorch]

### Randomness

Cryptography, randomized algorithms, games, fuzzers, simulations, and machine
learning deliberately consume randomness. A pseudorandom generator converts a
small state into a reproducible stream, but recording a seed is not always
enough. The generator algorithm may change. The same components may call it in
a different order. A new logging statement should not consume a random value,
but an innocent refactoring might.

Cryptographic entropy presents a different requirement. Production code may
need fresh, unpredictable values. Tests should inject a controlled entropy
source at the boundary; production must not accidentally reuse deterministic
test randomness.

### Identity, ordering, and layout

An address, process identifier, hash salt, temporary filename, or generated
identifier can leak into behavior. A hash table may enumerate keys in an
unspecified order. A filesystem may return directory entries differently. A
database query without an explicit ordering may return the same rows in a new
sequence. Memory pressure can change allocation patterns, which changes
addresses, which can change hashing or expose a latent use-after-free bug.

The usual solution is not to freeze every memory address. It is to prevent
incidental identity and layout from becoming part of the program's meaning.

### Tools and environment

A source revision does not uniquely identify an executable. Compiler versions,
flags, generated files, dependency resolution, linked libraries, runtime
versions, device drivers, CPU features, locale, and build paths can all affect
the artifact or its behavior. Timestamps and hostnames can even be embedded in
the binary.

The Reproducible Builds project uses a deliberately strict test at this layer:
the same declared source, instructions, and build environment should permit an
independent party to produce bit-for-bit identical artifacts.[^builds] Google
release engineering similarly emphasizes hermetic builds that do not depend on
whatever happens to be installed on the build machine.[^sre]

### State left behind

Tests share databases, caches, files, ports, processes, and service accounts.
One test changes the starting conditions of the next. Retrying a test may then
be a different operation from running it the first time. The hidden input is
the state inherited from the past.

### The observer

Logging changes timing. A debugger changes memory layout and process behavior.
Tracing can serialize operations that normally race. A diagnostic assertion
may call a function with side effects. The attempt to observe a failure can
make it disappear—the classic Heisenbug.

An agent can introduce this problem while trying to help. Instrumentation is a
program change, and its effect must be tested like any other change.

## Replaying one world and exploring many worlds

Once nondeterminism has become input, we can use it in two apparently opposite
ways.

For diagnosis, we hold it fixed. Suppose a database fails under one particular
sequence of requests, message delays, transaction orderings, and machine
failures. That sequence is a witness, \(n^*\). We want

\[
\operatorname{run}(P,x,n^*,e)
\]

to fail the same way every time. Now we can add an observation, change one
line, or stop at the first corrupted state without waiting days for the rare
schedule to return.

For assurance, we vary the choices. We want to know whether an invariant holds
across the allowed set \(N\):

\[
\forall n \in N,\quad I(\operatorname{run}(P,x,n,e)).
\]

For a real concurrent system, \(N\) is usually too large to enumerate. We can
still search it systematically, sample it adversarially, use a model checker on
an abstraction, or prove a property of the design. Every discovered failure
should become a fixed witness that can be replayed forever.

Microsoft Research's CHESS made this relationship explicit for concurrent
programs. It repeatedly ran a scenario under controlled thread schedules,
using replay, record, and search phases to explore new interleavings. It found
bugs in systems that had already undergone long periods of stress testing and
could then reproduce each erroneous schedule consistently.[^chess]

The `rr` debugger emphasizes the other side. It records nondeterministic events
from a real execution so that the same execution can be replayed and inspected,
including backward, without needing the rare failure to occur again.[^rr]

Replay and exploration are therefore not competing attitudes. One preserves a
counterexample. The other searches for counterexamples. Their common
requirement is control over the choices that shape an execution.

## Case study: FoundationDB's deterministic universe

FoundationDB is a distributed transactional database. A real deployment
contains many processes, machines, storage devices, networks, timers, and
failures—the sort of system in which a rare ordering can corrupt data long
after the responsible events have vanished.

Its developers built a deterministic simulator capable of running an entire
cluster inside one single-threaded process. Simulated machines communicate over
a simulated network. Time is simulated. The framework injects machine, rack,
and data-center failures, network partitions and delays, reboots, disk faults,
and unusual but permitted behavior. Choices are driven by deterministic
randomness.[^fdb]

One seed describes one simulated world. If that world exposes a failure, the
seed can recreate it. A developer can slow the run down, increase tracing, and
test a correction against the same history. Across many seeds, the simulator
explores enormous numbers of other histories. FoundationDB reports running
tens of thousands of such simulations nightly and estimates that its testing
has represented roughly one trillion CPU-hours of intensified simulated
operation.[^fdb]

The important achievement is not the amount of randomness. It is that the
randomness is controlled. Unrecorded chaos would produce a pile of mysterious
failures. Deterministic chaos produces named regression cases.

The simulator also checks invariants. A workload can arrange values in a ring
and perform transactions that should preserve the ring's integrity. Failures,
delays, and recoveries may take innumerable paths, but the invariant supplies a
simple question at the end of every path.

This is exactly the environment an LLM coding agent needs. An agent can modify
a distributed system faster than it can understand every interaction it has
created. The simulator turns an enormous behavioral space into small pieces of
evidence: this artifact, under this seed, first violated this invariant at this
event. The agent does not have to reason correctly about the whole database in
one model context. It can work against a stable counterexample.

FoundationDB also shows the price of the boundary. Its documentation notes
that the single-threaded simulator does not test actual multithreaded behavior
and is not suitable for all third-party dependencies or performance problems.
Those facts remain outside its deterministic universe and require other forms
of testing.[^fdb-paper]

Reproducibility is never absolute. It is a decision about which world we have
made controllable and which claims that controlled world can support.

## Engineering nondeterminism as input

The most effective techniques do not ask programmers or agents to remember
that a subsystem is tricky. They change its interface.

### Inject time

Code that calls a global clock has an invisible input. Code that receives a
`Clock` can use real time in production and virtual time in a test. A virtual
clock can jump to the next scheduled event instead of making the test sleep.
Timeout behavior becomes both fast and reproducible.

This pattern applies to calendars and time zones as well. Tests should name the
instant, zone, and locale they require rather than inherit them from the
machine running the test.

### Name random streams

Randomized components should receive explicit generators. Record the generator
algorithm, version, seed, and, when necessary, stream position. Separate named
streams prevent a new random call in one subsystem from changing every later
choice in another. A failure report should print enough information to replay
the generated case directly.

Property-based testing systems such as QuickCheck combine random generation
with this discipline: once a generated value violates a property, it becomes a
concrete counterexample that can be replayed and often reduced to a smaller
one.[^quickcheck]

### Control scheduling

Moving a simulation onto one thread does not remove concurrency from the model.
It makes scheduling an explicit decision of the event loop. Other systems use
instrumented schedulers such as CHESS, logical clocks, message logs, or virtual
machines. The right mechanism depends on the level being tested.

A sleep inserted to “fix” a race is not schedule control. It changes the odds
of observing the race. The bug remains, now with a different probability.

### Virtualize failure boundaries

Network, disk, process, and service interfaces should permit tests to delay,
drop, duplicate, corrupt, or reject operations. The goal is not a mock that
always succeeds. It is a boundary at which the environment's choices can be
specified.

The same rule applies to an agent's tools. A command runner should report its
working directory, environment, exit status, output, timeout, and changed
files. “The command failed” is a symptom. A structured observation is a
replayable clue.

### Build hermetically

Record source revisions, generated inputs, compilers, flags, dependency locks,
runtime images, and configuration. Remove timestamps and machine-specific
paths from artifacts where they have no semantic purpose. Build without
consulting undeclared software or mutable network resources.

A container image can help describe an environment, but “we used a container”
is not itself reproducibility. The base image, package sources, architecture,
build inputs, and commands still need identities.

### Preserve failures as artifacts

A failure should leave behind more than a screenshot or prose description. It
should identify the program artifact, input trace, nondeterministic choices,
environment, observation rule, and first disagreement. Store the smallest
practical replay with the test suite.

This record is external memory for both humans and agents. A future model does
not need the conversation in which the bug was discovered. It needs a command
that makes the bug happen.

## A reproducible view of a variable system

Exact identity is a powerful comparator because it is simple. Reproducible
builds can compare bytes. The NetHack port can compare an 80-by-24 screen at
every keystroke. A replicated state machine may require replicas to produce the
same state after the same ordered commands.

But exact identity is not always the right contract.

Two search results may be equivalent even if equally ranked items exchange
positions. Two concurrent logs may contain the same causally relevant events
in different textual order. Two numerical algorithms may both satisfy a known
error bound without producing identical low bits. A response may contain an
irrelevant request identifier or timestamp.

In these cases we define a reproducible view. Sort an unordered set before
comparison. Remove fields declared to be incidental. Compare a causal order
instead of a wall-clock order. Check a numerical error bound instead of an
arbitrary decimal tolerance.

The comparator is part of the specification. It must be small, versioned, and
understandable. Every ignored difference is a claim that the difference cannot
matter. If that claim is wrong, normalization conceals a bug.

This is why reproducibility and observability are inseparable. We can make two
screens match while their internal game states diverge. We can make logs match
by deleting the field that would reveal corruption. The view must expose the
facts needed by the invariant, not merely the facts that are easy to stabilize.

## A reproducible workflow for coding agents

An LLM does not need to generate the same patch twice. Insisting on identical
model output would discard much of what makes the model useful. The engineering
goal is to make each candidate face a stable process.

Before delegating substantial work to an agent:

1. Identify the command or procedure that will decide whether the current
   artifact is acceptable.
2. Run it repeatedly on the unchanged artifact. If the result changes, repair
   or characterize that variability first.
3. List its inputs beyond the command line: state, time, randomness, services,
   schedules, tools, and environment.
4. Arrange for every failure to report a seed, trace, or durable case that can
   be rerun.

While the agent works:

5. Make it diagnose one fixed failure before asking it to improve an aggregate
   score.
6. Do not permit unaccounted retries to turn a failure into a pass.
7. Treat a newly discovered source of nondeterminism as an infrastructure task,
   not as another sentence in the prompt.
8. Keep the required acceptance gate outside the agent's discretion.

After a candidate passes its replay cases:

9. Explore new seeds, schedules, inputs, and environments.
10. Preserve every new counterexample and add it to the permanent gate.

This workflow separates the producer from the evidence. The agent may search
stochastically for a change. The build, replay, comparator, and acceptance gate
give that change a stable meaning.

Without this separation, scale makes reasoning worse. An agent sees a failure,
changes a large system, sees a different outcome, and invents a story linking
the two. Sometimes the story is correct. Sometimes the world simply changed.
No amount of language-model reasoning can recover a causal comparison that the
experiment failed to preserve.

## What reproducibility does not give us

Reproducibility does not prove that the input set is complete, the invariant is
correct, the comparator observes the right facts, or the simulation resembles
deployment closely enough. It does not eliminate the need for adversarial
tests, formal reasoning, live experiments, performance measurements, security
review, or human judgment.

It does make all of those activities cumulative.

A counterexample that repeats can become a test. A test with stable behavior
can become a gate. A gate can protect every later machine-written change. A
recorded trace can be reduced, compared, and studied by agents that never saw
the original failure. Layers of complexity can be built because the evidence
at the lower layers stays put.

That is the difference between engineering an artifact and sampling its mood.

Machine learning starts with a distribution of cases and tries to obtain
predictable performance in the aggregate. Software engineering starts by
making individual transitions repeatable and explicit, then composes them
until a large system behaves predictably enough to depend on. Both disciplines
eventually meet uncertainty. They approach it from opposite directions.

With hand-written code, a programmer can sometimes carry the boundary between
the reproducible and nonreproducible parts in memory. Machine-written code
removes that luxury. From the first day, the system may already be too large
for intuition to serve as its control plane.

So we begin with reproducibility. We turn clocks, schedules, randomness,
failures, tools, and environments into declared inputs. We preserve the trace.
We state the view. We make the same failure happen twice.

Only then do we ask the machine to fix it.

## Source notes

[^lamport]: Leslie Lamport, [“A High-Level View of TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html), and [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html). Lamport describes programs and concurrent systems as state machines with initial conditions and next-state relations.

[^zeller]: Andreas Zeller, [*Why Programs Fail: A Guide to Systematic Debugging*](https://shop.elsevier.com/books/why-programs-fail/zeller/978-1-55860-866-5), especially Chapter 4, “Reproducing Problems.”

[^pytorch]: PyTorch documentation, [“Reproducibility”](https://docs.pytorch.org/docs/stable/notes/randomness), which distinguishes controlling random sources from selecting deterministic algorithms and notes limits across releases and platforms.

[^builds]: Reproducible Builds, [“Definitions”](https://reproducible-builds.org/docs/definition/), and Chris Lamb and Stefano Zacchiroli, [“Reproducible Builds: Increasing the Integrity of Software Supply Chains”](https://arxiv.org/abs/2104.06020).

[^sre]: Dinah McNutt, [“Release Engineering”](https://sre.google/sre-book/release-engineering/), in *Site Reliability Engineering*.

[^chess]: Madan Musuvathi, Shaz Qadeer, and Thomas Ball, [“CHESS: A Systematic Testing Tool for Concurrent Software”](https://www.microsoft.com/en-us/research/publication/chess-a-systematic-testing-tool-for-concurrent-software/), Microsoft Research, 2007; and the [OSDI 2008 paper](https://www.usenix.org/event/osdi08/tech/full_papers/musuvathi/musuvathi_html/index.html).

[^rr]: Robert O'Callahan, Chris Jones, Nathan Froyd, Kyle Huey, Albert Noll, and Nimrod Partush, [“Lightweight User-Space Record And Replay”](https://arxiv.org/abs/1610.02144), 2016.

[^fdb]: FoundationDB documentation, [“Simulation and Testing”](https://apple.github.io/foundationdb/testing.html) and [“Client Testing”](https://apple.github.io/foundationdb/client-testing.html).

[^fdb-paper]: Jingyu Zhou et al., [“FoundationDB: A Distributed Unbundled Transactional Key Value Store”](https://www.foundationdb.org/files/fdb-paper.pdf), SIGMOD 2021.

[^quickcheck]: Koen Claessen and John Hughes, [“QuickCheck: A Lightweight Tool for Random Testing of Haskell Programs”](https://www.cis.upenn.edu/~bcpierce/courses/552-2008/resources/icfp-quickcheck.pdf), ICFP 2000.
