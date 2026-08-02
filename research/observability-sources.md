# Sources for the observability part

Working source map for Chapters 4–8. Sources are grouped by the claim they
support; later chapters should expand the map before drafting.

## Foundations and terminology

| Source | Contribution to the part |
|---|---|
| R. E. Kalman, [“Contributions to the Theory of Optimal Control”](https://ntrl.ntis.gov/NTRL/dashboard/searchResults/titleDetail/AD724842.xhtml), 1960 | Original control-theory setting for observability: whether internal state can be recovered from input and output behavior; establishes that observability belongs to the system together with its measurement structure, not to a dashboard product |
| David Bau, [“Hunting Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html) | Two NetHack ports with matching screens but different hidden combat state; instrumentation of the C reference and JavaScript port; first-field divergence; held-out consequences |
| Rob Ewaschuk, Google SRE, [“Monitoring Distributed Systems”](https://sre.google/sre-book/monitoring-distributed-systems/) | Black-box versus white-box monitoring, symptom versus cause, the four golden signals, signal-to-noise, resolution and aggregation, and the organizational cost of monitoring |

## Chapter 4 case studies

| Source | Contribution to Chapter 4 |
|---|---|
| Teleport session 0103 in [“Hunting Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html) | The screen oracle accepts both a causal combat implementation and a scripted visible aftermath; hidden hit points and growth distinguish them at step 42 |
| U.S. SEC, [Knight Capital order](https://www.sec.gov/files/litigation/admin/2013/34-70694.pdf) | Ninety-seven real-time messages existed before market open but were not designed or treated as alerts; the more important invariant—orders leaving the router versus parent orders entering and aggregate exposure—was not connected to an automatic stop |

## Later chapters

| Source | Likely use |
|---|---|
| Leslie Lamport, [“Time, Clocks, and the Ordering of Events in a Distributed System”](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/) | Chapter 6: causal order and logical clocks |
| K. Mani Chandy and Leslie Lamport, [“Distributed Snapshots: Determining Global States of Distributed Systems”](https://lamport.azurewebsites.net/pubs/chandy.pdf) | Chapter 6: a consistent global state without a global clock or stopping the system |
| Benjamin Sigelman et al., [“Dapper, a Large-Scale Distributed Systems Tracing Infrastructure”](https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/) | Chapter 6: propagation, trace/span identities, sampling, and organization-wide deployment |
| OpenTelemetry, [specification](https://opentelemetry.io/docs/specs/otel/) and [semantic conventions](https://opentelemetry.io/docs/specs/semconv/) | Chapters 5 and 8: current event, metric, log, trace, context, naming, and compatibility practice |
| Michael D. Ernst et al., [“The Daikon System for Dynamic Detection of Likely Invariants”](https://plse.cs.washington.edu/daikon/pubs/daikon-tool-scp2007.pdf) | Chapter 7: observed state traces as a source of candidate invariants, with the important limitation that inferred properties are likely rather than proved |

