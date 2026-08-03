# Chapter 4: Freezing the Artifact

A test passes. Which program passed it?

The tempting answer is a Git revision. That revision identifies a set of source
files. It does not identify the generated parser, the compiler, the compiler's
flags, the package selected by a version range, the C library linked from the
host, the base image downloaded under a mutable tag, or the configuration
inserted during packaging. It certainly does not identify the executable now
running in production.

This distinction is easy to ignore on a laptop. There is one checkout, one
compiler, and one `node_modules` directory, so “my code” feels like one thing.
At scale there are many plausible artifacts behind the same source revision.
With coding agents, the confusion arrives early. An agent installs a tool,
updates generated code, builds against a warm cache, and leaves a passing
workspace. Another agent starts in a clean machine and gets a different answer.

The source is a description. The artifact is what we execute.

If tests judge one artifact and users receive another, the evidence does not
transfer. Reproducible execution therefore begins one step earlier than the
last chapter: we must identify the executable artifact and record how it was
constructed.

## A build is a program

In the simplest picture, a build is a function:

\[
a = B(s,d,t,c,p),
\]

where \(s\) is source, \(d\) is dependencies, \(t\) is the toolchain, \(c\) is
configuration, \(p\) is the target platform, and \(a\) is an artifact.

A real build is a graph of such functions. One step generates a file. Another
compiles it. A linker combines the result with libraries. A packager attaches
metadata, permissions, startup scripts, and configuration. An image builder
adds an operating-system layer. Tests may themselves compile helper programs
or download data.

The graph is useful only if its edges are honest. Consider this shell command
inside a build rule:

```sh
protoc --python_out=generated schema.proto
```

The declared input may be `schema.proto`, but the output also depends on which
`protoc` appears on `PATH`, its plugins, environment variables, locale, current
directory, and perhaps files it discovers by searching include paths. If the
rule downloads a plugin from a URL, it depends on what the server returns at
that moment. If it reads the current date, time has entered the artifact.

Makefiles, package manifests, lock files, container recipes, and CI workflows
are programs in this sense. They compute the artifact. Reviewing the product
source while treating the build as clerical machinery leaves a large part of
the executed system unreviewed.

Configuration management and release engineering grew around the need to know
which versions went into a shipment and to recreate an old release after the
development environment had moved on. Modern build
systems make the lesson more formal: declare a graph of actions, isolate each
action from undeclared state, and identify inputs and outputs by content.

## Three claims that are often confused

*Hermetic*, *reproducible*, and *provenanced* builds address related but
different questions.

A **hermetic build** obtains its inputs through declared channels and is
isolated from irrelevant details of the host. It does not silently use the
developer's `/usr/bin/cc`, home-directory configuration, or a mutable file on
the network. Hermeticity is a property of the boundary around the build.

A **reproducible build** allows another party, given the same declared source,
instructions, and environment, to produce bit-for-bit identical specified
artifacts.[^rb-definition] Reproducibility is an experimentally checkable
property of the source-to-artifact process.

**Provenance** is verifiable information about where, when, and how a particular
artifact was produced. The SLSA specification uses the term for information
that traces an artifact through the moving parts of a supply chain.[^slsa]
Provenance is a claim about one construction event.

These claims reinforce one another but do not imply one another.

- A hermetic build can deterministically produce the wrong artifact from a
  malicious compiler.
- A reproducible build can be run by an unauthorized party and its output then
  substituted for the release.
- A signed provenance statement can faithfully report that a compromised
  builder produced a compromised binary.
- A non-bit-reproducible build may still have useful provenance, but an
  independent party cannot verify its output by rebuilding and comparing.

The practical goal is a chain of evidence. Declared inputs say what should
matter. Isolation keeps other facts out. Rebuilding tests whether that account
is complete. Provenance binds one output digest to one controlled process.
Signing and deployment policy decide which such output may reach users.

## Source does not determine the binary

Ken Thompson made the sharpest version of this point in his Turing Award
lecture, “Reflections on Trusting Trust.” He began with a self-reproducing
program: a program that prints its own source. He then transferred the same
trick into a C compiler. One compiler modification recognized the source of
the Unix `login` command and inserted a password known to the attacker. A
second recognized the compiler's own source and inserted both modifications
into the next compiler binary. After one infected compilation, Thompson could
delete the malicious source. The binary compiler would reinsert it whenever
the compiler was rebuilt.[^thompson]

The login source, compiler source, and ordinary bootstrap build could all look
clean while the executable still accepted the extra password. Source review
could not inspect behavior that the build tool manufactured and then taught
its descendant to manufacture.

David Wheeler made this claim testable with *diverse double compiling*. Let
`A` be the suspect compiler executable and `S` its claimed source. First build
`S` with a sufficiently compatible compiler `T` of independent provenance,
producing `B`. Then build `S` again with `B`. If that result is bit-identical
to `A`, the result supports the claim that `A` corresponds to `S`, subject to
the stated trust and build assumptions. `T` need not generate the same code as
`A`; its output only has to be capable of rebuilding `S`. Wheeler proved the
construction and demonstrated it with a deliberately malicious Lisp compiler
and with GCC 3.0.4.[^ddc]

The technique does not abolish trust. The second compiler, the comparison, the
source identity, and the execution environment enter the argument. What it does
is turn an intuition—“this binary probably came from that source”—into a claim
with named assumptions and an independent check.

The ordinary versions appear every day: CI uses a stale cache, a generated file
no longer matches its schema, a release job tests one directory and packages
another, or an agent runs an unrecorded global tool. Source review cannot see
that build history.

## The undeclared parts of a build

Nonreproducible builds tend to draw from a familiar set of hidden inputs.

### Dependencies with movable names

`latest`, a container tag, a branch name, a package version range, and an
unpinned URL are requests to resolve an identity later. Two resolutions can
produce two artifacts while every project file remains unchanged.

A lock file records a resolution, but only if the build honors it. Stronger
systems also record content digests so a repository cannot silently serve new
bytes under an old version. Transitive dependencies matter as much as direct
ones. So do system packages and the package manager itself.

Vendoring can remove a network dependency, but vendored bytes still need an
origin, license, update policy, and review path. Freezing a dependency is not a
decision to keep it forever.

### Generated source

Generated code creates two possible authorities. Is the schema authoritative,
with generated output rebuilt and checked for drift? Or is the generated file
checked in and treated as source? A project can use either convention, but it
must choose. Otherwise an agent can edit the output, another can regenerate it,
and both can claim to have followed the repository.

When generation is part of the build, the generator and all its inputs belong
in the graph. When generated output is committed, CI should run the pinned
generator and reject a difference. The same rule applies to database clients,
parsers, protocol bindings, documentation indexes, bundled assets, and code
created by an LLM.

An online model call should almost never occur inside a release build. The
model, service implementation, prompt assembly, sampling, and external state
make the action difficult to reproduce and difficult to trust. Use the model in
development. Review and commit the resulting source, or preserve it as a
versioned input. Then build the accepted artifact without asking a remote model
to improvise part of it again.

### Tools

Compilers, linkers, assemblers, interpreters, code generators, test runners,
and image builders are inputs. So are their plugins. A build that invokes a
tool by bare name and inherits `PATH` has delegated artifact identity to the
machine it landed on.

Toolchains should be versioned and selected by the build description. For old
releases, the old toolchain must remain obtainable. An archived compiler
without its runtime libraries, target headers, and linker may not be enough.

### Environment and paths

Locale affects sorting and text conversion. Time zone affects formatted dates.
User names, host names, source paths, temporary paths, and `HOME` can enter
debug information or generated metadata. Filesystem enumeration can change
archive order. Parallel actions can race while assembling a package.

The first defense is to deny access to irrelevant host state. The second is to
canonicalize inputs that have a legitimate semantic role. If a package needs a
date, for example, the Reproducible Builds effort standardized
`SOURCE_DATE_EPOCH`: a declared timestamp, usually derived from source history,
that tools can use instead of the wall clock.[^source-date]

Do not erase meaningful information merely to make hashes agree. If the target
platform, CPU features, or locale changes semantics, name it as an input and
expect a different artifact. Reproducibility begins by defining which build is
being repeated.

### Packaging and signing

Compilation is not the end. Archive member order, timestamps, ownership,
permissions, compression settings, manifests, installer scripts, and image
layers can all vary. A byte-for-byte comparison should normally cover the
artifact distributed to users, not stop at an intermediate object file.

Signatures require special treatment because a secure signing operation may
include fresh randomness or a timestamp and should keep private keys outside
the ordinary builder. One sound pattern is to reproduce and compare the
unsigned payload, then treat signing as a separate authorized transformation
whose input and result both receive identities. The trust claim is clearer when
“these bytes were reproduced” and “this authority approved these bytes” are not
collapsed into one opaque step.

## Debian: making differences explain themselves

Linux distributions are ambitious build systems. They take source from
thousands of independently maintained projects, apply distribution patches,
build on several architectures, assemble packages and installation images, and
deliver binaries to people who did not run the build.

Debian began archive-wide reproducibility work in 2013. The broader
Reproducible Builds project adopted
a strict definition: another party given the same source, build instructions,
and environment should be able to produce bit-identical artifacts.[^rb-paper]
The bit comparison is intentionally dull. It leaves no room for a human to
decide that two unexplained binaries look close enough.

Package builds were repeated under deliberately different conditions:
different build paths, user names, clocks, locales, and filesystem order.
`reprotest` varies those dimensions. When two `.deb` files differ,
`diffoscope` does not stop at their outer hashes. It opens the archives,
compares members, disassembles executable formats or decompiles Java classes,
and continues recursively until it reaches a difference a maintainer can
identify.[^rb-tools]

The work exposed thousands of small assumptions: current timestamps in
documentation, unstable archive order, build paths in debug records, locale-
dependent sorting, random identifiers, and toolchain behavior. Some fixes
belonged in individual packages. Others, such as `SOURCE_DATE_EPOCH`, needed
cooperation across distributions and upstream build tools.

The distribution maintainers did not need to understand every build script.
Repeated builds detected undeclared influences; `diffoscope` localized the
resulting byte differences; maintainers then repaired the package or toolchain
layer that introduced each difference.

Reproducible builds also change the security relationship. A binary distributor
need not be the only party capable of asserting what a package contains.
Independent rebuilders can compare their results with the distributed artifact.
Agreement does not prove the source is safe, but it makes a secret source-to-
binary alteration much harder to hide.

## Nix: deployment as a pure function

Traditional package installation mutates shared directories. Upgrading a
library overwrites the old version. Removing a package may delete a library or
executable that another package still references. The resulting machine
reflects a history of commands, not one complete description.

Eelco Dolstra developed Nix as a research project in the early 2000s by
applying ideas from functional programming to deployment. A *derivation*
records a builder, arguments, environment, and store inputs. Its output receives
a path such as `/nix/store/cj22...-hello-2.10`; the hash prefix changes when a
declared dependency or build instruction changes. Dependencies contain the
full store paths of the versions they use, so two incompatible library versions
can coexist instead of competing for `/usr/lib`.[^nix]

Profiles are symlinks to selected closures of these immutable objects. An
upgrade creates a new profile generation rather than overwriting the old
packages; rollback moves the profile link back. Garbage collection follows
live profiles and deletes unreachable store paths. Thus rollback and removal
are consequences of the object graph rather than repair scripts.

The functional analogy is an engineering target, not magic. A build action is
still an arbitrary process and can read time, use randomness, or exploit an
escape from isolation. Nix provides a check mode that rebuilds an existing
derivation and compares the result; differing outputs expose impurity.[^nix-check]
The declaration and the experiment work together.

Nix is valuable here because it treats deployment identity as a consequence of
the dependency graph. “Version 2.4” is a human label. The executable built with
one compiler and library closure is a different object from the executable
built with another, even if both carry the same label.

## Google and Bazel: hermeticity as a scaling mechanism

At Google, release engineering became a distinct discipline connecting source
management, build rules, testing, packaging, deployment, and rollback. The
published SRE account emphasizes hermetic builds: the same revision on
different machines should use known versions of compilers and libraries and
should not depend on external services.[^google-release]

Hermetic action graphs improve both reliability and build speed. Google's
Blaze build system, released externally as Bazel, decomposes a build into
actions with declared inputs, output names, commands, and environment. If an
action's identity fully captures what determines its output, Bazel can map the
action hash to result metadata and store the output bytes in a
content-addressed store. Another developer or a remote worker can reuse those
bytes without running the action. The graph can be executed in parallel or
remotely.[^bazel]

Remote caching turns hermeticity from a style preference into an operational
contract. If a build action reads an undeclared host compiler, two machines can
map the same action key to different output. One can then poison the cache for
the other. A missing dependency is no longer merely “works on my machine”; it
undermines shared infrastructure.

Sandboxing and remote execution are therefore diagnostic tools. Run the action
where only declared inputs exist. If it fails, the failure reveals an omitted
edge in the graph. If it succeeds and the action is deterministic, thousands
of developers can share the result without rerunning it.

Google's published Rapid release system carries that identity forward. A
blueprint names Blaze build and test targets, deployment rules, and owners.
Rapid gives packages unique hashes and movable labels such as `dev`, `canary`,
and `production`; moving `canary` selects a particular immutable package for
the next stage. Tests run in the release context, and role-based access rules
control who may move the release. A green source revision is not allowed to
stand in for an unidentified package.[^google-release]

Shared build and release infrastructure requires explicit ownership. Release
engineers define defaults and policy; product teams declare targets; SREs help
decide rollout and rollback; access
controls determine who may alter build configuration or approve a release.
Hermeticity at this scale is partly a technical property and partly the ability
to stop someone from bypassing it under deadline pressure.

## What a project should record

There are several identities along the path from an edit to a running service.
Do not force one version string to stand for all of them.

1. **Source identity.** The exact revision, submodules or external repositories,
   and whether the working tree contained uncommitted files.
2. **Resolution identity.** Lock files, dependency indexes or snapshots, and
   content digests for fetched inputs.
3. **Build identity.** The build definition, target, flags, toolchain, platform,
   declared environment, and generated inputs.
4. **Artifact identity.** A cryptographic digest of the executable, package,
   image, or bundle that will be tested and shipped.
5. **Provenance identity.** The builder, invocation, inputs, outputs, and
   authorization associated with the construction event.
6. **Release identity.** The set of artifact digests, configuration, schema or
   migration requirements, and deployment policy approved together.
7. **Deployment identity.** What a particular process, host, or cluster is
   actually running.

These records answer different questions during an incident. “Which commit was
this?” may locate source. “Did these two hosts run the same image digest?” asks
about deployment. “Who built this digest from which inputs?” asks about
provenance. “Can another builder obtain the same bytes?” asks about
reproducibility.

Configuration deserves special attention. Some configuration is compiled into
the artifact; some is packaged with a release; some is selected at deployment;
some changes dynamically through feature flags or control planes. Freezing the
binary does not freeze these later inputs. Record them at the boundary where
they take effect, and make it possible to reconstruct the configuration relevant
to a replay.

## A build discipline for coding agents

Agents are unusually effective at making a dirty workspace look healthy. They
can install a missing package, generate a file, set an environment variable,
and rerun a command without noticing that none of those repairs entered the
project. The command passes only while that unrecorded local state remains.

A project intended for machine-written code should make the clean build the
short path:

- Provide one documented command that builds from a fresh checkout.
- Pin the build system, compiler, runtime, generators, and dependencies; verify
  fetched content where the ecosystem permits it.
- Run actions in sandboxes without arbitrary network access or undeclared host
  tools.
- Fail if generation changes tracked files.
- Build and test the distributable artifact, not a neighboring development
  representation.
- Emit the artifact digest and provenance with every required test result.
- Periodically rebuild in another clean environment and compare outputs.
- Retain the exact release artifact; do not assume it can be reconstructed
  later until reconstruction has actually been tested.

The agent should be allowed to change build inputs when the task requires it.
A dependency upgrade or new generator may be the correct change. But such a
change should appear explicitly in the diff and should invalidate the affected
actions. Installing software outside the graph is not an acceptable hidden
repair.

Caches need discipline too. A cache is valuable because a build system claims
that an action's key names every relevant input. Test that claim by performing
clean, cache-cold builds and by rebuilding selected actions. Restrict who can
write shared release caches. If an action produces different bytes for the same
key, treat that as corruption of the evidence system, not as a performance bug.

When an agent reports that a check passed, retain this tuple:

```text
(artifact digest, test definition, input or replay identity, environment,
 result, evidence location)
```

Now the claim can survive the chat that produced it. A later agent can retrieve
the artifact and evidence, or rebuild and detect that the process has drifted.

## What bit identity cannot tell us

Bit-for-bit equality is a wonderfully small comparator. It proves that two
specified artifacts are equal. It does not prove that either is correct, safe,
compatible with production hardware, or produced from benign source.

Some artifacts cannot sensibly be identical across target platforms. Native
code for two architectures should differ. Numerical libraries may legitimately
select implementations based on hardware features. Signed envelopes may differ
around equal payloads. In each case, define a build target and the artifact
boundary precisely instead of weakening the comparison to “roughly the same.”

Reproducibility also has a retention horizon. Package repositories disappear,
signing certificates expire, hardware becomes unavailable, and old build tools
stop running on new hosts. A project must decide how far back it promises to
rebuild. Critical releases may justify archived toolchains, source mirrors, and
emulated platforms. Other products may retain the exact binary and provenance
without promising to reconstruct it indefinitely.

A classroom service and a pacemaker justify different retention costs. Both
need an answer to the same question: what did we run?

## Identify the artifact under test

Chapter 2 required repeatable experiments. Chapter 3 turned clocks, schedules,
failures, and other environmental choices into inputs that can be replayed and
explored. This chapter identified the other side of the experiment: the exact
artifact whose behavior is being measured.

Together the pieces form a durable claim:

> This identified artifact, constructed from these declared inputs by this
> recorded process, produced this observation under this replayable execution.

That sentence is less exciting than “the agent says it fixed the bug.” It is
also useful six months later.

The build graph cannot tell us whether the observation was the right one. A
system can be perfectly reproducible while hiding its corruption in an
unobserved field. Part II therefore defines which internal facts the system
must expose and how tests and operators will observe them.

## Source notes

[^rb-definition]: Reproducible Builds, [“Definitions”](https://reproducible-builds.org/docs/definition/).

[^slsa]: SLSA 1.2, [“Provenance”](https://slsa.dev/spec/v1.2/provenance). The specification distinguishes verifiable information about an artifact's construction from the independent act of reproducing it.

[^thompson]: Ken Thompson, [“Reflections on Trusting Trust”](https://doi.org/10.1145/358198.358210), *Communications of the ACM* 27(8), 1984.

[^ddc]: David A. Wheeler, [“Countering Trusting Trust through Diverse Double-Compiling”](https://arxiv.org/abs/1004.5548), 2010.

[^source-date]: Reproducible Builds, [`SOURCE_DATE_EPOCH`](https://reproducible-builds.org/docs/source-date-epoch/).

[^rb-paper]: Chris Lamb and Stefano Zacchiroli, [“Reproducible Builds: Increasing the Integrity of Software Supply Chains”](https://arxiv.org/abs/2104.06020), *IEEE Software* 39(2), 2022.

[^rb-tools]: Reproducible Builds, [tools for comparison, environment variation, rebuilding, and verification](https://reproducible-builds.org/tools/), including `diffoscope`, `reprotest`, and `disorderfs`.

[^nix]: Eelco Dolstra, Merijn de Jonge, and Eelco Visser, [“Nix: A Safe and Policy-Free System for Software Deployment”](https://www.usenix.org/conference/lisa-04/nix-safe-and-policy-free-system-software-deployment), LISA 2004; see also the current [Nix store model](https://nix.dev/manual/nix/stable/store/).

[^nix-check]: Nix Reference Manual, [“Verifying Build Reproducibility”](https://nix.dev/manual/nix/2.35/advanced-topics/diff-hook.html).

[^google-release]: Dinah McNutt, [“Release Engineering”](https://sre.google/sre-book/release-engineering/), in *Site Reliability Engineering*, 2016.

[^bazel]: Bazel documentation, [“Hermeticity”](https://bazel.build/basics/hermeticity) and [“Remote Caching”](https://bazel.build/remote/caching).
