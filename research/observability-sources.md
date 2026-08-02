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

## Chapter 5: semantic events

| Source | Contribution to Chapter 5 |
|---|---|
| IETF, [RFC 5424: The Syslog Protocol](https://datatracker.ietf.org/doc/html/rfc5424) | Historical protocol-level attempt to separate a message header and structured data from free-form message text; version, timestamp, host, application, process, and message identity |
| CNCF, [CloudEvents 1.0.2 specification](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/spec.md) | An event as a record expressing an occurrence and context; interoperable envelope with source, ID, type, specification version, subject, occurrence time, data content type, and schema identity |
| OpenTelemetry, [Logs Data Model](https://opentelemetry.io/docs/specs/otel/logs/data-model/) and [Semantic Conventions](https://opentelemetry.io/docs/specs/semconv/) | Current cross-language data model for timestamp versus observed timestamp, trace/span context, severity, body, resources, instrumentation scope, attributes, event names, and shared domain vocabularies |
| Wil van der Aalst et al., [“Process Mining Manifesto”](https://www.win.tue.nl/ieeetfpm/lib/exe/fetch.php?media=shared:process_mining_manifesto-small.pdf) and [XES event-data overview](https://www.processmining.org/event-data.html) | A mature analytical tradition built on events associated with process instances/cases, activities, and time; demonstrates that event meaning and correlation determine which histories can be reconstructed |
| Martin Fowler, [“The LMAX Architecture”](https://martinfowler.com/articles/lmax.html), based on a walkthrough by Martin Thompson and Dave Farley | Ambitious event-sourced case: a durable ordered input journal reconstructs in-memory state, supports replication and failover, and lets developers replay unexpected production behavior; also illustrates that domain events may be product state, not merely telemetry |
| NIST, [SP 800-92: Guide to Computer Security Log Management](https://csrc.nist.gov/pubs/sp/800/92/final) | Organizational log-management concerns: infrastructure, retention, analysis, operational responsibilities, and security; useful as established guidance while noting its age |

## Chapter 6: causality and consistent stories

| Source | Contribution to Chapter 6 |
|---|---|
| Leslie Lamport, [“Time, Clocks, and the Ordering of Events in a Distributed System”](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/), 1978 | The happened-before partial order, logical clocks, the difference between causal order and an imposed total order, and state-machine replication as an application of agreed order |
| Colin J. Fidge, [“Timestamps in Message-Passing Systems That Preserve the Partial Ordering”](https://fileadmin.cs.lth.se/cs/Personal/Amr_Ergawy/dist-algos-papers/4.pdf), 1988 | Vector timestamps that preserve enough information to distinguish causal precedence from concurrency, and the cost of carrying one component per process |
| K. Mani Chandy and Leslie Lamport, [“Distributed Snapshots: Determining Global States of Distributed Systems”](https://lamport.azurewebsites.net/pubs/chandy.pdf), 1985 | A global state made from local process states and channel states while computation continues; consistent cuts, messages in transit, marker protocol, original reliable FIFO-channel assumptions, stable-property detection, and checkpointing |
| Benjamin Sigelman et al., [“Dapper, a Large-Scale Distributed Systems Tracing Infrastructure”](https://research.google/pubs/dapper-a-large-scale-distributed-systems-tracing-infrastructure/), 2010 | Production case spanning thousands of machines and services: trace/span/parent identities, context propagation through RPC and asynchronous control-flow libraries, ubiquitous low-level instrumentation, sampling, clock-skew handling, privacy choices, and the organizational importance of low overhead |
| W3C, [Trace Context Recommendation](https://www.w3.org/TR/trace-context/) | Current interoperable HTTP representation of trace identity, parent identity, flags, and vendor-specific trace state; processing, privacy, security, and sampling considerations |
| OpenTelemetry, [Context propagation](https://opentelemetry.io/docs/concepts/context-propagation/) and [messaging spans](https://opentelemetry.io/docs/specs/semconv/messaging/messaging-spans/) | Current practice for carrying causal context across process and network boundaries; parent/child context, links for work influenced by more than one context, and special treatment required by asynchronous messaging |

## Chapter 7: the first disagreement

| Source | Contribution to Chapter 7 |
|---|---|
| William M. McKeeman, [“Differential Testing for Software”](https://www.cs.swarthmore.edu/~bylvisa1/cs97/f13/Papers/DifferentialTestingForSoftware.pdf), *Digital Technical Journal* 10(1), 1998 | Mature differential-testing workflow for compilers: generate shared inputs, compare multiple implementations, classify crashes and output differences, reduce failures, and preserve useful cases; emphasizes that adoption is also a social problem |
| David Bau, [“Hunting Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html), 2026 | Teleport case: instrument reference C and ported JavaScript state at input boundaries, compare stable entity fields, report the first differing field and nearby C call site, and expose hidden combat divergence despite identical screens |
| Michael D. Ernst et al., [“The Daikon System for Dynamic Detection of Likely Invariants”](https://plse.cs.washington.edu/daikon/pubs/daikon-tool-scp2007.pdf) and the [Daikon manual](https://plse.cs.washington.edu/daikon/download/doc/daikon.html) | Dynamic discovery of properties true over observed executions; useful candidate invariants for understanding and regression checks, with explicit overfitting, statistical, trace-volume, and coverage limitations |

## Chapter 8: watching without changing

| Source | Contribution to Chapter 8 |
|---|---|
| Jim Gray, [“Why Do Computers Stop and What Can Be Done About It?”](https://pages.cs.wisc.edu/~remzi/Classes/739/Papers/gray85-easy.pdf), Tandem Technical Report 85.7, 1985 | Classic Bohrbug/Heisenbug distinction and the observation that a bug catcher can perturb an intermittent fault enough to make it disappear |
| Bryan Cantrill, Michael Shapiro, and Adam Leventhal, [“Dynamic Instrumentation of Production Systems”](https://www.usenix.org/legacy/event/usenix04/tech/general/cantrill.html), USENIX 2004 | DTrace case: production-safe dynamic probes, zero disabled-probe effect, predicates, in-kernel aggregation, speculative tracing, and safety constraints |
| Steven Rostedt, Linux kernel documentation, [“Lockless Ring Buffer Design”](https://www.kernel.org/doc/html/latest/trace/ring-buffer-design.html) | Concrete overload choice in tracing infrastructure: stop accepting new records when full or overwrite old ones; per-CPU buffers and concurrent writer/reader design |
| OpenTelemetry, [Tracing SDK specification](https://opentelemetry.io/docs/specs/otel/trace/sdk/) and [mapping dropped counts](https://opentelemetry.io/docs/specs/otel/common/mapping-to-non-otlp/) | Current sampling semantics, recording versus exporting, consistent parent decisions, span limits, and explicit counts for dropped attributes, events, and links |
| Prometheus, [“Metric and label naming”](https://prometheus.io/docs/practices/naming/) | Each distinct label combination creates a time series; warning against unbounded values such as user IDs and email addresses as labels |
| W3C, [Trace Context privacy and security considerations](https://www.w3.org/TR/trace-context/#privacy-considerations) | Correlation itself creates privacy risk; trust boundaries, prohibition on personally identifying trace state, malicious-header parsing, information exposure, and denial-of-service concerns |
