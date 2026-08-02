# Chapter 8: The First Disagreement

A regression test says that two executions produced different final states.
One execution contains 700,000 events. The other contains 703,000. Their shared
prefix ends when a counter is incremented too soon, an object receives the
wrong identity, or one execution draws an extra random number. By the end,
almost every later state differs.

“Final states differ” is evidence of a bug. It is poor directions to the bug.

The final failure is often far from the first mistake. A wrong position changes
the next collision. That changes a branch, consumes a different random number,
and produces a different object. Soon the executions have little in common.
An LLM agent given the final diff will search the code near the visible symptom
and produce a plausible repair. Sometimes it will repair the symptom.

A much better diagnostic is the earliest point at which the executions make a
meaningfully different claim. At input step 913, both implementations agree on
every observed fact. During step 914 they receive the same input and random
values. At the boundary after the step, entity 27 has `hp=11` in the reference
and `hp=12` in the new implementation. Now there is a small piece of code to
investigate and a concrete transition to explain.

Finding this point is not merely a faster `diff`. We have to decide which
events correspond, which state is meaningful, and which differences are
permitted. The comparator is a specification of behavioral equivalence.

## Differential testing

The basic technique has a long history. Run two or more comparable systems on
the same input and treat a disagreement as a candidate failure. William
McKeeman described a mature version used for C compilers at Digital and Compaq
in 1998.[^mckeeman] A generator made programs, multiple compilers processed
them, and the harness separated timeouts, abnormal exits, and output
differences. It then reduced interesting programs so a developer could confront
a small case rather than a heap of random syntax.

No implementation had to predict the correct answer in advance. Agreement
supplied a provisional oracle. This makes differential testing especially
valuable for compilers, database engines, protocol implementations, numerical
libraries, file decoders, and ports: systems whose input language is large,
whose result is expensive to calculate by hand, and for which another
implementation exists.

Disagreement proves less than it first appears to prove. It tells us that the
systems are not equivalent under the comparator. It does not tell us which one
is wrong. Two implementations can share a bug. Three can share copied code or a
misread standard. Results may legitimately vary where a specification leaves
behavior undefined, implementation-defined, nondeterministic, approximate, or
outside its domain.

The reference therefore has a status, not an aura. It might be an old
implementation whose compatibility we promise to preserve. It might be an
executable specification, a second independently built implementation, or the
current production release. State what authority it has and where that
authority ends.

Differential testing also has an organizational advantage in an LLM project.
It judges behavior without requiring the judge to understand the generated
implementation. The builder can replace a subsystem, change languages, or
reorganize control flow while the comparator stays outside the change. That
independence makes it harder to satisfy the test by explaining away the code.

## Choose synchronization boundaries

Two executions rarely perform the same machine instructions. A C program and a
JavaScript port allocate differently, call different libraries, and organize
their functions differently. Aligning instruction 4,921 with instruction
4,921 is meaningless.

Compare at semantic boundaries both systems share:

- after each input command;
- at transaction begin, commit, and abort;
- before and after a protocol message is processed;
- at public API entry and return;
- after one simulation tick;
- at compiler phase boundaries;
- when a durable domain event is emitted.

A boundary should be frequent enough to localize a transition and stable
enough to survive implementation changes. Comparing only at program exit gives
wide search intervals. Comparing every assignment couples the implementations
so tightly that a harmless refactoring destroys alignment.

The best boundary often comes from the environment rather than the code. Both
versions of a game must accept the next keystroke. Both database engines must
finish a transaction. Both parsers must consume an input document. This point
creates a natural checkpoint where the input prefix is known and the state is
quiescent enough to describe.

When work is concurrent, a checkpoint needs the causal discipline from Chapter
6. Waiting for an arbitrary millisecond can compare different cuts through the
histories. Define whether outstanding messages and tasks are part of the state,
drain them under a deterministic scheduler, or record a consistent snapshot
that includes work in flight.

## Align identities, not positions

At a checkpoint, arrays and object graphs may still be laid out differently.
The third object in one heap need not be the third in another. Pointer values,
hash-table iteration order, generated temporary names, thread IDs, and database
row locations are usually implementation details.

Give comparable domain entities stable identities. An order keeps its order
ID. A game creature may need an identity assigned at creation and preserved
until death. A compiler node can be identified by its source span and semantic
role when generated node numbers are unstable. A network message needs a
logical message ID distinct from its delivery attempt.

Then canonicalize collections before comparing them. Sort entities by stable
identity. Represent maps as key-value sets rather than iteration sequences.
Normalize paths, line endings, encodings, and units only where the project has
declared those differences irrelevant.

This last restriction matters. Normalization is where inconvenient bugs go to
hide. If timestamps are ignored, a one-day expiration error becomes invisible.
If lists are sorted, an ordering guarantee can disappear. If floating-point
values receive a wide tolerance, accumulating numerical drift is accepted. For
each normalization rule, write the equivalence it asserts:

```text
temporary file roots do not affect behavior
map iteration order is not part of this API
timestamps may differ by at most the measured clock uncertainty
these monetary values must agree exactly in integer cents
```

Keep the raw records beside the normalized view. When a new failure hypothesis
appears, an engineer can revise the view without having destroyed the evidence.

## Compare facts in layers

A useful state comparison is rarely one giant serialization. Divide it into
layers that reflect different claims:

```text
execution       input position, RNG position, pending work
identity        which entities exist
structure       ownership, membership, location, links
domain state    balances, hit points, permissions, protocol phase
presentation    screen, response body, diagnostic text
resources       open handles, leases, queues, retained memory
```

The ordering is project-specific. The purpose is to keep one noisy difference
from obscuring a more informative one. If entity identity diverges, reporting
four hundred subsequent field mismatches is not useful. If the domain state
matches but presentation differs, the search should begin in rendering rather
than transaction logic.

Each field needs a comparison policy: exact equality, set equality, order-aware
sequence equality, bounded numeric error, partial order, or an explicit
projection that omits it. The report should name the policy. “Expected 0.3,
actual 0.30000000000000004 under exact comparison” reports a different failure
from “outside relative tolerance 1e-12.”

Report enough provenance to act:

```text
session       0103
input step    42
input         <space>  (dismiss message)
entity        monster:37  kobold zombie
field         hp
reference     0
candidate     2
last equal    step 41: hp=2
causal event  pony attack: bite, damage roll=2
reference at  mhitm.c:1174, monster death path
candidate at  combat.js:682, pony continuation
```

The last equal value and the transition inputs are often more useful than a
stack trace after the failure. Attach the artifact identities, seeds, schedule,
and replay command. A diagnostic that cannot be replayed is a rumor.

## What “first” means

The first observed disagreement is not necessarily the first wrong
instruction. It is the first difference exposed by the chosen observation
scheme.

A program may store a wrong cached value for twenty steps before the comparator
records that field. Two wrong calculations may temporarily cancel. A bad write
may corrupt an object that is not visited until later. The reference may itself
depart from the intended specification before the candidate does. Treat the
first disagreement as a narrowing boundary, not a proof of root cause.

Within that boundary, enrich the trace. Compare the inputs to the transition,
then the intermediate semantic events, then the outputs. If damage differs,
record attack selection, hit roll, damage roll, resistance, old hit points, and
new hit points. Stop when the causal inputs agree and the first computed fact
does not. This is a controlled refinement of observation, not a request to log
everything forever.

There are three common alignment failures:

1. **Insertion.** One implementation emits an extra event. A line-based diff
   makes every later event look different. Match by event type, entity, causal
   parent, and boundary before falling back to sequence.
2. **Identity drift.** One implementation assigns a different entity ID. Show
   the creation events and their parents; do not silently pair objects by
   current position.
3. **Control-flow drift.** The implementations consume different inputs or
   random values. Stop there. Comparing later state pretends the executions are
   still the same experiment.

Sometimes there is no unique alignment. Say so. A comparator that reports an
ambiguous match is more useful than one that quietly chooses the alignment
with the fewest differences.

## Hidden game state exposes a false port

The Teleport project supplies a compact example of the method at large scale.
The task was to reproduce NetHack's C behavior in JavaScript. The public
evaluation replayed fixed keystrokes and compared the 80-by-24 terminal after
each input. It also followed random-number calls. Those observations were
powerful, but they did not cover the game state hidden behind the screen.

In one recorded game, a pony bit a kobold zombie and destroyed it. Two ports
drew the correct screen. One went through general combat logic: it rolled
damage, reduced the zombie from two hit points to zero, removed the dead
creature, and increased the pony's maximum hit points from seven to eight. The
other had a special continuation for a saddled pony. It consumed two random
numbers without using their values, removed the zombie while it still had two
hit points, and left the pony at seven of seven. The visible aftermath
matched.[^ch07-zombies]

Owen Lockwood changed the objective seen by his coding agent. He instrumented
the C reference to dump hidden state at every input boundary and made the
JavaScript port emit the same schema. His comparator stopped at the first
differing entity and field and included the nearby C call site. At step 42 the
two screens could no longer conceal the two histories.

Telling the agent “Do not hardcode” would have been too weak to test. Changing
the objective forced agreement on hit points, entity state, position, tameness,
fear, random-number position, and other selected facts. A shallow imitation had
to become a causal implementation to pass.

The case also states its own limit. Unrecorded state could still diverge. The
reference could contain bugs. The chosen sessions could miss behaviors. But
the method converted a 130,000-line review problem into a sequence of exact
questions about individual transitions. It made the evidence scale better than
line-by-line reading.

## Discovering candidate invariants

Sometimes we do not yet know which facts should be compared. Existing
executions can help us form hypotheses.

Daikon observes values at program points and reports properties that held over
the samples: bounds, equalities, relationships among variables, sortedness, and
other patterns.[^daikon] A detected property might say that a return value is
nonnegative, a list is sorted, or an output equals twice an input plus three.
Running such analysis on the reference system can expose regularities that its
documentation never stated.

These are *likely* invariants, not proofs. A property can be an accident of the
sample. More executions may eliminate it as overfitting. A true property may
not appear because the relevant program point was not covered or because there
were too few samples. The candidate grammar limits what can be discovered, and
trace volume grows quickly with observed variables.

Use dynamic invariant discovery as a question generator:

1. mine candidate properties from diverse reference executions;
2. rank properties by domain importance and by the consequences of violation;
3. try to falsify them with generated and adversarial inputs;
4. ask a domain owner whether the surviving property is intentional;
5. promote an intentional property into an assertion, type, comparator rule,
   or permanent test.

Do not freeze every correlation the tool finds. If every recorded order happens
to be under $100, encoding `amount < 100` will make the port faithfully preserve
the poverty of the sample.

## A repair loop for agents

The first-disagreement method gives a coding agent a disciplined unit of work:

1. Replay one versioned input against pinned reference and candidate artifacts.
2. Verify that inputs, random choices, schedules, and observation schemas align.
3. Stop at the first meaningful disagreement.
4. Assemble the last equal checkpoint, differing field, causal predecessors,
   and relevant source locations.
5. Ask the agent to explain the reference transition and the candidate
   transition separately before proposing a change.
6. Make the smallest change that restores the missing mechanism.
7. Replay the failing case, then the full comparison suite.
8. Preserve the case and, when possible, a direct invariant that detects the
   same class of error.

Require the explanation to identify the transition, not merely the text of the
diff. “Set `hp` to zero” reproduces one result. “Apply rolled damage through the
general combat path, whose death transition removes the defender and updates
the attacker” describes the mechanism that should generalize.

The comparator needs an owner independent enough to resist convenient
normalization. Changes to its schema and equivalence rules deserve review like
changes to a public API. Store comparator version, reference artifact, and
normalization policy with each result. Otherwise an agent can make progress by
moving the ruler.

Differential evidence should become cumulative. Every resolved discrepancy
adds a replay, a field, an invariant, or a better alignment rule. Each fix
should improve the project's ability to notice the next one.

There is one complication we have postponed. The act of recording all this
state can change the execution. Events may be dropped, buffered, sampled, or
observed at the wrong moment. Before trusting the first disagreement, we have
to know what the measurement itself did.

## Notes

[^mckeeman]: William M. McKeeman, [“Differential Testing for Software”](https://www.cs.swarthmore.edu/~bylvisa1/cs97/f13/Papers/DifferentialTestingForSoftware.pdf), *Digital Technical Journal* 10, no. 1 (1998), 100–107.

[^ch07-zombies]: David Bau, [“Hunting Zombies”](https://davidbau.com/archives/2026/07/16/hunting_zombies.html), 2026. The article includes the two implementations, hidden state at step 42, the public oracle specification, and held-out behavior.

[^daikon]: Michael D. Ernst et al., [“The Daikon System for Dynamic Detection of Likely Invariants”](https://plse.cs.washington.edu/daikon/pubs/daikon-tool-scp2007.pdf), *Science of Computer Programming* 69 (2007), 35–45; [*The Daikon Invariant Detector User Manual*](https://plse.cs.washington.edu/daikon/download/doc/daikon.html).
