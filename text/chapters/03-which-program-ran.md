# Chapter 3: Which Program Ran?

A test passes. Which program passed it?

The tempting answer is a Git revision. That identifies source files, but not
the generated parser, compiler, resolved package, linked library, base image,
or packaged configuration. With agents the confusion arrives early. One
installs a tool and builds against a warm cache. Another starts clean and
gets a different answer.

If we call both results “the same code,” we have hidden the question inside
the name. The source describes a family of possible artifacts until the build
chooses one. The source is a description. The artifact is what runs. If tests
judge one and users receive the other, the evidence does not transfer.

## Source does not determine the binary

Ken Thompson modified a C compiler to recognize the Unix `login` source and
insert a password known to him. He also taught it to recognize its own source
and insert both modifications into its descendant.[^thompson] He could then
delete the malicious source. Source review could not see behavior inherited
through the binary. The source looked clean because the compiler had learned
to recreate what was missing.

David Wheeler made the claim testable. Compile the suspect compiler's source
with an independent compiler, then compile it again with that result. If the
second output matches the suspect binary, the binary corresponds to the
source under named assumptions.[^ddc] The technique turns provenance into a
check.

The everyday versions are quieter. CI uses a stale cache. A release job tests
one directory and packages another. An agent runs an unrecorded global tool.
None appears in a source diff.

## Making differences explain themselves

Debian's Reproducible Builds project set a dull standard: the same source,
instructions, and environment must produce bit-identical artifacts.[^rb]
The comparison leaves no room to decide that unexplained binaries look close
enough. Packages were rebuilt under different paths, names, clocks, locales,
and filesystem orders.

When two `.deb` files differed, `diffoscope` opened their archives and
recursed until it found a difference a maintainer could name. It exposed
timestamps, unstable archive order, build paths, and locale-dependent
sorting. Repeated builds detected undeclared inputs. `diffoscope` localized
them. One result was `SOURCE_DATE_EPOCH`, a convention that replaces the build
clock with a declared timestamp.

This is a useful division of labor. We do not need one person to understand
every build script. The rebuild finds the difference, and the comparator
carries us to the first explanation.

Nix treats deployment as a pure function. A derivation records a builder,
arguments, and inputs. Its output path changes when a declared input does.
Incompatible libraries can coexist, and rollback moves a pointer.[^nix] A
build can still read the clock, so Nix can rebuild a derivation and compare.
The functional picture is a target, not a guarantee.

Bazel hashes each action's declared inputs so any machine can reuse its
output. If an action secretly reads a host compiler, two machines map the
same key to different bytes. One poisons the cache for the other.[^bazel] A
sandbox containing only declared inputs reveals the missing edge. “Works on
my machine” has become damage to shared infrastructure.

## What a passing check must record

Several identities lie between an edit and a running process. A source
revision, resolved dependencies, build definition, artifact digest, release,
and running image are not one version. During an incident, “which commit?”
and “did both hosts run the same image?” are different questions.

Agents are unusually good at making a dirty workspace look healthy. They
install a missing package and rerun a command without noticing that the
repair never entered the project. The defense is to make the clean build the
short path, and to promote the artifact that was tested rather than rebuild
it.

When an agent reports that a check passed, keep the tuple

```text
(artifact digest, test definition, input identity, environment,
 result, evidence location)
```

Now the claim survives the chat that produced it: this identified artifact,
built from these declared inputs, produced this observation under this
replayable execution. Bit identity does not prove correctness. It tells us
which artifact we are talking about. That is where correctness has to start.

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
