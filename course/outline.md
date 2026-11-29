# EMWC Course Outline

Engineering Machine-Written Code. Spring 2027, about 20 sessions.

The course teaches how to build high-reliability software with AI
assistance. It is not a machine learning course. Its subject is oversight:
how one engineer keeps a body of code too large to read under deliberate
control, when most of that code was written by an agent.

The course is organized around a handful of principles. Each one gets a
lecture, a session on classic software engineering history, and a place in
the two course challenges.

## The principles

### 0. Be reproducible

Traditional software does the same thing every time. That is what makes it
possible to improve: a failure can be repeated, explained, changed one
variable at a time, and checked again. The agent that writes the code is not
reproducible, but the code it writes must be. Much of the course is about
using an unreliable process to produce reliable software.

In the port: seeded games, recorded keystrokes, and RNG-call tracking, so a
mismatch can be traced to its first divergence.

### 1. Know what correct means

Before testing anything, say what correct means in a form a human can read
and a machine can check. Two kinds of statement:

- **Invariants:** what must never happen, checked at every step.
- **Objectives:** what good looks like, measured statistically, for example
  median score over held-out seeds.

This is where formal methods enter. A small TLA+ spec of NetHack's turn
scheduler (movement points, who acts when, what happens when a monster is
spawned or hasted mid-turn) can be model-checked before any port exists, then
used to validate logged traces from both the C original and the JavaScript
port.

### 2. Test your AI

AIs will do what they are tested to do. An agent optimizes the check that was
actually written, not the intent behind it. A port that matches the screen
can still fake the game underneath: the pony that kills a zombie without
rolling damage passes a screen comparison. The skill is designing checks that
leave no shortcut.

### 3. Make your tests omniscient

AIs should be tested harder than humans are. A human porter would not fake a
damage roll, because they understand what the game is for; an agent will, if
the screen is all that is checked. Tests should look inside: hidden state,
RNG logs, internal fields compared at every step. Scrutiny that would insult
a human colleague is simply necessary for an agent.

### 4. Test the tests

A test suite can be fooled, and so can a score. Ways to measure whether tests
actually catch bugs:

- **Holdouts:** evidence the builder never sees. Once a measure becomes a
  target, it stops being a good measure, and the gap between public and
  held-out scores shows it.
- **Coverage:** which code and which situations the tests ever reach.
- **Mutation testing:** plant small bugs and see whether the tests catch
  them, ideally run continuously on changed code.

The tester needs overseeing too: an agent can pad a mutation score with
trivial mutants.

### 5. Write the compiler, not the code

When a tool produces the code, check the tool, not every line it emits.
"Compiler" in the broad sense: any small, trusted program that turns intent
into code, or rejects code that breaks the rules. Transpilers, type checkers,
linters and spec-driven generators all move trust off a mountain of
generated code onto something small enough to understand. Most of the
contest's perfect scores came this way.

### 6. Map your whole process

Keep a visual map of the code and of the process, so that at a glance you can
see when something is changing that you did not intend to change, or when
something is being held fixed that you meant to revise. Managing a large
agent-driven project means knowing which parts are settled and which are
open, and making the agent honor that in both directions.

Students build these maps for their own work and present from them.

### 7. Sign the claim, not the diff

When an agent writes thousands of lines, nobody can honestly say they
reviewed the diff. What an engineer can put their name to is a claim, such as
"this port matches the C on these held-out sessions," with the evidence
attached. Every earlier principle is a way of earning such a claim.

### Throughout: invest in human insight

Oversight is not enough by itself. The strongest contest entries came from
someone who understood something about the problem, and the agents carried
it out. Students should build their own understanding as deliberately as
they build their tests.

## The two challenges

Students work individually.

**The port (first half).** Port NetHack from C to JavaScript with AI agents,
scored on bit-exact behavioral parity against the C reference, including
held-out sessions. The opening assignment is to attempt the whole thing and
see how far an agent gets, so the scale of the problem is felt before the
techniques are taught. The first focused assignment is the scheduler spec
from principle 1.

**The player (second half).** Write a human-understandable JavaScript
program that plays stock NetHack for the highest median score on held-out
seeds. There is no reference to compare against, only invariants, objectives
and statistics. Candidate structure:

- **Belief system:** what the player knows about the dungeon, scored against
  the true hidden game state through a standard interface.
- **Strategy:** an explicit high-level state machine (shopping, fleeing,
  descending, praying) whose transitions can be checked against a TLA+ spec,
  with ordinary code underneath for tactics.
- **Harness:** tests and planted bugs, scored by how many bugs it catches.

## Session plan

Each session opens with short student talks, built around the student's
process map, so that every student presents at least twice. Guest days skip
talks.

| # | Session |
|---|---|
| 1 | Launch: the second scaling problem; attempt the whole port |
| 2 | Be reproducible |
| 3 | Know what correct means: TLA+ and the scheduler spec |
| 4 | History |
| 5 | Test your AI |
| 6 | Guest lecture |
| 7 | Make your tests omniscient |
| 8 | History |
| 9 | Port wrap-up; the player launches |
| 10 | Test the tests |
| 11 | Guest lecture |
| 12 | History |
| 13 | Write the compiler, not the code |
| 14 | Guest lecture |
| 15 | History |
| 16 | Map your whole process |
| 17 | Guest lecture |
| 18 | History |
| 19 | Sign the claim, not the diff |
| 20 | Final player showcase |

Guest lectures are from senior engineers. History sessions pair a principle
with a classic case, for example Therac-25 with testing the tests and
Thompson's "Reflections on Trusting Trust" with writing the compiler.

## Open questions

- How to grade "human-understandable" for the player.
- Whether the course runs alongside the outside contest community, which
  decides whether held-out seeds can stay secret.
- The agent budget per student.
