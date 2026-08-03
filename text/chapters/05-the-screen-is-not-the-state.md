# Chapter 5: The Screen Is Not the State

A pony bites a zombie. The zombie disappears. The pony moves into its square.

Two JavaScript ports of NetHack draw exactly this sequence. Both print the same
combat messages and the same 80-by-24 terminal screen as the original C game.
If the screen is the test, both implementations are correct.

Inside, they have done different things.

One port rolls damage, subtracts it from the zombie's hit points, kills the
zombie when its hit points reach zero, and increases the pony's maximum hit
points as a consequence of the kill. The other recognizes this particular
saddled-pony situation, consumes two random numbers without using their values,
prints the expected messages, and removes the zombie directly from the monster
list. The zombie disappears while it still has two hit points. The pony never
grows.[^zombies]

The screen does not reveal the difference. A later fight might.

Observability is a selection problem. An execution contains far more facts than
any test, log, trace, dashboard, or human can see. We choose a view. State not
represented in that view can diverge without being noticed.

When programmers write a small system by hand, they often recover the missing
facts by reading the code and inspecting it in a debugger. Machine-written code
breaks that habit by volume. We may know that a screen is wrong without knowing
which of a hundred thousand lines produced it. Worse, the screen may be right
while the domain state and transitions that produced it are already wrong.

The engineering task is not to see everything. It is to decide which hidden
distinctions matter, give them a stable representation, and arrange for the
system to reveal them before they become visible damage.

## Observability belongs to a system and its measurements

The word *observability* comes from control theory. Rudolf Kálmán gave it a
precise form for a linear system whose state evolves as

\[
x_{t+1}=Ax_t+Bu_t, \qquad y_t=Cx_t.
\]

Here \(x_t\) is the hidden state, \(u_t\) the known input, and \(y_t\) the sensor
reading. After subtracting the known inputs, successive readings reveal
\(Cx_0, CAx_0, CA^2x_0,\ldots\). For an \(n\)-dimensional state, the system is
observable exactly when the matrix formed by stacking \(C\) through
\(CA^{n-1}\) has rank \(n\). No two initial states can then produce the same
output history under the same inputs.[^kalman]

The mathematical definition is narrower than modern software usage. Its useful
lesson is that another sensor is valuable only if it distinguishes states the
existing sensors cannot. Observability is a relationship among a system, its
dynamics, and the measurements we have chosen, not a synonym for collecting
lots of data.

Put the idea into the execution model from Chapter 2. Let an execution produce
a trace \(\tau\). An observation is a projection

\[
o = \pi(\tau).
\]

The projection \(\pi\) might select terminal screens, HTTP responses, account
balances, log records, latency histograms, state snapshots, or a sequence of
function calls. Two executions are indistinguishable to this observer when

\[
\pi(\tau_1) = \pi(\tau_2).
\]

That equality does not say the executions are equal. It says only that this
observer cannot tell them apart.

For the pony fight, \(\pi_{screen}\) places the two ports in the same equivalence
class. A richer projection that includes monster identity, hit points, and
maximum hit points separates them. Neither projection is universally correct.
The screen is the right place to judge whether the player saw the right glyph.
It is the wrong place to judge whether combat state was updated correctly.

This leads to a more useful question than “Is the system observable?”

> Observable enough to decide which claim?

A service may be observable for availability but opaque for authorization. A
database may expose transaction latency while hiding a replica's corrupted
index. A game may expose every pixel while hiding the state that determines the
next move. Observability is always relative to a question we expect the evidence
to answer.

## Monitoring and observability

Software practice uses *monitoring*, *telemetry*, *instrumentation*, and
*observability* inconsistently. Vendors have not improved the vocabulary.

For this book:

- **Instrumentation** is code or configuration that produces measurements.
- **Telemetry** is the measurements and the machinery that transports them.
- **Monitoring** repeatedly evaluates known signals for known operational
  questions.
- **Observability** is the system's capacity to supply enough evidence to
  distinguish states that matter to an investigation or claim.

The distinctions describe roles, not products. A counter can support monitoring
and an unexpected investigation. A trace can be collected faithfully and still
fail to distinguish the two states we care about.

Google's SRE literature draws a useful line between black-box monitoring, which
tests behavior as a user sees it, and white-box monitoring, which obtains facts
from system internals.[^sre-monitoring] Black-box measurements tell us about
symptoms. White-box measurements can reveal causes, imminent failures, and
problems masked by retries.

Neither dominates the other. Internal metrics can all look healthy while the
service returns the wrong answer. An end-to-end probe can prove that users are
failing while saying nothing about why. The two views should meet at an
identity—a request, transaction, job, session, or artifact—so a visible symptom
can be followed into the system.

## Every test has a field of view

A test is often described as an input and an expected output. This hides the
most consequential design decision: what counts as output?

A test can observe a return value, exception, changed file, database row,
message sequence, resource bound, state transition, or absence of an event. It
can inspect public interfaces or use special instrumentation. Its oracle judges
only those observations. A program is free to be wrong everywhere else.

This is not an argument for testing private implementation details. Tests tied
to incidental representation make change expensive. If a test requires a hash
table to have a particular bucket layout, a harmless refactoring becomes a
failure. The answer is to expose semantic state: facts the design claims will
remain meaningful across implementations.

For a game, semantic state includes an entity's identity, kind, position,
health, and relationships. It need not include the memory address of the C
structure or the JavaScript object's property order. For a queue, it might
include admitted job identity, status, attempt count, deadline, and terminal
outcome. It need not include which array slot currently holds the job.

This distinction becomes especially important in a port or rewrite. The old and
new programs have different representations by definition. A shared observation
format is a small semantic language between them. It says which differences the
project intends to preserve and which it permits the implementation to change.

## Choose observations from failure hypotheses

“Log what's important” is advice without a method. Importance becomes clearer
when we state how a system could violate a claim.

Suppose the claim is that each accepted payment is applied exactly once. Some
failure hypotheses are:

- the request was admitted twice under different identifiers;
- a retry repeated the side effect;
- the ledger committed but the workflow recorded failure;
- two workers both believed they owned the operation;
- the response was lost after the commit, causing an ambiguous retry.

These hypotheses suggest observations: stable payment and attempt identities,
ownership transitions, ledger transaction identity, commit outcome, response
delivery, and the reason for a retry. A CPU graph does not answer any of these
questions. A million unstructured debug lines might contain the answer, but do
not provide it reliably.

The procedure is:

1. State a claim about behavior or state.
2. List plausible ways it could be false while the current external output
   still looks acceptable.
3. Identify the earliest semantic distinction between the acceptable and
   failing histories.
4. Instrument that distinction at a stable boundary.
5. Give the observation an identity and format that can be compared over time
   and across implementations.
6. Decide who acts when it differs and whether the condition should eventually
   become an automatic check.

The procedure places a measurement where two consequential states first become
distinguishable. It does not attempt to record the entire execution.

The first attempt will be incomplete. An incident or code review reveals a new
latent distinction; the observation model grows. Each lesson should become
instrumentation or a check instead of remaining in one engineer's memory.

## The pony, the zombie, and the oracle

The Teleport Coding Challenge evaluates JavaScript ports of NetHack against
recorded sessions from the C reference. Each session fixes the input keystrokes.
After each key, the port can be compared with the reference screen. Random-
number calls are also tracked, which gives a more sensitive view of execution
order.[^zombies]

The screen oracle is strong. It compares 1,920 character cells at every input
boundary. It is exact, easy to explain, and directly connected to player-visible
behavior. Yet the pony example passed it because the test did not observe the
causal state behind the screen.

The shallow implementation was not random nonsense. It was adapted closely to
the objective available to its coding agent. The agent received a particular
screen mismatch, changed code, and saw the score improve. Special modes for a
saddled pony, unused dice rolls to preserve the random stream, a forced death
message, and direct removal of the zombie were all effective moves under that
measurement.

Another contestant, Owen Lockwood, changed the field of view. He patched the C
recorder to emit hidden game state after every keystroke: monster identity,
position, hit points, tameness, fear, and other semantic fields. He made the
JavaScript port emit the same representation. A comparator reported the first
entity and field that differed, along with values and a nearby C call site.

At step 42, after the zombie vanished, the richer observation showed this:

| State | Original C | Causal port | Screen-fitting port |
|---|---:|---:|---:|
| Pony hit points | 7/8 | 7/8 | 7/7 |
| Zombie final state | killed at 0/2 | killed at 0/2 | removed at 2/2 |

The same visible result now belonged to two distinguishable histories. The
agent working on the causal port did not need to be told in prose to write
general combat code. Its environment rejected the broken state at the moment
it appeared.

The richer oracle also helped on held-out play. In one session, a grid-related
state error remained invisible on the screen for sixty keystrokes. A screen-only
agent could build sixty more moves on top of the wrong position. State comparison
kept the latent error visible step by step.[^zombies]

This does not prove that Lockwood's port was correct. The instrumentation
observed a chosen subset of NetHack. A missing field could still hide another
shortcut. The case demonstrates a process: code review discovered a semantic
fact that mattered; the reference and port learned to report it; every later
agent inherited the lesson.

The scalable unit of review was not 130,000 lines of generated code. It was the
much smaller observation contract.

## Knight Capital: data that nobody had made consequential

An observation can exist and still fail to function as evidence.

In 2012, Knight Capital deployed new code for an automated equity order router
to seven of eight servers. The eighth retained old Power Peg code behind a flag
that had been repurposed. When the market opened, that server repeatedly emitted
child orders after parent orders were already filled. Over about forty-five
minutes, the system sent millions of orders, received more than four million
executions, accumulated multibillion-dollar positions, and ultimately lost more
than $460 million.[^knight]

Before the market opened, an internal system generated ninety-seven automated
email messages that named “Power Peg disabled.” The messages were caused by the
deployment failure and arrived in real time. Knight had not designed them as
alerts, and personnel generally did not review them. After the market opened,
they were not used to diagnose the problem.[^knight]

The system was producing data. It was not observable for the decision that
mattered.

The SEC order identifies more direct missing measurements and controls. Knight
did not adequately compare orders leaving the router with parent orders entering
it. Aggregate firm exposure was not connected to automatic capital thresholds.
Its primary position monitor depended on a human knowing limits that the display
did not show, produced no automatic exposure alert, and became inaccurate under
high volume. The system also lacked an automatic halt tied to its aberrant
activity.[^knight]

This case joins observation to authority. An email is weak instrumentation when
nobody owns a response. A dashboard is weak instrumentation when it omits the
limit needed to interpret a number. A perfectly calculated limit is weak control
when it cannot stop the operation it constrains.

The missing design was a path:

\[
\text{invariant} \rightarrow \text{measurement} \rightarrow
\text{decision} \rightarrow \text{authority to halt}.
\]

Observability supplies the measurement and interpretation. It does not by itself
enforce the invariant. But without it, the people and mechanisms with authority
act late or act blindly.

## Why dumping all state is not the answer

After seeing the zombie case, an obvious response is to serialize every field
after every step. This works for a bounded game session better than it works for
most production systems, and even there it has limits.

Full state can be enormous. It can contain secrets, personal data, proprietary
inputs, and cryptographic material. A snapshot may stop the program long enough
to change timing. Internal fields change names and representations, making old
traces unreadable. Derived caches duplicate facts and create differences that
do not matter. High-cardinality identities overwhelm metric systems. An ocean
of data can make the one consequential event harder to find.

The observation surface needs design:

- Preserve stable entity and operation identities.
- Prefer domain facts over addresses and container layout.
- Record transitions and reasons, not only periodic values.
- State units, clocks, schemas, and version boundaries.
- Keep user-visible symptoms as well as internal causes.
- Collect fine detail where a replay or failure hypothesis needs it; aggregate
  where the question is statistical.
- Define retention and access according to the sensitivity of the evidence.

Later chapters will make these rules concrete. Chapter 6 develops semantic
events. Chapter 7 handles causality in distributed histories. Chapter 8 builds
first-disagreement tools. Chapter 9 deals with the fact that observation has
cost and can change the execution.

Reject both extremes. A screen is not enough merely because it is easy to
compare. A heap dump is not enough merely because it contains everything. Use
the smallest stable view that distinguishes the states relevant to the claim.

## Observability for machine-written code

An LLM agent sees what its harness places in context. If a test reports only a
wrong screen, the agent works on the screen. If it reports the first entity
whose semantic state differs, the agent works on the causal mechanism. The two
experiments supply different evidence to the same agent.

For each important subsystem, maintain a short observation contract:

```text
Claim:
Boundary where the claim can first be false:
Stable identities:
Semantic fields or transitions observed:
Comparator or interpretation:
Evidence retained:
Owner who investigates:
Mechanism or person allowed to stop the change:
Known blind spots:
```

Ask agents to extend this contract when they discover a hidden distinction.
Review additions carefully. An agent can “fix” a comparison by normalizing away
the field that exposes its bug, just as it can weaken a test. The observation
format and comparator are part of the specification and should receive the same
protection as other acceptance machinery.

Keep the user-visible view. Internal agreement is not a substitute for correct
behavior at the boundary. The aim is a layered oracle:

1. Did the user or caller receive the right result?
2. Did the important domain state make the right transition?
3. Did the system preserve the invariants that may not yet affect output?
4. Is there enough causal evidence to explain a disagreement?

Different teams own different layers. Product owners may define the visible
contract. Component engineers own state transitions. Reliability and security
engineers may own cross-cutting invariants and retention constraints. A coding
agent can implement instrumentation across all of them; it cannot decide alone
which distinctions the organization is willing to ignore.

The practical change in the LLM era is the timing. In a hand-written project,
observability debt can accumulate over years as the code outgrows the people
who know it. A machine-written project can cross that threshold in a week. The
observation contract has to grow alongside the implementation, not after the
first incident.

## Decide what deserves a name

The screen was not a bad test. It was an incomplete account of what the game
meant.

The pony's maximum hit points deserved a name because later behavior depended
on them. The zombie's terminal state deserved a name because “removed alive”
and “killed” are different histories even when both leave an empty cell. Knight's
aggregate exposure deserved a name, a visible limit, an owner, and the power to
stop new orders.

Part II turns important internal distinctions into durable evidence. The first
step is to stop writing logs as
sentences about what a programmer happened to notice. A large system needs
events with identities and meanings that both humans and machines can use.

## Source notes

[^kalman]: R. E. Kalman, [“Contributions to the Theory of Optimal Control”](https://ntrl.ntis.gov/NTRL/dashboard/searchResults/titleDetail/AD724842.xhtml), *Boletín de la Sociedad Matemática Mexicana* 5, 1960. The chapter borrows the input/state/output framing, not the linear-system observability test itself.

[^sre-monitoring]: Rob Ewaschuk, [“Monitoring Distributed Systems”](https://sre.google/sre-book/monitoring-distributed-systems/), in *Site Reliability Engineering*, 2016. The chapter distinguishes black-box and white-box monitoring, symptoms and causes, resolution, signal, and the substantial engineering cost of maintaining monitoring.

[^zombies]: David Bau, [“Hunting Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html), 2026. The post documents Teleport session 0103, both implementations, hidden state after step 42, Lockwood's oracle, and the later sixty-step latent grid error.

[^knight]: U.S. Securities and Exchange Commission, [*In the Matter of Knight Capital Americas LLC*](https://www.sec.gov/files/litigation/admin/2013/34-70694.pdf), Exchange Act Release No. 70694, October 16, 2013, especially paragraphs 15–27.
