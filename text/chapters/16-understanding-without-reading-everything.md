# Chapter 16: Understanding Without Reading Everything

No engineer understands a large system by holding all its code in mind.
This was true before LLMs. It becomes unavoidable when one person can
generate more implementation in a day than they could read in a month.

Understanding has a question and a boundary. An engineer understands enough
to make a particular decision when they can name the relevant concepts,
trace the evidence, predict the consequences that matter, and recognize what
would prove their account wrong.

## Three kinds of agency

The word *agent* blurs three capacities. Operational agency is the ability
to act: search, edit, execute, deploy, continue. Coding agents have it in
abundance. Epistemic agency is the ability to find out: to answer a
consequential question about the system, distinguish observation from
inference, and design the next experiment when the answer is unknown. An LLM
contributes search and hypotheses; the surrounding tools determine whether
the hypotheses can be checked. Normative agency is the authority to decide
what ought to matter: which behavior is acceptable, whose interests count,
which promise may be broken.

Give a capable agent room to exercise the first. Use it to extend the
second. Do not hand it the third merely because nobody noticed the decision
being made.

## Begin with a question, not a summary

“Explain this repository” invites a plausible table of contents. Begin with a
question that has a consequence. Which path can charge the same order twice?
What becomes durable before this response is returned? Why did the
JavaScript consume this random number before the C did?

Sillito, Murphy, and De Volder watched programmers doing real change tasks
and cataloged 44 recurring questions. They advance in stages: find an initial
focus, expand from it, understand a relevant subgraph, and reason about
effects across subgraphs. “Where is this behavior implemented?” leads to
“What calls this?” and finally to “Will this change completely solve the
problem?”[^questions] It is a search process, not a list of facts to
memorize, and the way to move through it is to alternate deliberately
between evidence and explanation. Browsing without a hypothesis is trapped in
foraging. Diagramming without evidence is trapped in storytelling.

The unit of reading is a slice. Start at an observation, such as a failed
invariant or a wrong field, and follow data and control backward to the
decisions that could affect it and forward to the consequences it can
produce. Weiser formalized this as program slicing: given a program point
and a set of variables, remove every statement that cannot affect those
variables there.[^slicing] Every slice is relative to its criterion. There
is no single relevant subset of a program. A practical slice combines static
references, a dynamic trace from one reproducible run, the commits that
introduced the lines, and the owners and tests attached to them. A call
graph says what may be reached under its assumptions; a trace says what was
reached once. Neither should be presented as “the path.”

## Keep a claim ledger

Understanding becomes transferable when the investigation leaves a small
structured artifact. For each consequential claim, record its status,
its evidence, its counterevidence or gap, and the next experiment:

| Claim | Status | Evidence | Gap | Next experiment |
|---|---|---|---|---|
| retries cannot duplicate a charge | uncertain | unique index on `charge_key` | fallback path omits key | replay a timeout on the fallback |
| response implies durable commit | supported | commit precedes send in trace 84 | async error path untraced | inject a log-write failure |

Ask the agent to maintain this ledger while it investigates, with links to
symbols, traces, and commands, and with a statement of what each artifact
establishes. An accurate citation to a function does not establish that the
function runs. A passing test does not establish that its assertion covers
the claim. Before an experiment, write the competing predictions. If the
observation would be compatible with every explanation, it is not yet an
experiment.

Reading scales poorly when the same question recurs. Read narrowly until you
find the latent fact that matters, then make the system report it. In the
NetHack port, inspecting final screens was not enough, so the session viewer
put keystrokes, the C and JavaScript random-call profiles, screen
differences, and board state on one scrubbable timeline. A person could
inspect one failure and an agent could use the same representation across
hundreds of sessions.[^teleport-tooling] At repository scale the same principle
becomes infrastructure. Meta's Glean indexes typed facts about definitions,
references, and types under a schema per language, so that an exact query
for every reference to a function returns in about a millisecond.[^glean] A
compiler index, a code-search service, a trace store, and an ownership map
are not conveniences around the real code. They are the means through which
people and agents can govern it.

## Know when to stop

Complete comprehension is neither possible nor necessary. Stop when the
pending decision has a defensible boundary: the claim and its consequence
are explicit, the relevant slice is identified, the explanation predicts the
cases that matter, the important alternatives have been tested or bounded,
and the remaining unknowns are written down with owners. Do not stop because
the agent produced a coherent narrative. Do not continue merely because more
code exists.

If a critical question cannot be bounded, the finding may be architectural:
nobody owns the concept, the relevant effect has no observation point, or
several incompatible theories are active at once. Understanding is
distributed. The payments engineer need not hold the storage engineer's
theory. The dangerous state is not that no one understands everything. It
is that a consequential question has no path to an answer.

## Source notes

[^questions]: Jonathan Sillito, Gail C. Murphy, and Kris De Volder,
    [“Questions Programmers Ask During Software Evolution
    Tasks”](https://citeseerx.ist.psu.edu/document?doi=3dda5d9a5e4eb27760e8a4a381a1057ce0ba7d65&repid=rep1&type=pdf),
    FSE 2006.

[^slicing]: Mark Weiser, [“Program
    Slicing”](https://courses.cs.washington.edu/courses/cse503/11au/readings/weiser-slicing-icse81.pdf),
    ICSE 1981.

[^teleport-tooling]: David Bau, [“The Teleport
    Contest”](https://mazesofmenace.ai/announcement/), 2026, “Invest in
    Human-AI Tooling.”

[^glean]: Simon Marlow, [“Indexing Code at Scale with
    Glean”](https://engineering.fb.com/2024/12/19/developer-tools/glean-open-source-code-indexing/),
    Meta Engineering, 2024.
