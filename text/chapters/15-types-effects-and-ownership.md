# Chapter 15: Types, Effects, and Ownership

A type system can exclude malformed values before the program runs. A parser
can return either a validated configuration or a structured error, instead of
returning a configuration-shaped object with half its fields missing. A
database identifier can be a distinct type rather than an integer that might
belong to any table. A
file handle can become unusable after it is closed. The program's vocabulary
rules out some mistakes before any test is run.

Types are sometimes presented as labels on storage: integer, string, pointer.
A type instead describes admitted values and operations. Robin Milner's 1978
paper formalized polymorphic procedures, gave the compile-time inference
algorithm W, and proved two links: W accepts only well-typed programs, and
well-typed programs cannot “go wrong” under the paper's formal semantics. A
version already ran in ML, the metalanguage of the Edinburgh LCF theorem
prover.[^milner]

The qualification matters. A well-typed program can erase a database, reveal a
secret, or compute the wrong invoice. Type soundness means that certain classes
of malformed computation have been excluded. The engineer chooses whether
those classes correspond to the failures that matter.

## Put the distinction in the data

Consider a deployment record represented this way:

```typescript
interface Deployment {
  state: string;
  approved: boolean;
  approvedBy?: string;
  startedAt?: number;
  finishedAt?: number;
}
```

This type admits nonsense: a deployment can be both unapproved and attributed
to an approver, finished without having started, or assigned the state
`"turnip"`. Comments can describe the intended relationships. Every consumer
must remember to reestablish them.

A better type records the actual alternatives:

```typescript
type Deployment =
  | { state: "draft" }
  | { state: "approved"; approvedBy: UserId }
  | { state: "running"; approvedBy: UserId; startedAt: Instant }
  | { state: "succeeded"; startedAt: Instant; finishedAt: Instant }
  | { state: "failed"; startedAt: Instant; finishedAt: Instant; error: ErrorId };
```

This still does not prove that `finishedAt` follows `startedAt`, or that the
approver had authority. It does eliminate broad families of contradictory
records. A `switch` over the alternatives can be checked for completeness. An
agent adding a new state receives a list of consumers whose assumptions must be
revisited.

The design technique is to find distinctions that affect behavior and give them
different representations. Do not pass a raw string after it has been parsed as
an email address; pass an `EmailAddress`. Do not use `number` interchangeably
for bytes, milliseconds, user identifiers, and percentages. Do not represent
absence with a sentinel value that otherwise looks valid. Use a sum type such
as `Option<T>` or `T | null`, then require callers to handle the absent case.

“Make illegal states unrepresentable” cannot be literal: the world can violate
a deeper condition than the type system expresses. Exclude the common or costly
invalid states from the program's ordinary vocabulary.

Types also carry a representation invariant through change. If a dozen Boolean
fields are replaced by a closed set of states, the compiler identifies code
that depended on combinations no longer allowed. This is one reason types help
large refactorings. They turn a design decision into a distributed set of local
obligations.

## Functions do more than return values

The familiar function type

```text
parse : Bytes -> Document
```

leaves out a great deal. Can `parse` fail? Allocate without bound? Read global
configuration? Write a log? Block? Send a network request? Start work that
outlives the call?

An effect system brings selected answers into the type. Koka, for example,
associates functions with inferred rows of effects such as state and exceptions.
Absence can then support a real claim: an expression without the exception
effect will not raise an unhandled exception under the language's model.[^koka]
Other languages express effects with checked exceptions, `Result` return types,
capabilities, `async` markers, or conventions enforced by static analysis.

No language should try to name every observable effect. That would reproduce
the implementation inside the signature. Name effects that change how callers
must reason: failure, asynchronous completion, mutation of shared state,
authority to perform I/O, acquisition of a scarce resource, or cancellation.

Asynchronous work is a good running example because a tiny API change creates a
call-chain obligation. Suppose `saveDocument` becomes asynchronous:

```typescript
async function saveDocument(document: Document): Promise<void> {
  await store.write(encode(document));
}
```

Its caller must now do one of four meaningful things:

1. `await` completion before continuing;
2. return the promise so its caller becomes responsible;
3. join it with other work under a task owner; or
4. explicitly detach it under a policy for lifetime, errors, and shutdown.

Ignoring the returned promise is a fifth syntactic possibility, but usually not
an acceptable semantic choice. A type-aware rule such as
`no-floating-promises` can find apparently discarded promises. Its explicit
`void` escape hatch records that a result was intentionally abandoned, but the
documentation makes an important warning: `void` does not handle rejection or
change runtime behavior.[^floating]

Following the first two choices pushes the obligation outward. The immediate
caller acquires `async` behavior or a `Promise` return type; then *its* callers
must decide what to do. This propagation is useful. A formerly synchronous
operation has changed the temporal contract of the system. The resulting
compiler errors are a map of that change, not friction to be defeated with
casts and detached tasks.

An LLM will often try to clear the map locally. It may add `void`, mark a
function `async` without awaiting its result at the next level, or swallow an
exception. The engineering instruction must state the end condition: every
asynchronous computation is awaited, returned, joined by an owning scope, or
detached through one named facility that records and handles failure. “Make the
type checker pass” is too weak.

## Who owns the resource?

Some values represent an obligation that must be discharged exactly once: free
this allocation, close this file, release this lock, commit or abort this
transaction. Ordinary unrestricted values can be copied, forgotten, and used
through aliases. Those freedoms are dangerous for resources.

Linear type systems require a value to be used exactly once. Affine systems
permit at most one use. Practical ownership systems combine these ideas with
borrowing: one part of a program owns a value, while other parts may receive
restricted temporary references. The restrictions make questions about
lifetime and aliasing decidable enough for a compiler to check.

Rust is the prominent industrial example. After `let b = a`, an owned value
such as a `String` has moved to `b`, so another use of `a` is a compile error.
References borrow without taking ownership, and the borrow checker prevents a
value from being destroyed while a usable reference to it remains.[^rust-ownership]
When the owner leaves scope, its `Drop` implementation runs; the resource may
be memory, a file descriptor, a socket, or an application-defined value.[^drop]

`unsafe` code opens a boundary where the compiler relies on programmer-held
invariants, but ordinary Rust excludes use-after-free, double-free, and many
cross-thread aliasing errors. Android announced Rust as a C/C++ alternative for
new platform code in 2021. By 2025, its security team reported about five
million lines of Rust and one potential memory-safety defect, found before
release, versus a historical C/C++ density near 1,000 such vulnerabilities per
million lines; memory-safety defects had fallen below 20 percent of Android
vulnerabilities.[^android] The comparison is observational—language choice,
code age, tools, and development practice all differ—but it demonstrates the
scale of excluding a defect class at the language boundary.

Ownership is broader than memory. A transaction token can require consumption
by either `commit` or `abort`. A lock guard can release a lock on scope exit. A
capability can make the authority to write production data an explicit value
that must be passed to the code that uses it. The type describes both what a
value is and what remains to be done with it.

## Validate every untyped boundary

No substantial system is typed all the way to reality. Bytes arrive from a
network. Database rows outlive the version of code that wrote them. Reflection,
foreign-function interfaces, generated bindings, and dynamically typed
libraries cross the boundary. A cast can assert a fact without proving it. In
TypeScript, `any` can quietly turn off checking along a chain of operations.

Treat each boundary as a parser. Convert untrusted representation into a
validated internal type once, near entry. Keep the uncertainty in the return
type:

```text
decodeDeployment : Bytes -> Result<Deployment, DecodeError>
```

The alternative—casting bytes to `Deployment` and hoping—does not remove
uncertainty. It hides where the uncertainty entered.

Dropbox first tried mypy during a 2014 Hack Week, then assigned three engineers
to it in late 2015. The obstacle was not annotation syntax but a Python checker
repeatedly traversing millions of lines. Mypy cached each module's interface;
when an implementation changed without changing that interface, importers did
not need rechecking. A stale developer machine downloaded a repository-wide
cache snapshot and checked only its delta.[^dropbox]

Typed coverage grew from 420,000 lines at the end of 2016 to almost four
million in about three years. Dropbox gradually required annotations in new
files, sent teams weekly coverage reports, contributed third-party stubs, and
reported unchecked `Any` sources. Separate typed islands sometimes disagreed
when joined, and dynamic library idioms required new type-system features such
as `TypedDict`. The migration measured holes, not colons.[^dropbox]

Measure unchecked boundaries, propagation of imprecise types, casts and unsafe
blocks, and whether new code meets a stronger rule than the baseline. The
difficult unit is often an interface, not a line.

## Types as an agent interface

A type signature fits easily in agent context while constraining many
implementation choices. Changing a central type produces a mechanically
discovered work list across the repository.

Use that leverage deliberately:

- ask the agent to propose the domain types before generating the implementation;
- inspect whether meaningful cases became explicit or were collapsed into
  strings, flags, nullable fields, and dictionaries;
- run the strictest checker in the inner loop, with its exact production
  configuration;
- review new `any`, casts, non-null assertions, unsafe blocks, and detached
  tasks as changes to the assurance boundary; and
- after a type migration, search for adapters that preserve the old ambiguity
  under a new name.

Elaborate proofs for ordinary values produce escape hatches; a type representing
no domain distinction produces noise. Balance exclusion power against
inference, diagnostics, build time, and interface migration cost.

Even a rich type system remains mostly compositional: it checks a function or
module using summaries of other parts. Some invariants do not fit in those
summaries. Whether every request path enforces authorization, whether data from
an untrusted source can reach a shell command, or whether one architectural
layer bypasses another requires analysis that travels across the codebase. That
is the subject of the next chapter.

## Notes

[^milner]: Robin Milner, “A Theory of Type Polymorphism in Programming,”
    *Journal of Computer and System Sciences* 17, no. 3 (1978), pp. 348–375,
    <https://doi.org/10.1016/0022-0000(78)90014-4>.

[^koka]: Daan Leijen, “Koka: Programming with Row Polymorphic Effect Types,”
    Microsoft Research technical report MSR-TR-2013-79,
    <https://www.microsoft.com/en-us/research/wp-content/uploads/2016/02/koka-effects-2013.pdf>.

[^floating]: typescript-eslint, “no-floating-promises,”
    <https://typescript-eslint.io/rules/no-floating-promises/>.

[^rust-ownership]: Steve Klabnik, Carol Nichols, Chris Krycho, and the Rust
    community, “What Is Ownership?” in *The Rust Programming Language*,
    <https://doc.rust-lang.org/stable/book/ch04-01-what-is-ownership.html>.

[^drop]: Rust Project, “Trait `Drop`,”
    <https://doc.rust-lang.org/stable/core/ops/trait.Drop.html>.

[^android]: Jeff Vander Stoep, “Rust in Android: Move Fast and Fix Things,”
    Google Security Blog, November 13, 2025,
    <https://blog.google/security/rust-in-android-move-fast-fix-things/>;
    see also Jeff Vander Stoep, Alex Rebert, and Lars Bergstrom, “Eliminating
    Memory Safety Vulnerabilities at the Source,” September 25, 2024,
    <https://security.googleblog.com/2024/09/eliminating-memory-safety-vulnerabilities-Android.html>.

[^dropbox]: Jukka Lehtosalo, “Our Journey to Type Checking 4 Million Lines of
    Python,” Dropbox, September 5, 2019,
    <https://dropbox.tech/application/our-journey-to-type-checking-4-million-lines-of-python>.
