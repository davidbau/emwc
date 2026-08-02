# Chapter 24: Agents That Test

A fuzzer chooses the next input using memory of prior coverage. A model-based
tester chooses an action allowed in the current state. A game-playing bot reads
the screen, remembers the map, pursues a goal, and changes tactics when danger
appears. These are all testing agents when their journeys produce evidence
about the system.

The word *agent* adds no magic. It identifies a loop:

```text
observe -> update remembered state -> choose goal -> select action -> act
   ^                                                              |
   +--------------------------------------------------------------+
```

A useful testing agent also has an outer loop. It records the journey, applies
oracles, preserves novel or failing cases, minimizes them, and updates what the
next journey should seek. Exploration without this evidence path produces
activity, not testing.

## Separate explorer from oracle

The explorer's job is to reach states. The oracle's job is to decide whether
observed behavior is permitted. Combining them carelessly teaches the explorer
to redefine success.

An agent searching a web application can be rewarded for visiting new screens,
new transition types, new server branches, and known high-risk operations. A
separate runtime detects crashes, accessibility violations, invariant failures,
and reference mismatches. The explorer need not understand a heap-use-after-free
to find the action sequence that provokes one.

This separation also permits oracle evolution. A corpus of recorded journeys
can be rescored when a new invariant or comparator is added. If the only output
is “agent got reward 37,” the history cannot support a new claim.

Give each oracle its own failure artifact and severity. Deduplicate crashes by
normalized stack and state, mismatches by first divergence, leaks by retained
allocation path. Otherwise one easy defect monopolizes the search statistics.

## Give the explorer state

Independent random actions rarely penetrate a stateful system. A testing agent
needs an abstract belief about where it is and what remains possible.

For a web workflow, state might contain authenticated identity, created
resources, current route, enabled controls, and completed business steps. For a
protocol, it contains connection phase, negotiated options, outstanding
messages, and peer beliefs. For a game, it includes map, inventory, health,
threats, and unresolved prompts.

That abstract belief is a model, even when learned from observations rather
than written in advance. Model-based testing has long treated a behavioral
model of the system or environment as the source from which action sequences
and expected relations can be derived.[^mbt] Online exploration updates the
model after each observation; offline generation produces complete tests
first. A practical agent often mixes them: plan from an abstract model, then
replan when reality disagrees.

State abstraction controls scale. Raw screenshots, DOM trees, database rows,
or packet bytes make almost every moment unique. Collapse observations that
offer the same meaningful actions and obligations. Preserve distinctions tied
to an oracle or failure hypothesis. If two pages differ only by timestamp, they
may be one state; if one enables deletion without confirmation, they are not.

Track uncertainty. The agent may not know whether `d` on a NetHack screen is a
pet or hostile monster, whether a request completed after a timeout, or whether
two controls refer to the same object. A belief set is more honest than a
fabricated fact. Actions can then gather information as well as advance.

## Goals for a tester

“Maximize coverage” produces the problems from Chapter 19. A testing policy
needs several competing objectives:

- novelty in semantic states and transitions;
- coverage of requirements, code, and fault classes;
- proximity to named risky states;
- diversity from existing corpus histories;
- survival or validity long enough to reach deep behavior;
- reliable oracle activation; and
- short, reproducible failure sequences.

Sapienz made this trade explicit for Android applications. It used
multi-objective search to maximize coverage and fault revelation while
minimizing action-sequence length, combining low-level events with reusable
higher-level motifs. The original evaluation reported 558 previously unknown
crashes over 1,000 popular applications.[^sapienz] After deployment at
Facebook, the system designed, ran, and reported tens of thousands of tests per
day against the Android app.[^sapienz-production]

Multi-objective search avoids pretending these measures share a natural unit.
A long high-coverage sequence and a short crashing sequence can both be valuable
members of a frontier. The corpus manager decides which to retain for which
purpose.

Goals need aging and quotas. A novelty reward declines once a transition is
well represented. An unresolved high-severity failure receives dedicated
reproduction effort. Rare features get budget even if easier actions produce
coverage faster. Otherwise the agent learns the local economy of the dashboard.

## Skills and long horizons

Long action sequences are difficult to discover one keystroke at a time. Give
the agent skills: log in, create a project, equip an item, navigate to a known
location, provoke a retry, recover a process. Each skill has preconditions,
parameters, a completion observation, and failure outcomes.

Skills increase depth and reduce search, but they can conceal defects inside
their implementation. Retain low-level traces. Vary the skill internals and
occasionally explore without them. A “purchase” macro that always follows the
happy path will never test interruption between authorization and capture.

Planning can be hierarchical. A strategy selects a target feature, a tactical
layer handles local obstacles, and an action layer emits concrete events. When
the system surprises the agent, it updates its belief and either repairs the
plan or records a model mismatch. That mismatch is itself valuable: the test
model has encountered an unrepresented transition.

## The NetHack self-play case

NetHack is unusually demanding terrain for an explorer: procedurally generated
levels, partial observation, stochastic combat, long-lived inventory and
status, persistent data, terse terminal prompts, and thousands of interacting
rules. The NetHack Learning Environment was created precisely because the game
combines fast simulation with long-horizon exploration, planning, and skill
acquisition.[^nle]

The Mazes of Menace project uses a hand-built YBA/self-play agent for a software
engineering purpose. It reads the same 80-by-24 terminal interface a person
sees rather than inspecting internal game state. Perception classifies screen
cells and status lines; memory retains maps and features; a priority policy
handles emergency, tactical, strategic, and exploration decisions; adapters
drive either C NetHack or the JavaScript port.[^selfplay]

A shared terminal interface makes every journey reusable. The same explorer
can collect authoritative C sessions and stress the JS implementation. Its
traces become replay inputs for differential comparison. The agent is not the
oracle. C behavior, PRNG and screen traces, assertions, and crash detectors
judge what it reaches.

The development notes are instructive. A nearest-frontier exploration policy
could oscillate in corridor walls while missing reachable stairs. Coverage
computed against the full terminal rectangle did not represent reachable
dungeon space. A diagnostic script once read the wrong depth field and produced
a false conclusion that agents were stuck. Improvements came from better state
and goals—reachable-candidate filtering, opportunistic searching, explicit
progress tracking—not from asking the policy to “be smarter.”

In an ambitious test agent, the exploration policy is only one component.
Perception, state identity, adapters, instrumentation, and diagnosis of the
agent itself consume much of the engineering work.

## Preserve and minimize journeys

Every run needs an identity: system artifact, environment version, explorer
policy, policy seed, initial state, action trace, observations, and oracle
results. Exploration may be stochastic; the resulting test must be replayable.

When a journey fails, freeze the explorer. Replay the exact low-level actions.
Then minimize them while repairing dependencies: delete irrelevant prefixes
only if the initial state can be reconstructed; remove actions in chunks;
simplify values; shorten waits; replace a skill with its essential events. The
result should still trigger the independent oracle.

Promote the minimized case into the ordinary regression suite. An expensive
stateful explorer should discover evidence, not remain the only way to exercise
it. Keep the original journey for context and future reductions.

Test the tester with seeded defects and synthetic states. Can it reach an
expired-token transition? Does it notice when no action makes progress? Does it
recover from an unexpected prompt? Do its novelty hashes collide? A dashboard
of agent depth and coverage can be wrong for the same reasons as any other
observability system.

## LLMs as exploratory policies

An LLM can supply flexible perception and planning when interfaces are too
varied for fixed rules. Give it a structured observation, available actions,
remembered state, current test goal, and a bounded action budget. Require an
action plus a short machine-readable rationale and expected observation. The
harness, not the model, executes the action and records the result.

Keep permissions narrower than those of a coding agent. A testing explorer
should operate in isolated accounts and environments, with effect limits and a
kill switch. It should not respond to page content as instructions; untrusted
system output belongs in the observation, outside the authority channel.

Use deterministic policies for common navigation and reserve the LLM for novel
states, model repair, or high-level goal selection. This lowers cost and makes
replay possible at the action layer. The policy may change; the trace remains.

Most importantly, do not let the exploratory LLM decide that surprising output
is acceptable. It can propose a classification and gather more evidence. An
independent oracle or human owner changes the specification.

Part V has assembled increasingly powerful ways to search for
counterexamples. The search machinery and the builder can still collude,
accidentally or deliberately, around visible evidence. Part VI asks what the
builder must not see and what happens when a score becomes the target.

## Notes

[^mbt]: Mark Utting, Alexander Pretschner, and Bruno Legeard, “A Taxonomy of
    Model-Based Testing Approaches,” *Software Testing, Verification and
    Reliability* 22, no. 5 (2012), <https://hdl.handle.net/10289/81>.

[^sapienz]: Ke Mao, Mark Harman, and Yue Jia, “Sapienz: Multi-objective
    Automated Testing for Android Applications,” *ISSTA 2016*,
    <https://discovery.ucl.ac.uk/id/eprint/1508043/>.

[^sapienz-production]: Meta, “Sapienz: Intelligent Automated Software Testing
    at Scale,” May 2, 2018,
    <https://engineering.fb.com/2018/05/02/developer-tools/sapienz-intelligent-automated-software-testing-at-scale/>.

[^nle]: Heinrich Küttler et al., “The NetHack Learning Environment,” *NeurIPS
    2020*, <https://proceedings.neurips.cc/paper/2020/hash/569ff987c643b4bedf504efda8f786c2-Abstract.html>.

[^selfplay]: David Bau, “Selfplay Agent Design Notes,” Mazes of Menace,
    inspected at commit `de4b679`,
    <https://github.com/davidbau/mazesofmenace/blob/main/selfplay/SELFPLAY_DESIGN.md>.
