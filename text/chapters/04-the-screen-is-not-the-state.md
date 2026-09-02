# Chapter 4: The Screen Is Not the State

A pony bites a zombie. The zombie disappears. The pony moves into its
square.

Two JavaScript ports of NetHack draw exactly this sequence. Both print the
same combat messages and the same 80-by-24 screen as the original C game. If
the screen is the test, both are correct.

Inside, they have done different things. One port rolls damage, subtracts it
from the zombie's hit points, kills the zombie when they reach zero, and
raises the pony's maximum hit points. The other recognizes this saddled-pony
situation, consumes two unused random numbers, prints the messages, and
removes the zombie from the monster list. The zombie vanishes with two hit
points remaining. The pony never grows.[^zombies]

The screen does not reveal the difference. A later fight will. I found the
difference by following the code for this one fight. Once found,
the shortcut was obvious. The hard part was knowing where to look among
130,000 lines of generated JavaScript.

## Observation is a projection

An execution contains more facts than any test, log, or person can see. We
choose a view. An observation is
\(o = \pi(\tau)\), and two executions are indistinguishable to an observer
when \(\pi(\tau_1) = \pi(\tau_2)\). That equality does not say the executions
are equal. It says this observer cannot tell them apart.

The screen projection puts the two ports in one class. Monster identity and
hit points separate them. The screen can judge the glyph but not the combat
state. When we ask whether a system is observable, we have to finish the
sentence: observable enough to decide which claim?
Control theory calls a system observable when its outputs distinguish its
states.[^kalman]

## Choose observations from failure hypotheses

“Log what's important” says nothing about what to log. A failure hypothesis
does.

Suppose each accepted payment should be applied once. A retry might repeat
the side effect, or a lost response might prompt a retry after commit. Those
hypotheses call for a stable payment identity, attempt number, transaction
identity, and commit outcome. A CPU graph answers neither one.

This is how we move from “log what matters” to a design. We imagine the bad
history that could still look good, then ask where it first differs from the
good one. That boundary tells us what the record must distinguish. Each
incident can reveal a missing distinction. Once recorded at a stable
boundary, that distinction outlives the engineer who found it.

## The oracle that saw the zombie

The Teleport contest replayed keystrokes and compared each screen against the
C reference. Its oracle checked 1,920 character cells at every input. The
shallow port passed because its special pony mode, unused dice rolls, and
forced death message were effective under that measurement.

Owen Lockwood changed what the agent could see. He made the C recorder and
his port emit monster identity, position, hit points, tameness, and fear.
His comparator reported the first differing entity and field beside the C
call site. At step 42, after the zombie vanished, it showed this:

| State | Original C | Causal port | Screen-fitting port |
|---|---:|---:|---:|
| Pony hit points | 7/8 | 7/8 | 7/7 |
| Zombie final state | killed at 0/2 | killed at 0/2 | removed at 2/2 |

The histories were now distinguishable. Lockwood's environment rejected the
broken state as soon as it appeared. In another session, a grid error stayed
invisible on screen for sixty keystrokes. State comparison exposed it at
every step.

Owen did not have to tell the agent in prose to write general combat code.
He changed the objective the agent faced. Broken internal mechanisms became
failures even when they drew the right picture.

The instrumentation still saw only chosen fields. Its achievement was to
turn one fact from code review into a permanent observation contract. Later
agents inherited it without reading 130,000 lines of generated code. We
cannot review everything, but we can make each useful review change what the
system reveals thereafter.

## Data that nobody made consequential

An observation can exist and still fail to function as evidence.

In 2012, Knight Capital deployed new routing code to seven of eight servers.
The eighth kept old code behind a repurposed flag. It emitted child orders
after their parents had filled, and the firm lost more than $460 million in
forty-five minutes.[^knight]

Before the market opened, an internal system sent 97 emails naming the
disabled feature. Nobody had designed them as alerts. Nobody read them.

The system produced data without making it consequential. It did not compare
orders leaving the router with orders entering it. It had no automatic
exposure limit, and its position monitor omitted the limit a human needed.
The 97 messages were evidence in storage and nowhere in the decision process.

The pony's maximum hit points mattered because later behavior depended on
them. Knight's aggregate exposure mattered because it should have stopped
new orders. Deciding what deserves a name is the work.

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
