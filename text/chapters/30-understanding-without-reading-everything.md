# Chapter 30: Understanding Without Reading Everything

No engineer understands a large system by keeping all its code in mind. This
was true before LLMs. It becomes unavoidable when one person can generate more
implementation in a day than they could read in a month.

The answer is not to stop understanding. It is to stop defining understanding
as complete familiarity with text.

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

Epistemic agency does not require a human to know everything. It requires the
ability to obtain enough evidence to judge a particular claim.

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

Studies of programmers performing change tasks found that their questions move
through levels: locating an initial focus point, building outward from it,
understanding a relevant subgraph, and asking about the impact across such
subgraphs. Sillito, Murphy, and De Volder cataloged 44 recurring question types,
including where a behavior is implemented, what calls a method, how entities
relate at runtime, and whether a change will completely solve the problem.[^questions]

Engineers do not acquire understanding by reading from the repository root to
the last file. They follow an observable fact through definitions, callers,
state, and runtime evidence until a bounded part of the program explains it.

Pirolli and Card describe sensemaking as two interacting loops. In the
foraging loop, an analyst searches, filters, reads, and extracts material. In
the sensemaking loop, the analyst arranges evidence into a representation,
forms hypotheses, and revises the representation when facts do not fit.[^sensemaking]

Repository browsing without a hypothesis gets trapped in foraging. Diagramming
without returning to evidence gets trapped in storytelling. Move deliberately
between the two.

## Read a slice

Start at an observation: an error, state field, output, query, log event, failed
invariant, or public API. Follow data and control backward to the decisions
that could affect it and forward to the consequences it can produce. Ignore
unrelated code.

Mark Weiser formalized this intuition as *program slicing*. Given a variable at
a program point, a slice retains the statements that can affect the chosen
behavior.[^slicing] Modern static and dynamic tools compute many variants, but
the central idea is more important than any one implementation: relevance is
defined relative to a criterion.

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

Use history as evidence, not authority. `git blame` can locate the change and
discussion that introduced a choice. The old rationale may have been mistaken
or may no longer apply. Record it as a hypothesis about intent, then compare it
with current behavior and commitments.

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

Preserve surprises. A result that contradicts the current model is not noise to
be smoothed into the summary. It is the most valuable entry in the ledger.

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

The durable product of the investigation was not an explanation of one screen.
It was a new observation surface for a class of failures.

Instrumentation needs the same skepticism as tests. State which events may be
dropped, sampled, reordered, redacted, or derived. Stamp reports with source,
build, configuration, and schema versions. Otherwise an attractive trace can
create more confidence than the underlying measurement warrants.

## Build infrastructure for questions

At repository scale, searching raw text is an expensive and imprecise way to
answer semantic questions. Meta's Glean stores typed facts extracted from code:
definitions, references, types, inheritance, imports, and other relationships.
A common query system supports cross-language navigation, documentation, code
review, call hierarchies, and semantic summaries of changes. Incremental
indexing keeps cost proportional to changes rather than repository size.[^glean]

One application connects a production stack trace to recent changes that
modified the affected functions. Another can find references across the full
repository when an API owner plans a migration. The accomplishment is not that
one engineer memorizes the monorepo. The organization has made recurring
questions cheap and answerable from a revision-specific fact base.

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

Finding out still does not tell us what to want. Chapter 31 takes up the next
part of the loop: looking at the system we actually built and deciding whether
it is the one we meant to ask for.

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
