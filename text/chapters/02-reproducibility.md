# Chapter 2: Reproducibility

In March 1986, an experienced radiation-therapy operator in Tyler, Texas,
entered `X` for X-ray treatment, noticed that the prescription called for
electrons, moved the cursor back, and changed `X` to `E`. She completed the
edit quickly, saw `beam ready`, and turned on the Therac-25.

The machine displayed an electron treatment. Inside, two software tasks had
disagreed. The keyboard task had recorded the new mode, but the treatment task
had already copied the old X-ray parameters before spending about eight
seconds positioning the bending magnets. It missed the edit and commanded the
high-current X-ray beam while the turntable remained in the electron position.
The console displayed `Malfunction 54`, reported an apparent underdose, and
classified the event as a pause. The manual did not explain the code. The
operator pressed `P` to proceed and delivered a second pulse.[^therac]

The manufacturer could not reproduce the failure and said an overdose was
impossible. Three weeks later, the same editing sequence preceded another
fatal overdose.

Fritz Hager, the hospital physicist, asked the operator to reconstruct exactly
what she had typed. At first he could not type fast enough. With practice he
could produce `Malfunction 54` at will. He measured more than 4,000 rads before
his instrument saturated and told the manufacturer that typing speed was the
missing condition. AECL then reproduced the fault and measured about 25,000
rads at the center of the field. A prescribed treatment had been 180
rads.[^therac-race]

The Therac-25 accidents had many causes: software defects, confusing displays,
removed hardware interlocks, poor incident reporting, and misplaced confidence
in software. Reproduction did not make the machine safe. It did something more
basic. It turned a disputed report into a repeatable experiment whose mechanism
could be investigated. Before Hager found the timing condition, the same
evidence was treated as proof that the operator's account could not be true.
Afterward, it was a concrete counterexample to the machine's safety argument.

Software engineering begins with *reproducibility*.

## Two kinds of promise

It is tempting to imagine that learned systems will replace ordinary programs.
Why implement all those rules when a neural network can learn what to do?

A neural network can generate an HTTP response, but ordinary software must
still authorize the request and commit the transaction. A neural network in a
car can recognize a pedestrian, but ordinary control mechanisms must enforce
limits on steering, braking, and power. An LLM can propose a shell command, but
the coding-agent harness must decide whether the command is permitted, confine
its execution, and record the result.

The division is not between intelligent and unintelligent code. It is between
two kinds of promise.

A machine-learned system is trained to achieve some level of performance over
a distribution:

\[
\mathbb{E}_{x \sim D}[\operatorname{score}(M,x)] \geq \alpha.
\]

This promise permits individual cases to vary or fail. We evaluate the system
by aggregate behavior under the distribution represented by \(D\).

An ordinary software mechanism promises to enforce a property for every
admitted operation:

\[
\forall x \in A,\quad I(\operatorname{run}(P,x)).
\]

The implementation might violate the promise. The admitted set \(A\) might be
narrow and the invariant \(I\) modest. Nevertheless, ordinary software is
organized around explicit rules: an unauthorized request is rejected, a
balance never falls below its permitted limit, a parser never writes outside
its buffer, and a change is accepted only if it passes a declared gate.

Types, assertions, transactions, access controls, resource limits, independent
interlocks, and proofs extend such rules from one operation to the next. This
is how a system can make a stronger promise than any one of its components.
The Therac-25 illustrates the cost of confusing the two standards. A machine
may deliver the correct treatment in almost every session and still be unsafe,
because safety is not an average.

Most AI systems need both kinds of mechanism. Statistical components handle
judgments that tolerate uncertainty. Ordinary software surrounds them with
rules the system may not waive. The statistical behavior of the completed
system still matters—latency, reliability, and false-alarm rates all have
distributions—but it is not our first refuge when we can no longer explain an
execution.

## Reproducibility comes before correctness

For this book, a program is **reproducible** when a declared artifact, input
trace, and execution environment produce the same relevant observable
behavior.

Every word in that definition sets a boundary. The artifact includes the
source, generated files, dependencies, tools, and configuration that determine
what runs. The input may be a history of requests, deliveries, timers, and
failures rather than one function argument. The environment includes facts
such as the operating system, locale, and processor when they affect behavior.
The observable behavior says which differences count. A test of a set data
structure may require equal members without requiring the same iteration order.

Scientific and metrological standards divide the terms *repeatability*,
*replicability*, and *reproducibility* in different ways.[^nasem] Here the
engineering question is narrower: what must be held fixed before two runs can
serve as a comparison?

Reproducibility is not correctness. A parser that returns the same wrong tree
every time is reproducible. A repeatable overdose is still an overdose. What
reproducibility supplies is a stable experiment: change one relevant cause and
observe whether the consequence changes.

Suppose an agent changes ten files and a test fails. It edits one file and runs
the test again. If the second run passes, the agent will naturally attribute
the changed outcome to its edit. That conclusion is justified only if the
other causes were held fixed. If the check depends on a race, a changing
clock, a remote service, or fresh random data, the two runs are not a
controlled comparison. They are two samples.

Rerunning until green makes the problem worse. If a broken change has
probability \(p\) of passing a flaky check, after \(k\) tries the probability of
seeing at least one pass is

\[
1-(1-p)^k.
\]

The apparent evidence improves even though the artifact does not. An agent can
perform this selection faster than a person: retry, add a delay, make a
compensating edit, and move on before anybody accounts for the contradictory
run.

## The hidden input to an execution

A real execution has more inputs than its function signature. Write it as

\[
\tau = \operatorname{run}(P,x,n,e),
\]

where \(P\) is the program artifact, \(x\) is the input we normally acknowledge,
\(n\) is the sequence of choices we call nondeterminism, \(e\) is the execution
environment, and \(\tau\) is the resulting trace. Treat \(n\) as input rather
than magic. It contains readings from clocks and random sources, scheduling and
delivery decisions, failures, allocation choices, and responses from other
systems.[^lamport]

A camera makes the distinction concrete. Two photographs of the same scene
will contain slightly different pixels. That does not show that the image
processor is nondeterministic; it shows that taking another photograph did not
preserve the input. Record the pixels and feed them through the processor
again, and the software can face a reproducible test.

Timing can be handled the same way. A deployed service sees unpredictable
delays. A testable service obtains time and delivery events through interfaces
that a test can control. We have not claimed that deployment is predictable.
We have made one history repeatable enough to study.

Finally, define the observation

\[
o = \pi(\tau).
\]

The projection \(\pi\) selects the facts the comparison will judge. It may
compare every output byte, a sequence of domain events, or a single invariant.
Reproducibility is relative to this view. Ignoring a timestamp that has no
bearing on the claim is useful abstraction; ignoring a reordered transaction
that changes a balance is blindness.

This decomposition gives the project three jobs:

1. **Capture** the consequential choices in \(n\) and facts in \(e\).
2. **Control** them by letting a later execution consume the recorded choices.
3. **Compare** the two traces through an observation \(\pi\) that can reveal the
   failure under study.

Holding \(n\) fixed allows us to replay one world and investigate a
counterexample. Varying \(n\) deliberately allows us to search many worlds and
ask whether an invariant survives. These are not competing attitudes toward
nondeterminism. Replay explains one failure; exploration looks for another.
Both require randomness to cross a boundary where the experiment can name and
control it.

## Make experience accumulate

An LLM agent can make a program large before lunch. In a small hand-written
program, its author may remember where it reads the clock or depends on arrival
order. That informal inventory fails as generated code adds workers, retries,
caches, unordered traversals, and dependencies.

The remedy is not to demand deterministic behavior from the LLM. It may
produce a different patch every time. Each candidate artifact must instead
face a stable experiment. A failed required check remains failed until its
cause is accounted for. A retry is another recorded result, not permission to
erase the first. A useful counterexample leaves behind a replay when practical.
The gate identifies the exact artifact and environment it judged.

This discipline changes what a debugging session produces. Without it, an
engineer may understand a race for an afternoon and leave only a comment that
says “timing sensitive.” The next agent inserts a sleep and discards the
insight. With it, the investigation leaves a recorded input, an environment,
and a comparator. The failure becomes a regression test; the regression test
becomes a gate; the gate preserves the discovery for code nobody has written
yet.

The next two chapters establish the two sides of that experiment. First we
turn time, scheduling, randomness, failures, and external responses into named
inputs. Then we identify and freeze the artifact those inputs exercise.

## Source notes

[^nasem]: National Academies of Sciences, Engineering, and Medicine,
    [*Reproducibility and Replicability in Science*](https://doi.org/10.17226/25303),
    2019. NIST measurement terminology uses a different distinction; see
    [NIST Technical Note 1297, Appendix D1](https://www.nist.gov/pml/nist-technical-note-1297/nist-tn-1297-appendix-d1-terminology).

[^lamport]: Leslie Lamport, [“A High-Level View of
    TLA+”](https://lamport.azurewebsites.net/tla/high-level-view.html), and
    [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html),
    describe programs and concurrent systems as state machines with initial
    conditions and next-state relations.

[^therac]: Nancy G. Leveson and Clark S. Turner, [“An Investigation of the
    Therac-25
    Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf),
    *Computer* 26(7), 1993. The paper documents six accidents and reconstructs
    the timing-sensitive shared-state fault described here.

[^therac-race]: The Therac-20 contained related software, but its independent
    hardware interlocks tripped breakers instead of permitting the beam. Fritz
    Hager later gave a [first-hand
    retrospective](https://doi.org/10.1118/1.3469475) on the Tyler
    investigation.
