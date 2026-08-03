# Chapter 22: Structure for Checkability

Suppose an engineer asks a simple question: can this operation write data after
the transaction has committed?

In one system, the answer is found in a single module with an explicit state
type and a test that enumerates its transitions. In another, the operation can
reach a global client through callbacks, dependency injection, an event bus,
and a helper that reads ambient transaction state. The behavior may be the
same. The cost of establishing it is not.

Architecture determines the shape of evidence. A system is checkable when an
important claim can be attached to a bounded part of the design, its inputs can
be controlled, its effects can be observed, and violations cannot silently
enter by another route.

## A module hides a decision

David Parnas made this argument concrete in 1972 with a *key word in context*
(KWIC) index: read lines, generate every circular shift of their words, sort the
shifts alphabetically, and print them. The conventional decomposition assigned
one module to each step—input, shifting, alphabetization, and output. A change
from keeping every shifted line in memory to computing shifts on demand crossed
several modules.[^parnas]

Parnas's alternative gave one module ownership of line storage, another of the
circular-shift representation, and another of alphabetic ordering. Callers used
access operations rather than the representations. It could be less efficient
under the subroutine conventions of 1972, but it let teams implement modules
independently, confined changes, and allowed a reader to understand one design
decision at a time. This example established *information hiding* as a criterion
for decomposition, not merely a rule about private fields.

Information hiding gives one module authority over a fact and makes callers use
an abstraction—for example, retrieving a line without knowing whether it is
packed, indexed, compressed, or recomputed. It does not hide documentation.

A file, class, or service is only a container. A module gives one consequential
decision one owner and a narrow interface. Five services interpreting the same
status field are less modular than one process with one status abstraction.

To establish an encoding invariant, inspect its owner and boundary operations.
If callers reach the bytes directly, the proof obligation expands to every
caller.

## Draw boundaries around claims

Start architecture work with the claims that matter, not a fashionable diagram.
A claims-to-components table quickly reveals where the system resists
reasoning:

| Claim | Owner | Permitted effects | Principal evidence |
|---|---|---|---|
| only members can read a document | authorization policy | decision log | policy model and audit |
| commit is atomic | transaction engine | durable log | crash simulation and invariant |
| retries do not duplicate a charge | payment operation | gateway call | idempotency key and replay |
| output is deterministic | transformation core | none | differential and property tests |

Blank owners are architectural defects. A row spread across many components is
not necessarily wrong, but it is expensive: every change to any component may
reopen the claim. A component responsible for unrelated high-consequence rows
may need to be split.

Interfaces must express the semantics needed by the claim. `save(data)` says
little about concurrency, durability, idempotence, or failure. A useful contract
states when the effect becomes visible, which retries are legal, who chooses an
identifier, and what an error leaves behind. Types, contracts, protocol models,
tests, and instrumentation should meet at the same boundary.

Enforce the boundary mechanically. Restrict package visibility. Check import
direction. Ban direct construction of infrastructure clients outside adapters.
Give database credentials only to the component that owns persistence. Search
for forbidden calls in the static gate. A box on an architecture slide has no
effect on code.

## Put effects at named edges

Reasoning is easiest when most computation is a function of explicit input and
the irreproducible world enters through a small number of ports. Time,
randomness, files, networks, process state, user input, and external services
are effects. If they can be reached from anywhere, almost any test can depend
on ambient state.

Ports and adapters give this arrangement a practical form. A port describes a
purposeful conversation the application needs; adapters bind that conversation
to a database, HTTP service, command line, device, or test double. Cockburn's
original account emphasized that the application could then run without its
eventual user interface or database.[^hexagonal]

The core owns a semantic port such as `reserveInventory`, not a vendor SDK.
Production, model, and recording adapters translate the same operation into
remote calls, in-memory transitions, or replay traces; contract tests define
their shared behavior.

Prefer a functional core where rules, transformations, and state transitions
return values or declared commands. Keep the imperative shell responsible for
executing those commands and reporting results. Purity is not a moral virtue,
and copying a whole database into memory to preserve it is foolish. The goal is
to place each effect where it can be substituted, denied, recorded, delayed,
or failed deliberately.

Dependency direction matters. Policy should not import a web framework merely
because requests currently arrive over HTTP. A domain operation declares what
it requires; outside code supplies the implementation. This preserves the
ability to drive the same operation from a test, migration, batch job, or future
interface.

## SQLite made the operating system a port

SQLite's virtual file system (VFS) is a concrete boundary around files,
locking, time, randomness, and sleep. An `sqlite3_vfs` supplies operations such
as `xOpen`, deletion, path canonicalization, time, and randomness. Each opened
`sqlite3_file` carries an `sqlite3_io_methods` table for `xRead`, `xWrite`,
`xSync`, truncation, size, and locking. Unix and Windows supply ordinary
implementations; tests register shims under the same interface.[^ch27-sqlite]

One shim traces operations. Another checks ordering invariants among database
writes, rollback-journal writes, and `xSync` calls that make recovery possible
after power loss. `test_vfs.c` injects hardware errors and disk-full conditions
at selected operations. The engine receives a plausible filesystem failure
without the test damaging a real volume.

SQLite's achievement was not the interface syntax. It placed uncertain
behavior beneath one semantic choke point, then built adapters that could
observe and adversarially control it. The same structure supports portability,
testing, and debugging because all three require substituting the environment
without rewriting the database.

## FoundationDB designed for the simulator

FoundationDB went further. Before building the distributed database, its team
built a deterministic simulation framework. Network, disk, time, and random
number generation are abstracted. The real database code runs with randomized
workloads and injected machine, rack, data-center, network, and storage faults
inside a single discrete-event simulation. Assertions check local properties;
workloads check transaction and recovery invariants.[^ch27-fdb]

This capability constrained the production architecture. Database code is
deterministic, multithreaded concurrency is avoided inside a node, and system
calls sit behind shims. The team added “buggification” points where simulation
can choose unusual but legal behavior: an operation returns an error, a delay
grows, or a tuning parameter takes an odd value. They could ask whether a rare
state was reached and adjust workloads until it was.

The boundary is not complete. The authors note that simulation does not
reliably expose every performance problem, cannot test libraries or code outside
its framework, and can embody a mistaken model of the operating system. The
production adapters and real environment still require separate evidence.

That limitation is instructive. Checkable structure does not make one test
world authoritative. It makes the assumptions of that world legible.

## Human-owned and generated surfaces

LLM-written code introduces another boundary: where may cheap implementation
change without silently changing the project's meaning?

Keep the high-leverage surfaces small and explicit. Humans should be able to
inspect and deliberately revise domain schemas, public protocols, capability
boundaries, invariants, acceptance oracles, migration stages, and the rules
that generate code. Agents can produce large implementations behind these
surfaces and propose changes to them, but a change to the surface is a change
of authority, not routine refactoring.

“Human-owned” does not claim human infallibility; it requires a named human
decision when an interface changes what generated work may assume.

Mark generated artifacts and their source. Do not hand-edit both. Check that
regeneration is reproducible, and review the generator or schema rather than a
hundred thousand repeated lines. Conversely, do not hide important policy in a
prompt that leaves no durable, machine-checkable artifact. If the rule matters,
give it a language, owner, and gate.

## Refactor toward checkability

A tangled system rarely permits a clean redesign. Move one claim at a time:

1. name the behavior and collect characterization tests and traces;
2. find every current path to the effect;
3. introduce a semantic port beside those paths;
4. route one caller at a time through an adapter;
5. add a mechanical rule against new direct access; and
6. remove the old path when the inventory reaches zero.

Measure success by a new experiment you can perform: freeze time, deny a
permission, fill the disk, replay a transaction, replace the network, or prove
that only one package imports the secret-bearing client. A prettier dependency
graph is not enough.

Every abstraction charges rent. It adds vocabulary, indirection, adapters, and
compatibility work. Pay that rent where it localizes important claims or enables
valuable experiments. Do not build an interface for every function in the hope
that abstraction itself creates design.

Good structure preserves a theory of what the system is and where its truths
live. But that theory eventually becomes wrong: requirements change, old
boundaries accumulate exceptions, and a once-useful model becomes an obstacle.
Chapter 23 is about changing it without discarding everything the project has
learned.

## Notes

[^parnas]: D. L. Parnas, “On the Criteria To Be Used in Decomposing Systems
    into Modules,” *Communications of the ACM* 15, no. 12 (1972), pp.
    1053–1058, <https://doi.org/10.1145/361598.361623>.

[^hexagonal]: Alistair Cockburn, “Hexagonal Architecture” (2005),
    <https://alistair.cockburn.us/hexagonal-architecture>.

[^ch27-sqlite]: SQLite, “The SQLite OS Interface or VFS,”
    <https://www.sqlite.org/vfs.html>.

[^ch27-fdb]: Jingyu Zhou et al., “FoundationDB: A Distributed Unbundled
    Transactional Key Value Store,” *SIGMOD 2021*,
    <https://doi.org/10.1145/3448016.3457559>.
