# Chapter 3: Turning the World into Input

Suppose an agent changes an asynchronous service and a test fails once in fifty
runs. On the failing run, a timeout fires just before a reply arrives. On the
passing runs, the reply wins.

Five hundred reruns, new logging, or a longer sleep may change the odds. None
returns the failed execution. Instrumentation may instead make the race vanish.

What would we need in order to make the failure happen again? We would need the
starting state, the request, the value of the clock at each observation, the
two delivery events, and the choice about which ready task ran first. In other
words, the failure depends on inputs that the program's interface does not
admit are inputs.

The most useful move in reproducibility is to redraw that interface.

If a clock can affect behavior, treat time as input. If either of two tasks can
run next, treat the scheduler's choice as input. If a service can fail, delay,
or return an odd result, make those outcomes inputs. We do not need to make the
real world deterministic. We need to arrange for its consequential choices to
cross a boundary where we can record, replay, and vary them.

Doing this may require reshaping production code, building a simulator, or
maintaining a trace format. The reward is a named execution that can become a
permanent test.

## The input we forgot to name

Andreas Zeller begins the debugging method in *Why Programs Fail* by reproducing
the problem.[^zeller] His inventory of influences is broad: data, interaction,
communication, time, randomness, operating environment, schedules, physical
conditions, and even the effect of the debugger. The categories are worth
learning because an unrepeatable failure is often caused by one of them.

### State carried in from the past

A test reads a database that another test modified. A cache outlives the process
that filled it. A temporary file, port, browser profile, service account, or
message remains after the code that created it has gone away. Retrying the test
is then a different operation from running it the first time.

The inherited state is an input. A controlled test either starts from a known
snapshot or records the state it inherited. Cleanup is useful only if we test
that it works. A `finally` block that usually deletes a file merely turns state
leakage into a rarer failure.

### Time

Programs read several kinds of time. Wall time answers questions about dates,
leases, and certificates. Monotonic time measures intervals. Calendars add
locales, time zones, leap days, and daylight-saving transitions. Event loops
and operating systems decide when a timer that has become eligible actually
runs.

A test that sleeps for one second and hopes a callback has completed has given
control to all of these mechanisms. Making the sleep longer may improve the
pass rate; it does not define the execution.

### Scheduling and delivery

Threads compete for locks and processors. Callbacks wait in queues. Processes
commit transactions in different orders. A packet sent first need not arrive
first. A retry can overtake the original request. At a lower level, parallel
numerical code may combine partial results in a new order. Since floating-point
addition is not associative, the low bits can change even when the set of
operands does not.

An execution is not determined by the list of tasks. It is determined in part
by the choices among tasks that were ready at the same time.

### Randomness

A pseudorandom generator makes a long stream of choices from a small state.
A test can record that state as a seed, but the seed is not a complete
description unless we also know the generator and how the stream was consumed.
Change one early call and every later value moves. Upgrade the library and the
same seed may describe a different stream.

Cryptographic randomness has a different production requirement: values must
be fresh and difficult to predict. Tests still need a controlled entropy
source. The boundary must make it hard to confuse test determinism with
production security.

### Incidental identity and order

Process identifiers, memory addresses, temporary names, generated identifiers,
hash salts, and allocation order can leak into output. A hash table or directory
may enumerate entries in an unspecified order. A query without `ORDER BY` may
return the same rows in a different sequence.

The aim is usually not to freeze every address. It is to keep an incidental
identity from becoming part of the system's meaning. Where order matters, state
it. Where it does not, compare a canonical view.

### Other systems

A remote API changes its data, latency, limits, certificates, or behavior. DNS
returns another address. A language model samples a different answer. A device
driver chooses another algorithm. A sensor never produces exactly the same
measurement twice.

Stubbing every dependency with a constant successful response is not control
over this variability. It erases the cases in which the dependency matters.
A useful boundary can describe success, delay, refusal, malformed data, partial
progress, duplicate delivery, and whatever other behavior the program promises
to survive.

### The observer

Logging consumes time and memory. A debugger changes scheduling and layout.
Tracing can serialize operations that usually race. An assertion can call code
with side effects. This is the source of the name *Heisenbug*: the attempt to
observe a failure changes it.

Instrumentation is a program change. When an agent adds twenty log statements
and the bug disappears, disappearance is evidence about the bug, not evidence
that it has been fixed.

This list is not a taxonomy to memorize for an exam. It is a review procedure.
When a result will not repeat, walk the boundary: starting state, explicit
input, clocks, random sources, scheduling, identity, dependencies, and
observation. At least one unrecorded choice differs between the executions.

## Give each choice an interface

Dependency injection is often taught using object-oriented examples about
swapping a database for a mock. Its deeper purpose is to reveal authority and
input. Code that calls a global clock has the hidden authority to consult the
world. Code that accepts a `Clock` says that its caller controls time.

A small interface can make this precise:

```text
Clock.now() -> Instant
Scheduler.wait(until, event)
Entropy.bytes(count) -> Bytes
Transport.deliver(message) -> Result
Storage.perform(operation) -> Result
```

Production implementations consult operating-system clocks, schedulers,
entropy, networks, and disks. Controlled implementations obtain their results
from an execution script. The application code need not know which world it is
in.

The hard design question is where to put the seam. Too high, and the test
replaces the behavior we meant to exercise. Too low, and the simulator becomes
an operating system. A database test that replaces transactions with a map has
crossed the boundary above the interesting behavior. A test that emulates every
instruction of a storage device may spend its budget on facts the database does
not use.

Choose a boundary around the choices that can change the claim being tested.
Then keep the production and controlled implementations behind the same
interface. If simulated workloads and real workloads use different application
logic, a passing simulation says less than it appears to.

### Inject the clock

A virtual clock does more than return a fixed date. It maintains simulated time
and a queue of eligible events. When no task can proceed, it can advance directly
to the next event. A test of a thirty-day expiration policy can run in
milliseconds, stop one tick before the deadline, and examine both possible
orders when a renewal arrives at the boundary.

Code should distinguish wall time from monotonic duration. Tests should name
the time zone and locale when calendar behavior matters. A single undifferentiated
`now()` interface is an improvement over a global call, but it can still conceal
which idea of time the code requires.

### Name random streams

Pass generators explicitly. Record the algorithm, version, seed, and, where
needed, the stream position. Give independent components independent named
streams. Then adding a random choice to network simulation does not shift every
later choice made by a workload generator.

Names also make failures intelligible. “Seed 8000 failed” is useful. “Network
stream `net`, call 193, selected delayed delivery while workload stream `items`
generated this request” is much better. The extra structure helps distinguish
a behavioral change from a mere change in how random numbers were consumed.

Random generation becomes engineering evidence when a bad sample stops being
random. In the original QuickCheck paper, a programmer could state that
inserting an element into an ordered list should leave the result ordered;
QuickCheck supplied lists and elements from their Haskell types. When a
property failed, it did not merely print the original random structure. A
type-specific `shrink` function tried simpler candidates—smaller integers,
shorter lists, smaller trees—and retained only candidates that still failed.
Shrinking is a heuristic search, not a proof of minimality, but it changes a
hundred-element surprise into an example a programmer can read.[^quickcheck]
The next run begins with that concrete case.

### Control the scheduler

Moving a simulated system onto one host thread does not remove concurrency from
the design. It replaces an operating-system decision with an event-loop
decision. The simulator still models many logical processes and messages, but
it chooses which enabled event occurs next.

For an existing multithreaded program, a controlling layer can intercept
synchronization operations and make the choice there. The abstraction must be
honest. If a scheduling mechanism fails to intercept one source of asynchronous
activity, replay can drift. If it invents an ordering that the real API cannot
produce, it reports false failures.

A sleep is not scheduler control. It adjusts the probability of a schedule.
The distinction matters whenever an agent proposes “stabilizing” a test by
adding one.

### Virtualize failure

Every boundary that can fail in production should have a way to fail under
control. A network interface should support loss, delay, duplication, reordering,
partition, and malformed data when those are within scope. Storage should be
able to fill, stall, reject a write, tear an operation at the guarantees the
real device permits, and return after a restart. A process should be able to
stop at selected points and return with selected durable state.

This is more work than a collection of happy-path mocks. It is also much more
reusable. The failure mechanism becomes shared infrastructure rather than a
special trick inside one test. Teams can compete to devise difficult histories
without rewriting the system for every experiment.

### Make the starting state explicit

There are three common choices: construct a new state, restore a snapshot, or
record enough of the old state to replay it. A unit test usually constructs.
A database simulator may restore. A production replay system may capture and
sanitize.

Whichever choice we make, the starting state needs an identity. “Use the test
database” is not an identity. A schema version, snapshot digest, fixture version,
and initialization procedure are closer. Chapter 4 will apply the same demand
to the executable artifact itself.

## Replay one world; explore many

Once the choices are inputs, we can use the boundary in two directions.

For diagnosis, hold the choices fixed. If \(n^*\) is the sequence of times,
deliveries, schedules, random values, and failures from one bad run, then we
want to repeat

\[
\operatorname{run}(P,x,n^*,e).
\]

This execution is a witness. We can stop just before the wrong state, add a
carefully chosen observation, and test a change against exactly the same
history.

For assurance, vary those choices. Let \(N\) be the histories allowed by our
model. The desired claim is

\[
\forall n \in N,\quad I(\operatorname{run}(P,x,n,e)).
\]

We will rarely enumerate all of \(N\). We can search systematically, bias the
search toward difficult cases, generate random histories, model-check an
abstraction, or prove a restricted property. The critical rule is that every
failure discovered during exploration becomes a fixed witness for replay.

These are sometimes presented as two attitudes toward nondeterminism. One
tries to suppress it so a developer can reason. The other introduces it
aggressively to find faults. In a good system they are one mechanism with two
settings. Exploration without replay produces anecdotes. Replay without
exploration preserves only the worlds we have already seen.

## CHESS: making the schedule a test input

Concurrency bugs are commonly attacked with stress tests: run many threads for
a long time and hope the scheduler eventually produces the bad interleaving.
The Microsoft Research CHESS project took a different approach. It placed a
thin wrapper between a program and its concurrency APIs, took control of thread
scheduling and asynchronous events, and used a search procedure to generate
interleavings.[^chess]

CHESS made two operations possible. It could write a failing schedule to disk
and reproduce it. It could also return to a choice point and try a different
schedule. Since the number of possible schedules grows explosively, it
prioritized schedules with small numbers of preemptions and avoided some
equivalent choices.

One case in the CHESS paper began with a concurrency-library test that had hung
once after months of successful nightly runs. Under the ordinary scheduler the
isolated test kept passing. CHESS explored 6,737 interleavings and found a
deadlock in a little over twenty seconds. A second search found the same result,
and replaying the saved interleaving produced the deadlock immediately. The
developers could single-step a multithreaded failure whose schedule no longer
changed under them.[^chess-osdi]

The case is useful because CHESS did not understand the application. It did not
need a natural-language theory of why the concurrency library should work. It
owned one narrow choice that the application had previously left to the
operating system. That leverage turned a months-old rumor into an ordinary
debugging session.

It also shows the cost of control. CHESS needed accurate wrappers for complex
concurrency APIs, a clean initial environment, and a search strategy that could
cope with too many schedules. Missing a source of nondeterminism damages replay;
misrepresenting an API creates impossible executions. The boundary is a piece
of serious software, with claims of its own.

## `rr`: preserving an execution that really happened

Sometimes we do not want to replace the world with a simulator. We want to keep
one execution of a real program.

The `rr` record-and-replay debugger records nondeterministic events from Linux
user-space programs and then replays the execution deterministically. Its
authors showed that this could be practical without recording a whole virtual
machine, modifying the kernel, or pervasively instrumenting application
code.[^rr] Mozilla developed it for failures in Firefox-sized C++ programs. It runs the
recorded process on one core, intercepts system calls and signals, records
their results, and uses a hardware counter for retired conditional branches to
deliver asynchronous events at the same instruction during replay. The trace
becomes a deterministic machine underneath `gdb`: a developer can set a
watchpoint and run backward to the write that produced a bad value.

`rr` and CHESS control different experiments. CHESS deliberately explores
schedules within the concurrency behavior it models. `rr` preserves the
schedule and external results of one execution that occurred. CHESS asks,
“Which other permitted interleaving should we try?” `rr` asks, “What exactly
happened in this one?” A mature project may need both questions.

The constraint that makes `rr` practical also bounds its claims. It serializes
application threads onto one core; highly parallel programs lose their real
parallel behavior. It must understand every system call the process uses, and
it cannot record shared memory with an unrecorded outside process. For suitable
workloads, Firefox documentation reports recording slowdowns near 1.2 times,
although overhead varies sharply.[^rr-firefox] Traces may contain private
inputs or credentials, so they need retention, access, sanitization, and
compatibility policies. A trace nobody is allowed to retrieve is not a
debugging system.

## FoundationDB: putting a cluster inside the boundary

FoundationDB is a distributed transactional database. A deployment has
processes, machines, storage devices, clocks, networks, transactions, and
failures. A rare ordering can corrupt data long after the events that caused it
have vanished.

The FoundationDB developers built a deterministic simulator that runs an
entire cluster inside one single-threaded process. It models machines, networks,
storage, time, workload, and failures. It can delay communication, partition
networks, reboot machines, degrade hardware, and bring machines back. The same
workload code can run in simulation and against a live cluster.[^fdb]

Choices are driven by a seeded deterministic generator. A failed run prints
the seed so it can be repeated. The simulator advances a synchronized virtual
time, often covering more simulated time than wall-clock time. FoundationDB
reports tens of thousands of simulations each night and estimates that the
intensified histories amount to roughly one trillion CPU-hours of simulated
operation.[^fdb]

The injected histories are harsher than ordinary production. The team's named
“swizzle-clogging” scenario selects some nodes, fills their disks, kills them,
wipes part of their state, restarts them, and repeats the process on a new
subset. One transaction workload arranges key-value pairs in a ring and moves
values while preserving the ring's integrity. The simulator generates a
history and checks a small invariant; a seed makes the entire history
repeatable.[^fdb]

The simulator changed how the software could be designed. FoundationDB's Flow
language expresses actor-style concurrent code that can run in the deterministic
simulation. Failure injection is not an afterthought attached to the outside of
an opaque product. It is part of the development environment.

There are facts outside the boundary. The single-threaded simulation does not
test real multithreaded behavior. It cannot faithfully represent every
third-party dependency. It is not the final judge of physical performance.
FoundationDB supplements it with live performance tests, hardware failure
testing, and multithreaded client tests.[^fdb-client][^fdb-paper]

This limitation is a strength when it is stated clearly. A simulator does not
need to be the universe. It needs to be a controlled universe large enough to
settle important questions, plus a plan for the questions left outside.

## Teleport: parity as a recorded history

In the Teleport project, my target was an old C program rather than a distributed
database. NetHack has hundreds of thousands of lines of accumulated game logic.
I was porting it to JavaScript with LLM agents, and I wanted the port to behave
like the original: given the same seed and the same keystrokes, every random
number call and every 80-by-24 screen should agree, in order.[^teleport]

A seed alone was not enough. If the JavaScript consumed one extra random number
during monster movement, every later event could differ. A matching final
screen could also hide an earlier difference that happened not to be visible
yet. So a recorded session contained the input keys, the random stream, and the
observations at each step. The useful failure was not “this game eventually
looks wrong.” It was “this is the first random call or screen cell at which the
two executions disagree.”

The discipline mattered because agents are very good at explaining a moving
target. When the port's event ordering was wrong, agents added adapters that
reinterpreted boundaries between recorded steps. Those adapters made some tests
look better and came with a confident explanation. The underlying problem was
an incorrectly propagated `async`/`await` chain: the JavaScript program was not
waiting for input when the C program waited.[^teleport]

The original trace was the source of resistance. It did not accept the new
story. Deleting the workaround caused stable regressions at named points. That
forced the investigation back toward the program's actual event order.

Teleport is smaller in operational scope than FoundationDB simulation and
larger in semantic detail. We did not simulate a network or a datacenter. We
captured the choices that define one game and compared a new implementation
against a reference. The common technique is to turn an unfolding world into
an input trace that an automated producer cannot talk its way around.

## Build a replay artifact, not a bug report

A useful failure record should answer these questions:

- Which program artifact ran?
- What was the starting state?
- What explicit requests, files, keystrokes, or messages arrived?
- Which clocks, random streams, schedules, deliveries, and failures mattered?
- What observation violated which rule, and where was the first disagreement?
- What single command or procedure replays the case?

The exact container format is secondary. A directory with a manifest, inputs,
trace, and replay script may be enough. The manifest should use content
identities where possible and version the trace schema and comparator. Large
payloads can live in an artifact store while the test suite keeps the durable
reference.

Keep the first failing record before trying to minimize it. Reduction is itself
an experiment and can accidentally remove the cause. A minimized witness is
excellent for a regression test; the original is evidence about what happened.
They serve different purposes.

Ownership matters here. The developer who encounters a failure needs permission
and storage to preserve it. The service owner must decide which data may be
recorded. The test-infrastructure owner must keep old traces runnable or provide
a migration. The release process must decide which replay failures can stop a
change. Without these decisions, “record and replay” remains a demo that works
only for its inventor.

In a mature system, introducing control is usually incremental. Start at a
boundary that explains expensive failures: a clock used by lease logic, a
queue used by an asynchronous workflow, a remote service used in acceptance
tests. Capture one class of choice and make one formerly flaky case exact. The
new seam can then support exploration. Replacing every global dependency at
once is a rewrite, and a rewrite discards precisely the accumulated behavior we
are trying to protect.

## The agent's experimental discipline

An LLM does not need to produce the same patch twice. The stochastic producer
is not the component we are making reproducible. Each candidate needs to face
the same evidence.

Before giving an agent a substantial change:

1. Run the acceptance procedure repeatedly on the unchanged artifact.
2. If the result varies, identify the changing inputs before editing product
   code.
3. Make failures print or preserve a replay identity: trace, seed, schedule,
   snapshot, and relevant environment.
4. Choose the invariant or comparator before asking the agent to fix the case.

During the work:

5. Hold one failure fixed while diagnosing it.
6. Do not let retries silently convert a failed check into a pass.
7. Treat a newly discovered clock, random source, race, or external dependency
   as an interface problem, not as another warning in the prompt.
8. Keep the replay mechanism and required acceptance gate outside the patch's
   discretionary scope.

After the fixed case passes:

9. Return to exploration. Try other seeds, schedules, histories, starting
   states, and failure patterns.
10. Preserve every new counterexample before asking the agent to continue.

Alternating fixed replay with exploration prevents two failure modes. An agent
working only against one fixed trace can overfit it. An agent working only
against a changing population of runs can chase noise. Fix one world, then
search for another.

The procedure also changes the conversation. Instead of asking the model, “Why
does this sometimes fail?” we can ask narrower questions: “Replay schedule
`6737`. Which write first violates this invariant?” “The reference consumes
random call 193 here and the port does not. Which control path differs?” A
language model is much more useful when the experiment has already removed the
need to invent a cause for a changing outcome.

## Expose consequential choices at interfaces

Seeds and logs cover only choices that cross a controlled boundary. CHESS
owned scheduling decisions; `rr` recorded the nondeterministic inputs to a real
execution; FoundationDB put production logic inside a deterministic virtual
cluster; Teleport made an interactive game an exact cross-language trace. Each
history could be replayed without the original investigator's intuition.

There is one large input we have deferred. Which program did we run? Source
files do not uniquely answer that question. Dependencies, generators,
compilers, configuration, base images, and hardware all participate in the
artifact. The next chapter turns from identifying an execution to identifying
the executable artifact.

## Source notes

[^zeller]: Andreas Zeller, [*Why Programs Fail: A Guide to Systematic Debugging*](https://shop.elsevier.com/books/why-programs-fail/zeller/978-1-55860-866-5), especially Chapter 4, “Reproducing Problems.”

[^quickcheck]: Koen Claessen and John Hughes, [“QuickCheck: A Lightweight Tool for Random Testing of Haskell Programs”](https://www.cis.upenn.edu/~bcpierce/courses/552-2008/resources/icfp-quickcheck.pdf), ICFP 2000.

[^chess]: Madan Musuvathi, Shaz Qadeer, and Thomas Ball, [“CHESS: A Systematic Testing Tool for Concurrent Software”](https://www.microsoft.com/en-us/research/publication/chess-a-systematic-testing-tool-for-concurrent-software/), Microsoft Research, 2007.

[^chess-osdi]: Madan Musuvathi et al., [“Finding and Reproducing Heisenbugs in Concurrent Programs”](https://www.usenix.org/legacy/event/osdi08/tech/full_papers/musuvathi/musuvathi_html/index.html), OSDI 2008.

[^rr]: Robert O'Callahan et al., [“Lightweight User-Space Record And Replay”](https://arxiv.org/abs/1610.02144), 2016, and the [`rr` project](https://rr-project.org/).

[^rr-firefox]: Mozilla, [“Debugging Firefox with
    rr”](https://firefox-source-docs.mozilla.org/contributing/debugging/debugging_firefox_with_rr.html).
    The `rr` project documents its single-core model, system-call coverage, and
    shared-memory limits on its [project page](https://rr-project.org/).

[^fdb]: FoundationDB documentation, [“Simulation and Testing”](https://apple.github.io/foundationdb/testing.html).

[^fdb-client]: FoundationDB documentation, [“Client Testing”](https://apple.github.io/foundationdb/client-testing.html), including the deterministic seeded workload model and the separate multithreaded API tester.

[^fdb-paper]: Jingyu Zhou et al., [“FoundationDB: A Distributed Unbundled Transactional Key Value Store”](https://www.foundationdb.org/files/fdb-paper.pdf), SIGMOD 2021, especially the discussion of the simulator's single-threaded execution and the need to test behavior outside its boundary.

[^teleport]: David Bau, [“The Teleport Contest”](https://mazesofmenace.ai/announcement/), 2026, and the [Teleport Coding Challenge](https://mazesofmenace.ai/).
