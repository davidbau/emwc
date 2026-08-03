# Chapter 24: Understanding Without Reading Everything

No engineer understands a large system by keeping all its code in mind. This
was true before LLMs. It becomes unavoidable when one person can generate more
implementation in a day than they could read in a month.

An engineer understands enough to make a particular decision when they can
name the relevant concepts, trace the evidence, predict the consequences that
matter, identify important unknowns, and recognize evidence that would prove
their account wrong. Understanding has a question and a boundary.

## Three kinds of agency

The word *agent* can blur three different capacities.

**Operational agency** is the ability to act: search, edit, execute, deploy,
and continue. Coding agents have extraordinary operational agency.

**Epistemic agency** is the ability to find out. An engineer has it when they
can answer a consequential question about the system, distinguish observation
from inference, and design the next experiment when the answer is unknown. An
LLM can contribute search, explanation, and hypotheses. The surrounding tools
determine whether those hypotheses can be checked.

**Normative agency** is the authority and responsibility to decide what ought
to matter: which behavior is acceptable, whose interests count, which risk is
worth taking, and which compatibility promise may be broken.

We should give a capable agent room to exercise operational capacity. We should
use it to extend our epistemic capacity. We should not hand it normative
authority merely because nobody identified the decision.

## Begin with a question, not a summary

“Explain this repository” is an invitation to produce a plausible table of
contents. Begin with a question that has a consequence:

```text
Which path can charge the same order twice?
What becomes durable before this response is returned?
Who can read a document after membership is revoked?
Why did JavaScript consume this random number before C?
Which supported clients still use the deprecated field?
```

Sillito, Murphy, and De Volder observed programmers doing real change tasks and
cataloged 44 recurring questions. The questions advanced through four kinds of
work: finding an initial focus point, expanding outward from it, understanding
a relevant subgraph, and reasoning about effects across several subgraphs.
“Where is this behavior implemented?” leads to “What calls this method?”, then
to runtime relationships and finally to “Will this change completely solve the
problem?”[^questions] The catalog describes a search process, not a list of
facts an engineer is expected to memorize.

Pirolli and Card describe sensemaking as two interacting loops. Their notional
analyst moves raw material into a *shoebox* of possibly useful items, extracts
an evidence file, and fits the evidence into schemas that support a hypothesis
and presentation. This is the foraging loop. In the sensemaking loop, the
analyst tests and rearranges the schemas; a poor fit can send the investigation
back to the evidence file or all the way back to search.[^sensemaking]

Move deliberately between search and explanation. Browsing without a
hypothesis gets trapped in foraging; diagramming without evidence gets trapped
in storytelling.

## Read a slice

Start at an observation: an error, state field, output, query, log event, failed
invariant, or public API. Follow data and control backward to the decisions
that could affect it and forward to the consequences it can produce. Ignore
unrelated code.

Mark Weiser formalized this intuition as *program slicing*. A slicing criterion
is a program point $n$ and a set of variables $V$. A slice removes statements
and predicates that cannot affect the values of $V$ at $n$, while preserving
those values for the admitted inputs.[^slicing] Weiser's first approximation
used data-flow dependencies; later static and dynamic slicers refine what
*can affect* means. Every slice remains relative to a criterion. There is no
single relevant subset of a program.

A practical slice may combine:

- symbol definitions, references, callers, overrides, and dependency edges;
- a dynamic trace from one reproducible execution;
- writes to a field and reads that influence a decision;
- database queries, messages, and external calls crossing the path;
- commits that introduced or last explained the relevant lines; and
- owners, incidents, specifications, and tests attached to those artifacts.

Static and dynamic evidence answer different questions. A call graph says what
may be reached under its analysis assumptions. A trace says what was reached
in one run. Neither should be silently presented as “the path.”

Use `git blame` to locate the change and discussion that introduced a choice.
Treat the old rationale as evidence about intent, then compare it with current
behavior and commitments.

## Keep a claim ledger

Understanding becomes transferable when the investigation leaves a small
structured artifact. For each consequential claim, record:

| Claim | Status | Evidence | Counterevidence or gap | Next experiment |
|---|---|---|---|---|
| retries cannot duplicate charge | uncertain | unique index on `charge_key` | fallback path omits key | replay timeout on fallback |
| response implies durable commit | supported | commit precedes send in trace 84 | async error path untraced | inject log-write failure |

Use statuses such as *observed*, *proved under assumptions*, *inferred*,
*contradicted*, and *unknown*. “Confirmed” alone hides the kind and boundary of
evidence.

Ask the agent to maintain this ledger while it investigates. Require links to
symbols, queries, traces, tests, commits, and commands. Have it state what each
artifact establishes and what it does not. An accurate citation to a function
does not establish that the function runs; a passing test does not establish
that the assertion covers the claim.

Before executing an experiment, write the competing predictions. If theory A
is right, which event, state transition, or first divergence will appear? If
the observation would be compatible with every explanation, it is not yet a
useful experiment.

## Turn reading into instrumentation

Reading scales poorly when the same question must be asked across many runs or
components. Read narrowly until you discover the latent fact that matters,
then make the system report that fact.

If event ordering matters, assign event identities and record the order. If
ownership is unclear, log the authoritative writer. If a cache may mask stale
state, report version and source on each decision. If two implementations
diverge, align their domain events and locate the first disagreement. The next
engineer should query the evidence instead of repeating the archaeology.

In the NetHack port, inspecting final screens was not enough. The session viewer
put keystrokes, C and JavaScript random-number-call profiles, screen differences,
cursor position, and board state on one scrubbable timeline. A human could
inspect a narrow failure and an agent could use the same representation across
hundreds of sessions.[^ch29-teleport]

Instrumentation needs the same skepticism as tests. State which events may be
dropped, sampled, reordered, redacted, or derived. Stamp reports with source,
build, configuration, and schema versions. Otherwise an attractive trace can
create more confidence than the underlying measurement warrants.

## Build infrastructure for questions

At repository scale, searching text is an imprecise way to answer semantic
questions. Meta's Glean indexers write typed facts—definitions, references,
types, inheritance, and imports—under a schema for each language. Its Angle
query language joins those predicates much as a database query joins tables;
derived predicates provide language-neutral concepts above them. Meta reports
that an exact query for references to a C++ function such as
`folly::parseJson` returns in about a millisecond.[^glean]

Glean databases are immutable and may be stacked: a new revision contributes
a layer over facts retained from its parent. Reindexing cost follows dependency
fanout rather than total repository size—a changed C++ header can still require
all transitive dependents. The resulting revision-specific fact base supports
full-repository reference search, code navigation and review, documentation,
dead-code analysis, and tools that connect a production stack trace to recent
changes in the affected functions.

Smaller projects do not need Glean. They do need the principle. A compiler
index, language server, code-search service, trace store, schema catalog, and
ownership map are not conveniences around the real code. They are the
epistemic infrastructure through which people and agents can govern it.

Give agents structured query tools when precision matters. Retrieval by text
similarity is useful for finding likely starting points; it is not a substitute
for complete reference search, type resolution, or runtime evidence.

## Know when to stop

Complete comprehension is neither possible nor necessary. Stop an
investigation when the pending decision has a defensible evidence boundary:

1. the claim and consequence are explicit;
2. the relevant slice and external effects are identified;
3. the explanation predicts the cases that matter;
4. important alternatives have been tested or bounded;
5. remaining unknowns are recorded with owners; and
6. evidence strong enough for the consequence will guard the change.

Do not stop because the agent produced a coherent narrative. Do not continue
merely because more code exists. If a critical question cannot be bounded, the
finding may be architectural: nobody owns the concept, the relevant effect has
no observation point, or several incompatible theories are active.

Understanding is distributed. A payments engineer need not possess the storage
engineer's entire theory. Each must know the contract at their boundary, where
to find its evidence, and who can answer when the contract becomes doubtful.
The dangerous state is not that no one person understands everything. It is
that a consequential question has no path to an answer.

## Notes

[^questions]: Jonathan Sillito, Gail C. Murphy, and Kris De Volder, “Questions
    Programmers Ask During Software Evolution Tasks,” *FSE 2006*, pp. 23–34,
    <https://citeseerx.ist.psu.edu/document?doi=3dda5d9a5e4eb27760e8a4a381a1057ce0ba7d65&repid=rep1&type=pdf>.

[^sensemaking]: Peter Pirolli and Stuart Card, “The Sensemaking Process and
    Leverage Points for Analyst Technology as Identified Through Cognitive Task
    Analysis” (2005),
    <https://docslib.org/doc/10465622/the-sensemaking-process-and-leverage-points-for-analyst-technology-as-identified-through-cognitive-task-analysis>.

[^slicing]: Mark Weiser, “Program Slicing,” *Proceedings of the 5th
    International Conference on Software Engineering* (1981), pp. 439–449,
    <https://courses.cs.washington.edu/courses/cse503/11au/readings/weiser-slicing-icse81.pdf>.

[^ch29-teleport]: David Bau, “The Teleport Contest,” especially “Tip Three: Invest
    in Human-AI Tooling,” <https://mazesofmenace.ai/announcement/>.

[^glean]: Simon Marlow, “Indexing Code at Scale with Glean,” Meta Engineering
    (2024),
    <https://engineering.fb.com/2024/12/19/developer-tools/glean-open-source-code-indexing/>.
