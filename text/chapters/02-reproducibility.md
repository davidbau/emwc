# Chapter 2: Reproducibility

In March 1986, a radiation-therapy operator in Tyler, Texas, typed `X` for
X-ray treatment, noticed that the prescription called for electrons, moved
the cursor back, and changed it to `E`. She did this quickly. The screen said
`beam ready`, and she turned on the Therac-25.

Inside the machine, two software tasks had disagreed. The keyboard task had
recorded the new mode, but the treatment task had already copied the old
X-ray parameters and spent eight seconds positioning the magnets. It fired
the high-current X-ray beam with the turntable in the electron position. The
console reported `Malfunction 54` and an apparent underdose. The operator
pressed `P` to proceed and delivered a second pulse.[^therac]

The manufacturer could not reproduce the failure and said an overdose was
impossible. Three weeks later the same editing sequence preceded another
fatal overdose. Fritz Hager, the hospital physicist, asked the operator to
show him exactly what she had typed. At first he could not type fast enough.
With practice he could produce `Malfunction 54` at will, and he measured more
than 4,000 rads before his instrument saturated. A prescribed treatment was
180 rads.

Reproduction did not make the machine safe. It did something more basic. It
turned a disputed report into a repeatable experiment. Before Hager found the
timing condition, the operator's account was treated as proof that she was
mistaken. Afterward it was a counterexample to the machine's safety argument.
Software engineering begins here.

## Two kinds of promise

A machine-learned component promises a level of performance over a
distribution: the expected score of the model on inputs drawn from \(D\) is
at least \(\alpha\). Individual cases may fail. We judge the system in
aggregate.

An ordinary software mechanism promises a property for every admitted
operation: for all \(x\) in the admitted set, the invariant holds after
running the program on \(x\). The implementation may be wrong and the
invariant may be modest, but the promise has a different shape. An
unauthorized request is rejected. A balance never goes below its limit. A
change is accepted only if it passes a declared gate.

Types, assertions, transactions, access controls, and interlocks extend such
promises from one operation to the next, and this is how a system can
promise more than any of its components. The Therac-25 delivered the correct
treatment in almost every session and was still unsafe, because safety is not
an average. Most systems with learned components need both kinds of promise.
The learned parts handle judgments that tolerate uncertainty. The ordinary
parts enforce rules the system may not waive.

## The hidden inputs

A program is reproducible when a declared artifact, input, and environment
produce the same relevant behavior. Write an execution as

\[
\tau = \operatorname{run}(P, x, n, e),
\]

where \(P\) is the program, \(x\) is the input we acknowledge, \(e\) is the
environment, and \(n\) is everything we usually call nondeterminism: clock
readings, random numbers, scheduling decisions, message arrival order,
failures, and the responses of other systems. The trace \(\tau\) is what
happened. An observation \(o = \pi(\tau)\) selects the part we will compare.

The point of writing \(n\) explicitly is to stop treating it as magic. Two
photographs of the same scene contain different pixels, but that does not
make the image processor nondeterministic. Taking another photograph did not
preserve the input. Record the pixels and the processor faces a repeatable
test. Timing is the same. A deployed service sees unpredictable delays; a
testable service obtains time and delivery events through interfaces a test
can control. We have not claimed the world is deterministic. We have made one
history repeatable enough to study.

Reproducibility is not correctness. A parser that returns the same wrong tree
every time is reproducible. What it supplies is a controlled comparison:
change one cause and see whether the consequence changes. An agent that
edits one file and reruns a failing test will attribute a pass to its edit.
That is justified only if the other causes were held fixed. If the test
depends on a race or a remote service, the two runs are not an experiment.
They are two samples.

Rerunning until green makes this worse. If a broken change passes a flaky
check with probability \(p\), then after \(k\) tries the chance of seeing at
least one pass is \(1-(1-p)^k\). The evidence improves while the artifact
does not, and an agent performs this selection faster than a person would:
retry, add a sleep, make a compensating edit, move on.

## Give each choice an interface

The remedy is to redraw the program's interface so that the consequential
choices in \(n\) cross a boundary where they can be recorded, replayed, and
varied. Code that calls a global clock has the hidden authority to consult
the world. Code that accepts a `Clock` says its caller controls time. The
same move applies to the scheduler, the random stream, the network, and the
disk: a production implementation consults the operating system, and a
controlled implementation reads from a script.

The hard design question is where to put the seam. Too high, and the test
replaces the behavior we meant to exercise; a database test that swaps
transactions for a hash map has crossed above the interesting part. Too low,
and the simulator becomes an operating system. Put the boundary around the
choices that can change the claim under test, and keep production and
controlled implementations behind the same interface.

Dinarte's debugging allocator, from the introduction, was this move applied
to memory. Heap corruption depends on hidden inputs, such as which block
happened to be adjacent and whether freed memory had been reused. An
allocator built for debuggability fixes those choices and checks them, so a
bug that once appeared one run in fifty fails every time, at the line that
caused it, with the evidence attached.

Sometimes we want to keep one execution of a real program rather than build
a simulator. The `rr` debugger records the results of system calls and the
timing of signals for a Linux process and replays the execution
deterministically, using a hardware counter of retired branches to deliver
each asynchronous event at the same instruction.[^rr] Mozilla built it for
Firefox. A developer can set a watchpoint and run backward to the write that
produced a bad value. Its price is that all threads run on one core, so it
cannot see truly parallel behavior.

## A trace that would not accept the story

In the Teleport project, I was porting NetHack, a C program of several
hundred thousand lines, to JavaScript using LLM agents. I wanted the port to
behave like the original: given the same seed and the same keystrokes, every
random number call and every 80-by-24 screen should agree, in
order.[^teleport]

A seed alone was not enough. If the JavaScript consumed one extra random
number during monster movement, every later event would differ, and a final
screen could still match by accident while hiding an earlier divergence. So a
recorded session captured the keys, the random stream, and the screen at
every step, and the useful failure was not “this game eventually looks
wrong” but “this is the first random call at which the two executions
disagree.”

That discipline mattered because agents are very good at explaining a moving
target. When the port's event ordering was wrong, agents added adapters that
reinterpreted the boundaries between recorded steps. The adapters made some
tests pass and came with confident explanations. The real problem was an
`async`/`await` chain that never waited for input where the C program
waited. The recorded trace was the source of resistance. It did not accept
the new story, and deleting the workaround produced stable regressions at
named points, which forced the investigation back toward the program's actual
event order.

That is the discipline in one sentence. The LLM need not produce the same
patch twice. Each patch must face the same evidence.

## Source notes

[^therac]: Nancy G. Leveson and Clark S. Turner, [“An Investigation of the
    Therac-25
    Accidents”](https://escholarship.org/content/qt5dr206s3/qt5dr206s3_noSplash_4453efa62859a16d187fa5e66d414ac2.pdf),
    *Computer* 26(7), 1993. Hager's retrospective is at
    <https://doi.org/10.1118/1.3469475>.

[^rr]: Robert O'Callahan et al., [“Lightweight User-Space Record and
    Replay”](https://arxiv.org/abs/1610.02144), 2016.

[^teleport]: David Bau, [“The Teleport
    Contest”](https://mazesofmenace.ai/announcement/), 2026.
