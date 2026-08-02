# Chapter 22: Replaying and Expanding Real Use

Engineers invent orderly tests. Users do not.

They open an old document, change a setting halfway through an operation, lose
connectivity, press Back twice, retry, restore a saved game from another
machine, and encounter data written by three earlier versions. These histories
contain structure that a random generator will take a long time to rediscover.

Capture turns a real history into a test asset. Replay asks a new artifact to
face the same history. Mutation expands outward from it.

The difficulty is deciding what the history includes. An HTTP request is rarely
the complete input to a service. The response may depend on database contents,
cache state, feature assignments, clock readings, dependency responses,
credentials, prior requests, and concurrent operations. Recording the visible
request while ignoring these facts produces a reenactment, not a replay.

## Define the replay boundary

Choose a boundary around the component under test. At that boundary, record
every influence needed to repeat the claim:

- ordered user actions or requests;
- initial persistent state and configuration;
- clock, randomness, and scheduling choices where relevant;
- responses from external dependencies;
- identities and correlation among sessions;
- the exact deployed artifact and schemas; and
- observations used by the oracle.

The boundary can be narrow. A pure ranking function may need a query, candidate
set, feature vector, and model version. A microservice may require mocks for
every outgoing call. A whole browser session may need network responses,
storage, viewport, input events, and time.

Research on traffic replay for microservices makes the problem explicit:
captured request values alone often fail because hidden online dependencies
cannot be reconstructed. One industrial approach used static analysis to find
dependency points where recording and mocking were required.[^microservice]
The reusable lesson is to derive the recorder from the dependency graph rather
than adding fields until one incident happens to pass.

Give the trace a versioned schema. Record semantic events where possible, raw
bytes where compatibility matters, and provenance for both. Detect incomplete
traces. A replay that silently calls a live dependency has changed from a test
into an operation.

## Replay is a claim of equivalence

A replay harness reconstructs the initial state, supplies recorded inputs in
their causal order, substitutes captured dependency behavior, and compares
selected observations. It should make four outcomes distinct:

1. exact agreement;
2. accepted difference under an explicit normalizer;
3. behavioral disagreement; and
4. replay failure because the trace or environment is incomplete.

The fourth outcome must not be counted as a product failure or a pass. It is a
failure of evidence.

Normalize only distinctions the contract ignores: generated request IDs,
timestamps within a declared tolerance, unordered sets, or newly encrypted
bytes with the same decoded content. Keep the raw observations beside the
normalized comparison. Every normalizer deletes information and therefore
needs tests, review, and ownership.

Replays should be hermetic enough to run repeatedly and parallel enough to
handle a useful corpus. Index traces by features, states, version, and failure
class. A test selector can then choose histories touched by a change without
pretending the rest no longer matter.

## Shadow without giving authority

Offline traces grow stale. Shadow execution applies current production inputs
to a candidate implementation while the control implementation still owns the
user-visible result.

GitHub used this pattern through its Scientist library when replacing critical
Git operations. Control and candidate implementations received production
inputs; the old result was returned, while outputs and performance were
compared. In one merge-path migration, the team reported tens of millions of
comparisons, found old correctness defects and new performance problems, and
switched only after a full production run without mismatches or slow cases.[^scientist]

The phrase “shadow traffic” can hide danger. A candidate must not charge a card,
send an email, mutate shared data, acquire a unique lease, or consume a queue
message merely because its return value is discarded. Make effects inert,
redirect them to isolated stores, or compare plans before execution. Confirm
that the candidate cannot amplify load on shared dependencies. Sampling,
backpressure, and an immediate kill switch are part of the experiment.

Order also matters. Running control first can warm caches for the candidate.
Running both concurrently can make them interfere. Randomize or record order,
measure separately, and interpret latency distributions rather than comparing
two adjacent stopwatch readings.

Shadowing is strongest for migrations with a behavioral reference. If the new
system intentionally changes policy, equality is the wrong oracle. Compare the
unchanged subproperties and send the intended difference to a separate product
evaluation.

## Sessions as a specification corpus

The Teleport work records deterministic game sessions from C NetHack and replays
the same seeds and keystrokes against a JavaScript port. At every step, the
harness compares PRNG calls and an 80-by-24 terminal screen. A viewer makes the
first divergence inspectable.[^ch21-teleport]

This captures far more than a list of isolated commands. A session carries the
state created by earlier movement, inventory changes, monsters, prompts, saved
games, and persistent “bones” left by a dead character. The prefix is the setup
program for the state in which the next action becomes meaningful.

Public sessions support repair. Held-out sessions ask whether the port
generalizes beyond histories the agent can see. Neither corpus claims complete
NetHack behavior. The benefit is a scalable behavioral ruler with exact
provenance: reference binary, seed, actions, event stream, and screens.

Counting passing sessions can reward the wrong corpus growth. An agent can
record new sessions that already pass and increase the passing total while
avoiding three old hard failures. Corpus growth is useful only when it expands
states, features, or failure hypotheses. Weight novelty and unsolved
distinctions, not the number of files.

## Expand a real trace

A recorded history is one point. Turn it into a neighborhood.

**Parameter mutation** changes amounts, sizes, names, timestamps, or selected
choices while preserving the session structure. Move values to boundaries and
known equivalence classes.

**Temporal mutation** inserts delay, advances a clock across expiry, duplicates
a retry, or changes two concurrent orders. Preserve causal prerequisites.

**Fault mutation** fails the dependency call or storage operation that succeeded
in the trace, then applies the specified error oracle.

**Action mutation** deletes, repeats, or substitutes one user operation. A
state-machine model should prevent meaningless suffixes or explicitly classify
their rejection.

**Splicing** takes a prefix that reaches an interesting state and attaches a
suffix or generator from another compatible state. Compatibility must be
defined over semantic state, not guessed from matching timestamps.

Run reducers in the other direction. Remove irrelevant requests, actions, data,
and dependency responses while preserving the disagreement. A minimized real
trace becomes a durable unit or scenario test. Keep a link to the original so
privacy cleanup or simplification does not erase context needed later.

## Real data creates real obligations

Production traces may contain authentication tokens, personal data, customer
content, trade secrets, and security-sensitive topology. Treat the replay store
as a production data system, not a test directory.

Collect only fields needed for named test claims. Tokenize stable identities
when cross-event correlation matters; delete or transform content when it does
not. Encryption does not make unrestricted access appropriate. Define access,
retention, deletion, audit, and incident procedures with the people responsible
for privacy and security. Test that sanitization preserves the semantic
relationships the oracle uses.

Synthetic substitution can itself distort behavior. Replacing every string
with `X` changes lengths, encodings, sort order, collisions, and grammar. A safe
transformation needs both a confidentiality argument and a fidelity argument.

Never replay captured write traffic into production. Use isolated accounts,
namespaces, dependencies, and credentials. Verify the isolation with a canary
effect that the harness must intercept before running a corpus.

## A durable agent workflow

Agents benefit from real traces because a trace bounds the context. Give the
agent the first failing step, causal prefix, semantic diff, and relevant code.
Require exact replay before edits. After repair, run the original trace, its
mutations, neighboring sessions, and held-out evaluation.

Keep three permissions separate: production code, recorder/replay machinery,
and expected observations. An agent repairing the implementation should not be
able to delete a request, broaden a normalizer, or regenerate the expected
output unnoticed. Changes to captured expectations are specification changes.

Replay brings realism but also imports the historical workload distribution.
It underrepresents new features, rare adversarial behavior, and futures users
have not yet attempted. Combine it with generation and simulation. Real traces
provide grammar and state prefixes; artificial worlds apply pressure beyond
history.

One important dimension has so far been treated as an ordinary observation:
time and space consumed. Performance evidence has its own statistical traps,
instrumentation costs, and failure modes. Chapter 23 addresses them directly.

## Notes

[^microservice]: Rui Qian et al., “Record and Replay of Online Traffic for
    Microservices with Automatic Mocking Point Identification,” *ICSE SEIP
    2022*,
    <https://conf.researchr.org/details/icse-2022/icse-2022-seip---software-engineering-in-practice/7/Record-and-Replay-of-Online-Traffic-for-Microservices-with-Automatic-Mocking-Point-Id>.

[^scientist]: Vicent Martí, “Move Fast and Fix Things,” GitHub Engineering,
    February 3, 2016, <https://github.blog/engineering/move-fast/>; see also
    GitHub, “Scientist: Measure Twice, Cut Once,”
    <https://github.blog/developer-skills/application-development/scientist/>.

[^ch21-teleport]: David Bau, “The Teleport Contest,” May 6, 2026,
    <https://mazesofmenace.ai/announcement/>; *The Teleport Coding Challenge*,
    <https://mazesofmenace.ai/>.
