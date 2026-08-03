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

A testing agent also records journeys, applies oracles, preserves and minimizes
failures, and uses results to direct the next search. Without this evidence
path, it is merely operating the system.

## Separate explorer from oracle

The explorer's job is to reach states. The oracle's job is to decide whether
observed behavior is permitted. Combining them carelessly teaches the explorer
to redefine success.

For example, reward a web explorer for new screens, transitions, branches, and
risky operations, while a separate runtime detects crashes, accessibility
violations, invariant failures, and reference mismatches. The explorer need not
understand a heap-use-after-free to provoke one.

Recorded journeys can be rescored when an oracle changes. A scalar reward
cannot support a new claim.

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

State abstraction controls scale. Raw screenshots or DOM trees make every
moment unique. Collapse observations with the same meaningful actions and
obligations, but preserve oracle-relevant distinctions: timestamps may not
distinguish pages; deletion without confirmation must.

Track uncertainty about ambiguous observations, such as whether a timed-out
request completed. A belief set permits information-gathering actions instead
of forcing a fabricated state.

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

Sapienz made this trade explicit for Android applications. Candidate tests were
sequences of touch and system events; its evolutionary search retained tests on
three independent objectives: more code coverage, more crashes, and fewer
events. It combined random fuzzing with reusable event subsequences and seeded
new searches from previously useful tests. Against the top 1,000 Google Play
applications, Sapienz found 558 distinct previously unknown crashes. Of the 27
developers the researchers contacted, 14 confirmed bugs and six supplied
fixes.[^sapienz]

Facebook deployed Sapienz in September 2017. Hundreds to thousands of emulators
then generated tens of thousands of tests each day against development builds
of the Android app, filing reproducible reports before a change reached users.
By September 2018 it was reporting hundreds of faults per month.[^sapienz-production]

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

Skills increase depth but can conceal defects. Retain and vary their low-level
traces: a `purchase` macro that always follows the happy path never tests an
interruption between authorization and capture.

Hierarchical planning lets strategy select a feature, tactics handle obstacles,
and an action layer emit events. A surprising transition updates the belief and
records a mismatch in the test model.

## The NetHack self-play case

NetHack is unusually demanding terrain for an explorer: procedurally generated
levels, partial observation, stochastic combat, long-lived inventory and
status, terse terminal prompts, and thousands of interacting rules. A complete
game can last tens or hundreds of thousands of turns. The NetHack Learning
Environment (NLE) wrapped the unmodified game dynamics of NetHack 3.6.6 in a
fast Python interface for reinforcement-learning research. Its default
observation exposes a matrix of 5,991 symbolic glyph identifiers, status and
message fields, and inventory; its action space contains 93 movement and
command actions. The benchmark supplied shorter tasks such as finding the
stairs or reaching the Oracle because winning the game was beyond existing
agents.[^nle]

The Mazes of Menace project deliberately gives its YBA/self-play agent less
access than NLE. It reads the same 80-by-24 terminal a person sees, so the same
agent can drive C NetHack through `tmux` or the JavaScript port through a
headless adapter. A screen parser classifies cells; a status parser extracts HP,
armor, and hunger; a map tracker retains features across turns; and one ordered
policy chooses among emergency, tactical, strategic, and exploration actions.
The restriction creates real perception problems. In plain terminal capture,
`d` might be the player's dog or a hostile monster, so the agent infers a pet
only after bumping it causes the player and monster to exchange places.[^selfplay]

A shared terminal interface makes every journey reusable. The same explorer
can collect authoritative C sessions and stress the JS implementation. Its
traces become replay inputs for differential comparison. The agent is not the
oracle. C behavior, PRNG and screen traces, assertions, and crash detectors
judge what it reaches.

The development notes show how tester defects imitate product defects. The
first C adapter selected DEC line-drawing characters; `tmux` captured the wall
glyphs as ordinary letters such as `l`, `k`, and `x`, which the parser classified
as monsters. Another adapter silently discarded startup keystrokes because its
“running” flag was set only after character generation. In exploration, a
nearest-frontier policy repeatedly walked toward unreachable rock beside a
corridor while ignoring a more distant room exit. Fixes required an unambiguous
ASCII display, explicit adapter state, reachable-frontier filtering, and
anti-oscillation memory—not a more elaborate action policy.

In an ambitious test agent, the exploration policy is only one component.
Perception, state identity, adapters, instrumentation, and diagnosis of the
agent itself consume much of the engineering work.

## Preserve and minimize journeys

Identify every run by artifact, environment, policy and seed, initial state,
actions, observations, and oracle results. A stochastic search must still
produce a replayable test.

When a journey fails, freeze the explorer. Replay the exact low-level actions.
Then minimize them while repairing dependencies: delete irrelevant prefixes
only if the initial state can be reconstructed; remove actions in chunks;
simplify values; shorten waits; replace a skill with its essential events. The
result should still trigger the independent oracle.

Promote minimized cases into the regression suite; keep original journeys for
context and future reductions.

Test the tester with seeded defects and synthetic states. Can it reach an
expired-token transition? Does it notice when no action makes progress? Does it
recover from an unexpected prompt? Do its novelty hashes collide? A dashboard
of agent depth and coverage can be wrong for the same reasons as any other
observability system.

## LLMs as exploratory policies

For interfaces too varied for fixed rules, give an LLM structured observations,
available actions, remembered state, a test goal, and a bounded action budget.
The harness—not the LLM—executes and records its selected action.

Keep permissions narrower than those of a coding agent. A testing explorer
should operate in isolated accounts and environments, with effect limits and a
kill switch. It should not respond to page content as instructions; untrusted
system output belongs in the observation, outside the authority channel.

Use deterministic policies for common navigation and the LLM for novel states,
model repair, or goal selection. Policies can change; recorded actions replay.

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
