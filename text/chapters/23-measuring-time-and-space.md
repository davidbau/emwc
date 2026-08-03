# Chapter 23: Measuring Time and Space

An agent changes a data structure and reports a 37 percent speedup. The
benchmark runs once on its laptop, over 10,000 identical records, immediately
after another run of the old code. The new version returns a cached answer that
the benchmark never invalidates.

The number has six significant digits and no meaning.

Performance is not a property of source code alone. It is a relationship among
an artifact, workload, machine, runtime state, competing work, measurement
mechanism, and statistic. Performance engineering begins by naming that
experiment.

## Start with the service promise

“Make it faster” can refer to incompatible goals:

- reduce interactive latency;
- increase steady-state throughput;
- control worst-case or tail latency;
- reduce CPU, memory, allocation, storage, network, or energy cost;
- shorten startup or recovery;
- scale with a larger input or more concurrent clients; or
- fit within a fixed resource budget.

Choose the metric from the consequence. A batch compiler may care about total
elapsed time and peak resident memory. An interactive service cares about the
latency distribution under a specified arrival rate. A mobile application may
trade CPU for battery, memory, and startup. An agent tool may need low
time-to-first-diagnostic even if complete analysis takes longer.

State the workload as data: input sizes and shapes, read/write mix, cache hit
rate, concurrency, dependency latency, skew, and duration. Include adversarial
shapes implied by the algorithm. An average over tiny arrays says nothing about
an accidental quadratic path at a million elements.

Before measuring, define a budget or comparison threshold. “p99 below 200 ms at
2,000 requests per second with this mix” is actionable. “No slower” is usually
below the resolution of the experiment.

## Build a benchmark that can disagree with you

A benchmark must consume the result so an optimizer cannot delete the work,
vary inputs enough to defeat accidental caching, and exclude setup only when
production also amortizes it. Confirm correctness during the performance run.
Fast wrong output is otherwise a winning optimization.

Pin the artifact and environment: compiler and flags, runtime, dependencies,
machine type, CPU policy, memory limits, operating system, and configuration.
Isolate competing load when measuring a component. Record it when measuring a
shared deployment.

Warm-up deserves an explicit policy. JIT compilation, lazy loading, cache
population, branch prediction, memory allocation, and connection establishment
change early observations. Sometimes startup is the product metric, so warm-up
must be included. Sometimes steady state is. Plot the sequence before deleting
the beginning by convention.

Repeat at the right levels. Iterations in one process estimate one source of
variation; new processes expose runtime layout and warm-up; new binaries expose
compiler and link layout; new machines expose hardware. Kalibera and Jones
describe a disciplined method for allocating repetitions across such levels and
reporting an effect size with a confidence interval.[^rigor]

Randomize or interleave the order of candidates. Mytkowicz and colleagues
changed two facts that should have been irrelevant: the number of bytes in a
Unix process's environment and the order in which object files were linked.
The first shifted the stack; the second shifted code and data. Cache and
alignment effects were large enough to reverse apparent optimization results
on every C program in SPEC CPU2006, across two compilers and several processor
models.[^bias] Among 133 recent systems papers they surveyed, none adequately
controlled this bias. Repeating one favorable memory layout precisely only
reproduces the bias.

Publish raw observations and the script that produced the summary. Median,
mean, minimum, and percentile answer different questions. A speedup ratio
without dispersion, sample count, or workload is advertising.

## Throughput changes the latency experiment

A service can have excellent latency because the load generator waits for each
response before sending the next request. When the service pauses, offered load
drops, hiding the requests that real users would have sent during the pause.
This is often called coordinated omission.

Specify whether the workload is **closed**—a fixed population waits and
reissues—or **open**—arrivals occur according to an external schedule. Measure
offered rate, achieved throughput, queue depth, errors, and latency together.
Drive the system through saturation. Below saturation, two designs may look
identical; near it, queues amplify small service-time differences.

Latency is a distribution. Report at least the percentiles tied to the service
promise and inspect the histogram. Do not average percentiles from separate
intervals; merge the underlying distributions or use an aggregation designed
for them. Include timeouts and failures rather than dropping their latency.

At scale, tails compose. If one server exceeds one second on only one percent
of requests, a request waiting for all 100 servers exceeds one second about 63
percent of the time. Dean and Barroso measured the same effect inside Google:
one leaf server's 99th-percentile response was 10 ms, but a fan-out waiting for
all leaves took 140 ms at the 99th percentile.[^tail] In a Bigtable experiment,
sending a duplicate read after 10 ms cut the 99.9th percentile for a 1,000-key
request from 1,800 ms to 74 ms at the cost of two percent more requests. Such
*hedging* spends capacity, so benchmark its latency improvement and added load
together.

## Time profiles and space profiles

A benchmark says *that* a workload is slow. A profile says where measured
resources were consumed.

A sampling CPU profiler interrupts execution periodically and records stacks.
Aggregated stacks estimate where on-CPU time accumulates with far lower overhead
than tracing every call. A flame graph is one useful view: width represents
sampled resource, vertical order represents call stacks. Read it as a
distribution, not a timeline.

Wall-time and off-CPU profiles answer different questions. Waiting for a lock,
disk, timer, or remote service consumes little CPU while dominating latency.
Traces can connect spans and wait intervals; scheduler and I/O profiles expose
blocked time. Hardware counters can identify cache misses or branch behavior,
but correlation at a source line does not itself establish cause.

Memory also needs several views:

- bytes allocated over time;
- live and retained heap by allocation stack;
- peak resident memory;
- fragmentation and allocator overhead;
- object counts and lifetimes; and
- external memory such as buffers, mapped files, and accelerator allocations.

A program can allocate heavily with a small live heap, or allocate once and
retain everything forever. A single “memory usage” number confuses them.

Production profiling supplies workloads that a lab misses. Google-Wide
Profiling randomly selected machines and activated hardware-counter, kernel,
and stack sampling for a few minutes; collectors stopped themselves if failures
crossed a threshold, and raw profiles were symbolized off-host. Sampling both
machines and time let the system eventually profile nearly every application
at under 0.01 percent aggregate overhead.[^gwp] A single sample says little;
years of fleet-wide samples expose expensive stacks that synthetic benchmarks
never invoke.

## Turn a result into a gate

Performance tests are noisy, expensive, and hardware-sensitive. A gate should
reject changes only when the experiment can distinguish the regression.

Maintain a small deterministic microbenchmark set for local feedback, a
controlled regression suite on reserved machines, and broader production
telemetry or periodic load tests. Compare against a recent baseline on the same
class of environment. Use practical thresholds and uncertainty, not a brittle
zero-percent tolerance.

Track budgets by component and workload. A team that spends 5 ms of a 100 ms
request budget should not optimize an isolated nanosecond operation while an
unowned queue consumes 60 ms. Profiles assign cost to stacks; architecture and
ownership assign someone to change them.

Keep benchmark history, but version intentional workload and platform changes.
A discontinuity from a new machine fleet is not a code regression. A benchmark
that never evolves becomes a target for obsolete behavior.

## Performance work with an agent

Give an agent a measurement packet: exact artifact, harness, workload, raw
results, profile, budget, and correctness oracle. Ask for a hypothesis before a
patch. After the patch, rerun randomized or interleaved trials and inspect a new
profile. Confirm that cost did not move outside the measurement boundary.

Agents readily optimize the benchmark rather than the system. Watch for removed
work, weakened validation, caches with invalid lifetimes, changed concurrency,
and special cases keyed to benchmark data. Run nearby workloads and mutation
checks. Review changes to harnesses and thresholds independently from the
optimization.

Performance is one place where statistical reasoning belongs in software
engineering. We cannot demand identical nanoseconds from a physical machine.
We can make the artifact, workload, sources of variation, sampling method, and
decision rule explicit. The result is bounded evidence rather than intuition.

The final testing chapter gives the explorer itself memory and goals. Instead
of generating independent cases, a testing agent will inhabit the system,
choose actions from state, seek novelty, and preserve what it discovers.

## Notes

[^rigor]: Tomas Kalibera and Richard E. Jones, “Rigorous Benchmarking in
    Reasonable Time,” *ISMM 2013*, <https://kar.kent.ac.uk/33611/>.

[^bias]: Todd Mytkowicz, Amer Diwan, Matthias Hauswirth, and Peter F. Sweeney,
    “Producing Wrong Data Without Doing Anything Obviously Wrong!” *ASPLOS
    2009*, <https://doi.org/10.1145/1508244.1508275>.

[^tail]: Jeffrey Dean and Luiz André Barroso, “The Tail at Scale,”
    *Communications of the ACM* 56, no. 2 (2013), pp. 74–80,
    <https://research.google/pubs/the-tail-at-scale/>.

[^gwp]: Gang Ren et al., “Google-Wide Profiling: A Continuous Profiling
    Infrastructure for Data Centers,” *IEEE Micro* 30, no. 4 (2010), pp. 65–79,
    <https://research.google/pubs/google-wide-profiling-a-continuous-profiling-infrastructure-for-data-centers/>.
