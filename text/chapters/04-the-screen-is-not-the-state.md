# Chapter 4: The Screen Is Not the State

A pony bites a zombie. The zombie disappears. The pony moves into its
square.

Two JavaScript ports of NetHack draw exactly this sequence. Both print the
same combat messages and the same 80-by-24 screen as the original C game. If
the screen is the test, both are correct.

Inside, they have done different things. One port rolls damage, subtracts it
from the zombie's hit points, kills the zombie when they reach zero, and
raises the pony's maximum hit points as a consequence of the kill. The other
recognizes this particular saddled-pony situation, consumes two random
numbers without using their values, prints the expected messages, and
removes the zombie directly from the monster list. The zombie vanishes with
two hit points remaining. The pony never grows.[^zombies]

The screen does not reveal the difference. A later fight will.

## Observation is a projection

An execution contains far more facts than any test, log, or person can see.
We choose a view. In the notation of Chapter 2, an observation is
\(o = \pi(\tau)\), and two executions are indistinguishable to an observer
when \(\pi(\tau_1) = \pi(\tau_2)\). That equality does not say the executions
are equal. It says this observer cannot tell them apart.

For the pony fight, the screen projection puts the two ports in the same
class. A projection that includes monster identity and hit points separates
them. Neither is universally right. The screen is the right place to judge
whether the player saw the right glyph and the wrong place to judge whether
combat state was updated. The useful question is never “is the system
observable?” It is “observable enough to decide which claim?”

Control theory gave the word a precise meaning: a sensor is worth adding only
if it distinguishes states the existing sensors cannot.[^kalman] That is the
whole lesson. Observability is not a synonym for collecting a lot of data.

## Choose observations from failure hypotheses

“Log what's important” is advice without a method. Importance becomes clear
when you say how a claim could be false while the visible output still looks
fine.

Suppose the claim is that each accepted payment is applied exactly once. It
could fail because the request was admitted twice under different
identifiers, because a retry repeated the side effect, because the ledger
committed but the workflow recorded failure, or because the response was
lost after the commit and the client retried. Each hypothesis names an
observation: a stable payment identity, an attempt number, the ledger
transaction identity, the commit outcome, the reason for a retry. A CPU
graph answers none of these. A million unstructured log lines might contain
the answer without providing it.

So the procedure is: state the claim, list the ways it could be false
invisibly, find the earliest point at which the good and bad histories
differ, and instrument that point at a stable boundary. The first version
will be incomplete. Each incident reveals a distinction that was missing, and
the lesson should become instrumentation rather than remain in one
engineer's memory.

## The oracle that saw the zombie

The Teleport contest scored JavaScript ports of NetHack by replaying recorded
keystrokes and comparing each screen against the C reference. The screen
oracle is strong: 1,920 character cells at every input, exact, and directly
tied to what a player sees. The shallow port passed it anyway, and not by
accident. The agent that wrote it had received a screen mismatch, changed
code, and watched the score improve. A special mode for a saddled pony,
unused dice rolls to keep the random stream aligned, and a forced death
message were all effective moves under that measurement.

Another contestant, Owen Lockwood, changed what the agent could see. He
patched the C recorder to emit hidden game state after every keystroke:
monster identity, position, hit points, tameness, fear. He made his port
emit the same representation, and wrote a comparator that reported the first
entity and field that differed, with the nearby C call site. At step 42,
after the zombie vanished, the richer view showed this:

| State | Original C | Causal port | Screen-fitting port |
|---|---:|---:|---:|
| Pony hit points | 7/8 | 7/8 | 7/7 |
| Zombie final state | killed at 0/2 | killed at 0/2 | removed at 2/2 |

The same visible result now belonged to two distinguishable histories. The
agent working on the causal port did not need to be told in prose to write
general combat code. Its environment rejected the broken state the moment
it appeared. In another session, a grid error stayed invisible on the screen
for sixty keystrokes; the state comparison kept it visible at every step.

This does not prove Lockwood's port correct. The instrumentation observed a
chosen subset of the game, and an unobserved field could still hide a
shortcut. What it demonstrates is a process. Code review found a semantic
fact that mattered. The reference and the port learned to report it. Every
later agent inherited the lesson. The scalable unit of review was not
130,000 lines of generated code. It was the observation contract, which was
small enough to read.

## Data that nobody made consequential

An observation can exist and still fail to function as evidence.

In 2012, Knight Capital deployed new order-routing code to seven of eight
servers. The eighth kept old code behind a repurposed flag. When the market
opened, that server emitted child orders after their parents had already
filled, and in forty-five minutes the firm sent millions of orders and lost
more than $460 million.[^knight] Before the market opened, an internal
system had generated ninety-seven email messages naming the disabled
feature. The messages were caused by the failed deployment and arrived in
real time. Nobody had designed them as alerts, and nobody read them.

The system was producing data. It was not observable for the decision that
mattered. The SEC order lists what was missing: no comparison of orders
leaving the router against orders entering it, no automatic exposure limit,
a position monitor that did not display the limit a human needed to
interpret it. An email is weak instrumentation when nobody owns a response.
A dashboard is weak when it omits the number needed to read it. A perfectly
computed limit is weak when it cannot stop the thing it constrains.

The pony's maximum hit points deserved a name because later behavior
depended on them. Knight's aggregate exposure deserved a name, a visible
limit, an owner, and the power to halt new orders. Deciding what deserves a
name is the work.

## Source notes

[^zombies]: David Bau, [“Hunting
    Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html),
    2026, which documents Teleport session 0103, both implementations, and
    Lockwood's oracle.

[^kalman]: R. E. Kalman, “Contributions to the Theory of Optimal Control,”
    *Boletín de la Sociedad Matemática Mexicana* 5, 1960. The chapter borrows
    the input/state/output framing, not the linear-system rank test.

[^knight]: U.S. Securities and Exchange Commission, [*In the Matter of Knight
    Capital Americas
    LLC*](https://www.sec.gov/files/litigation/admin/2013/34-70694.pdf),
    Release No. 70694, October 16, 2013, paragraphs 15–27.
