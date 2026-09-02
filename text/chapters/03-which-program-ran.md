# Chapter 3: Which Program Ran?

A test passes. Which program passed it?

The tempting answer is a Git revision. That identifies a set of source
files. It does not identify the generated parser, the compiler and its flags,
the package chosen by a version range, the C library linked from the host,
the base image pulled under a mutable tag, or the configuration inserted at
packaging. On a laptop there is one checkout and one `node_modules`, so “my
code” feels like one thing. With agents the confusion arrives early: one
agent installs a tool, regenerates a file, builds against a warm cache, and
leaves a passing workspace; another starts on a clean machine and gets a
different answer.

The source is a description. The artifact is what runs. If tests judge one
and users receive the other, the evidence does not transfer.

## Source does not determine the binary

Ken Thompson made the sharpest version of this point in his Turing Award
lecture. He modified a C compiler to recognize the source of the Unix `login`
command and insert a password known to him. He then modified it again to
recognize the compiler's own source and insert both modifications into the
next compiler binary. After one compilation, he could delete the malicious
source. The binary would reinsert it whenever the compiler was
rebuilt.[^thompson] Source review could not see behavior the build tool
manufactured and taught its descendant to manufacture.

David Wheeler made the claim testable. Compile the suspect compiler's source
with an independent compiler, then use the result to compile the same source
again. If the second output is bit-identical to the suspect binary, the
binary corresponds to the source, under stated assumptions about the
independent compiler and the comparison.[^ddc] The technique does not
abolish trust. It turns “this binary probably came from that source” into a
claim with named assumptions and a check.

The everyday versions are less dramatic and more common. CI uses a stale
cache. A generated file no longer matches its schema. A release job tests one
directory and packages another. An agent runs an unrecorded global tool.
None of this is visible in a source diff.

## Making differences explain themselves

Debian took on the whole problem in 2013. The Reproducible Builds project
adopted a deliberately dull definition: given the same source, instructions,
and environment, another party must be able to produce bit-identical
artifacts.[^rb] The bit comparison leaves no room for a maintainer to decide
that two unexplained binaries look close enough.

Packages were rebuilt under deliberately varied conditions: different paths,
user names, clocks, locales, and filesystem order. When two `.deb` files
differed, `diffoscope` did not stop at the outer hash. It opened the
archives, compared members, disassembled executables, and recursed until it
reached a difference a maintainer could name. The work exposed thousands of
small assumptions: timestamps in documentation, unstable archive order, build
paths in debug records, locale-dependent sorting. Some fixes went into
packages. Others, such as the `SOURCE_DATE_EPOCH` convention that lets a
build use a declared timestamp instead of the clock, needed cooperation
across distributions and upstream tools. Nobody had to understand every
build script. Repeated builds detected undeclared inputs, and `diffoscope`
localized them.

Nix approached the same goal from the other side, by treating deployment as
a pure function. A derivation records a builder, its arguments, and its
inputs, and its output lives at a path whose hash changes when any declared
input changes. Two incompatible library versions coexist rather than fighting
over `/usr/lib`; an upgrade creates a new profile rather than overwriting the
old one; rollback is a pointer move.[^nix] The functional picture is a
target rather than a guarantee. A build step can still read the clock, so
Nix provides a mode that rebuilds a derivation and compares.

At Google, hermeticity became an operational contract because of the remote
cache. Bazel identifies each build action by a hash of its declared inputs
and lets any machine reuse the cached output. If an action secretly reads a
host compiler, two machines map the same key to different bytes, and one
poisons the cache for the other.[^bazel] A missing dependency is no longer
“works on my machine.” It corrupts shared infrastructure. Running an action
in a sandbox where only declared inputs exist is therefore a diagnostic: if
it fails, an edge is missing from the graph.

## What a passing check must record

There are several identities on the path from an edit to a running process:
the source revision, the resolved dependencies, the build definition and
toolchain, the digest of the artifact, the provenance of the construction,
the release approved together, and the thing a given host is actually
running. Do not make one version string stand for all of them. During an
incident, “which commit?” and “did both hosts run the same image digest?”
are different questions.

Agents are unusually good at making a dirty workspace look healthy. They
install a missing package, set a variable, and rerun a command without
noticing that none of the repairs entered the project. So make the clean
build the short path: one command that builds from a fresh checkout, pinned
tools and dependencies, sandboxed actions, a failure when generation changes
tracked files, and a periodic rebuild elsewhere to compare. Build once,
record the digest, test that artifact, and promote the same object.

When an agent reports that a check passed, keep the tuple

```text
(artifact digest, test definition, input identity, environment,
 result, evidence location)
```

Now the claim survives the chat that produced it. Together with the previous
chapter, this gives the sentence a project can stand on six months later:
this identified artifact, built from these declared inputs, produced this
observation under this replayable execution. Bit identity does not say the
artifact is correct. It says which artifact we are talking about, which is
where correctness has to start.

## Source notes

[^thompson]: Ken Thompson, [“Reflections on Trusting
    Trust”](https://doi.org/10.1145/358198.358210), *Communications of the
    ACM* 27(8), 1984.

[^ddc]: David A. Wheeler, [“Countering Trusting Trust through Diverse
    Double-Compiling”](https://arxiv.org/abs/1004.5548), 2010.

[^rb]: Chris Lamb and Stefano Zacchiroli, [“Reproducible Builds: Increasing
    the Integrity of Software Supply
    Chains”](https://arxiv.org/abs/2104.06020), *IEEE Software* 39(2), 2022;
    [reproducible-builds.org](https://reproducible-builds.org/).

[^nix]: Eelco Dolstra, Merijn de Jonge, and Eelco Visser, [“Nix: A Safe and
    Policy-Free System for Software
    Deployment”](https://www.usenix.org/conference/lisa-04/nix-safe-and-policy-free-system-software-deployment),
    LISA 2004.

[^bazel]: Bazel, [“Hermeticity”](https://bazel.build/basics/hermeticity) and
    [“Remote Caching”](https://bazel.build/remote/caching).
