# Chapter 16: Understanding Without Reading Everything

No engineer understands a large system by holding all its code in mind.
This was true before LLMs. It becomes unavoidable when one person can
generate more implementation in a day than they could read in a month.
Understanding has a question and a boundary. It is enough when an engineer
can trace the evidence, predict the relevant consequences, and say what would
prove the account wrong.

## Three kinds of agency

The word *agent* blurs three capacities. Operational agency is the ability to
act. Epistemic agency is the ability to find out by separating observation
from inference and designing an experiment. Normative agency is the authority
to decide what matters, whose interests count, and which promise may break.

Coding agents have abundant operational agency. Their tools can extend
epistemic agency. Neither grants normative authority.

## Begin with a question, not a summary

“Explain this repository” invites a plausible table of contents. Begin with a
question that has a consequence. Which path can charge the same order twice?
What becomes durable before this response is returned? Why did the
JavaScript consume this random number before the C did?

Those questions give us somewhere to start and a reason to stop. A summary
has neither boundary. A question turns reading into an investigation.

Sillito, Murphy, and De Volder cataloged 44 questions programmers ask during
change tasks. “Where is this implemented?” leads to “What calls this?” and
then “Will this change solve the problem?”[^questions] Understanding advances
between evidence and explanation. Browsing without a hypothesis becomes
foraging. Diagramming without evidence becomes storytelling.

The unit of reading is a slice. From a failed invariant or wrong field, it
follows causes backward and consequences forward. Weiser defined a program
slice by a point and variables, removing statements that cannot affect them
there.[^slicing]

Static references show what may run. A dynamic trace shows what ran once.
Neither alone is “the path.” I want both views, plus the commits, tests, and
owners attached to the slice. Each answers a different question about how
this behavior came to exist and who can change it.

## Keep a claim ledger

Understanding becomes transferable when the investigation leaves a small
structured artifact. For each consequential claim, record its status,
its evidence, its counterevidence or gap, and the next experiment:

| Claim | Status | Evidence | Gap | Next experiment |
|---|---|---|---|---|
| retries cannot duplicate a charge | uncertain | unique index on `charge_key` | fallback path omits key | replay a timeout on the fallback |
| response implies durable commit | supported | commit precedes send in trace 84 | async error path untraced | inject a log-write failure |

An accurate citation to a function does not establish that the function
runs, and a passing test does not establish that its assertion covers the
claim. An experiment needs competing predictions. An observation compatible
with every explanation decides nothing.

In my NetHack port, final screens were insufficient. The session viewer put
keystrokes, C and JavaScript random calls, screen differences, and board
state on one timeline.[^teleport-tooling] One representation served a person
studying one failure and agents studying hundreds. Meta's Glean does this at
repository scale by indexing typed facts about definitions, references, and
types.[^glean] Such indexes are part of how people govern the code.

I could scrub to one disagreement and show an agent the same evidence I was
seeing. The tool expanded our shared understanding without asking either of
us to read the whole port.

## Know when to stop

Complete comprehension is neither possible nor necessary. A decision has a
defensible boundary when its claim, consequence, slice, alternatives, and
remaining unknowns are explicit. A coherent narrative does not supply that
boundary. More unread code does not erase it.

This is the stopping rule I care about. We stop because the decision is
supported, not because the agent sounds finished or because the repository
has run out of files. The boundary is the reason to stop.

An unbounded question may reveal an architectural fault: no owner, no
observation point, or incompatible theories. Understanding can be
distributed. The dangerous state is a consequential question with no path
to an answer.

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
