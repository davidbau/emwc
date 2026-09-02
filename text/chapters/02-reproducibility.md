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
impossible. Three weeks later the sequence preceded another fatal overdose.
Fritz Hager, the hospital physicist, asked the operator to repeat it.

At first he could not type fast enough. With practice he produced
`Malfunction 54` at will and measured more than 4,000 rads. A treatment was
180 rads.

Reproduction did not make the machine safe. It turned a disputed report into
a repeatable experiment. The operator's account became a counterexample to
the machine's safety argument. Software engineering begins here.

## Two kinds of promise

A machine-learned component promises performance over a distribution: the
expected score on inputs from \(D\) is at least \(\alpha\). Individual cases
may fail.
An ordinary mechanism promises a property for every admitted operation: for
all \(x\) in the admitted set, the invariant holds after running the program
on \(x\). An unauthorized request is rejected. A balance never crosses its
limit.

Types, transactions, access controls, and interlocks extend such promises
from one operation to the next. The Therac-25 delivered the correct treatment
in almost every session and was still unsafe. Safety is not an average.
Systems with learned parts need ordinary parts to enforce rules they may not
waive.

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

Writing \(n\) explicitly stops us from treating it as magic. Two photographs
of one scene contain different pixels because the input changed. Record the
pixels and the image processor faces a repeatable test.

A service can likewise receive time and delivery events through controllable
interfaces. The world remains unpredictable, but one history becomes
repeatable. We have not made the world deterministic. We have made a
comparison we can interpret.

A parser that returns the same wrong tree every time is reproducible.
Reproducibility supplies a controlled comparison. An agent may attribute a
new pass to its edit only when other causes were held fixed. With a race or a
remote service, two runs are two samples rather than an experiment.

Rerunning until green makes this worse. If a broken change passes a flaky
check with probability \(p\), then after \(k\) tries the chance of one pass is
\(1-(1-p)^k\). The evidence improves while the artifact does not.

## Give each choice an interface

Consequential choices in \(n\) need an interface where they can be recorded,
replayed, and varied. Code that calls a global clock secretly consults the
world. Code that accepts a `Clock` gives its caller control. The same move
applies to schedules, randomness, networks, and failures.

The seam can be too high or too low. A database test that swaps transactions
for a hash map replaces the behavior under study. A seam below every choice
turns the simulator into an operating system. The boundary belongs around the
choices that can change the claim, with production and test implementations
behind the same interface. We can then replay one history or vary one choice
without pretending the substitute is the whole system.

The `rr` debugger records system calls and signal timing for a Linux process,
then replays the execution deterministically.[^rr] A hardware counter delivers
each asynchronous event at the same instruction. A developer can run backward
to the write that produced a bad value. Because all threads run on one core,
`rr` cannot see truly parallel behavior.

## A trace that would not accept the story

In the Teleport project, I used LLM agents to port NetHack from C to
JavaScript. Given the same seed and keystrokes, every random call and every
80-by-24 screen had to agree in order.[^teleport] That was the experiment I
wanted to preserve.

A seed alone was not enough. One extra random draw would change every later
event, while a final screen might still match by accident. Each session
therefore captured the keys, random stream, and screen at every step. A
failure named the first random call where the executions disagreed.

When event ordering was wrong, agents added adapters that reinterpreted the
boundaries between steps. The real problem was an `async`/`await` chain that
never waited where the C program waited. The recorded trace did not accept
the agents' story. Deleting the workaround produced stable regressions at
named points and forced the investigation back to the actual event order.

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
