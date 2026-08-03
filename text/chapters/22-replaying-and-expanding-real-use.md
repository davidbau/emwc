# Chapter 22: Replaying and Expanding Real Use

Engineers invent orderly tests. Users do not.

They open old documents, change settings mid-operation, lose connectivity,
retry, and encounter data written by earlier versions. Capture turns these
structured histories into test assets; replay presents them to a new artifact;
mutation explores nearby histories.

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

An ICSE study of microservice replay showed why captured request values are not
enough. A service's result also depended on database state, internal caches,
and replies from downstream services. The tool statically traced such
dependencies to identify calls that the recorder must capture and the replay
must mock. It then discarded dependencies proved irrelevant to the observed
output—73.1 percent of system-state dependencies and 71.4 percent of internal
state in the evaluated services.[^microservice] Deriving a recorder from the
dependency graph is more reliable than adding fields until one incident passes,
and filtering irrelevant state keeps the trace usable.

Give traces a versioned schema and provenance. Record semantic events where
possible and raw bytes where compatibility matters. Reject incomplete traces;
a replay that silently calls a live dependency has become an operation.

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

Index hermetic traces by feature, state, version, and failure class so change
selection can choose a relevant corpus without discarding the rest.

## Shadow without giving authority

Offline traces grow stale. Shadow execution applies current production inputs
to a candidate implementation while the control implementation still owns the
user-visible result.

GitHub developed this pattern while replacing its repository merge code. The
control path used a modified form of Git's old `merge-resolve`; the candidate
used libgit2 through the Ruby Rugged library. A Scientist experiment declared
the two blocks with `use` and `try`. It randomized their execution order,
returned only the control result, swallowed candidate exceptions, and recorded
equality and duration.[^scientist]

The team began with one percent of merge requests. Four days of comparisons
found two serious defects in the old code as well as three performance problems
in the candidate. After tens of millions of trials, the candidate's 99th
percentile latency was approximately the control's 95th. GitHub switched after
running all requests through both implementations for 24 hours without a
mismatch or slow candidate. The migration took about five days of part-time
work because a live behavioral reference replaced speculation about obscure Git
histories.

The phrase “shadow traffic” can hide danger. A candidate must not charge a card,
send an email, mutate shared data, acquire a unique lease, or consume a queue
message merely because its return value is discarded. Make effects inert,
redirect them to isolated stores, or compare plans before execution. Confirm
that the candidate cannot amplify load on shared dependencies. Sampling,
backpressure, and an immediate kill switch are part of the experiment.

Control-first execution can warm caches; concurrent execution can cause
interference. Randomize or record order and compare latency distributions. For
an intentional policy change, compare only the unchanged subproperties and
evaluate the intended difference separately.

## Sessions as a specification corpus

The Teleport contest records deterministic sessions from C NetHack and replays
the same seeds and keystrokes against a JavaScript port. Each session stores
startup state followed by input steps, screens, cursor locations, and the slice
of calls to NetHack's random-number routines. The viewer aligns the C and JS
PRNG calls on one timeline and overlays character, color, and cursor differences
on the 80-by-24 terminal. A screen mismatch says *where* behavior became
visible; the first missing, extra, or different `rn2(bound)` call often says
*which earlier decision* diverged.[^ch21-teleport]

Earlier movement, inventory changes, prompts, saved games, and persistent
“bones” left by dead characters make the session prefix a setup program for
each later action.

Public sessions support repair; held-out sessions test behavior beyond histories
the agent can inspect. The corpus is not complete, but every comparison names
its reference binary, seed, actions, event stream, and screens.

Do not reward an agent for recording easy sessions that already pass while hard
failures remain. Corpus growth should add states, features, or failure
hypotheses, not merely files.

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

Reduce in the other direction: remove requests, actions, data, and dependency
responses while preserving the disagreement. Keep the minimized regression and
its link to the original history.

## Real data creates real obligations

Production traces can contain tokens, personal data, customer content, trade
secrets, and network topology. Treat the replay store as a production data
system. Collect only fields needed for named claims; tokenize identities when
correlation matters; define access, retention, deletion, and auditing; and test
that sanitization preserves relations used by the oracle.

Synthetic substitution can itself distort behavior. Replacing every string
with `X` changes lengths, encodings, sort order, collisions, and grammar. A safe
transformation needs both a confidentiality argument and a fidelity argument.

Never replay captured writes into production. Use isolated accounts,
dependencies, and credentials, and require the harness to intercept a canary
effect before running the corpus.

## A durable agent workflow

Agents benefit from real traces because a trace bounds the context. Give the
agent the first failing step, causal prefix, semantic diff, and relevant code.
Require exact replay before edits. After repair, run the original trace, its
mutations, neighboring sessions, and held-out evaluation.

Separate permissions for production code, replay machinery, and expected
observations. An implementation repair must not also delete requests, broaden
normalizers, or regenerate expected output; those are specification changes.

Replay imports the historical workload distribution and underrepresents new or
adversarial behavior. Combine its realistic grammar and state prefixes with
generation and simulation beyond recorded history.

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
