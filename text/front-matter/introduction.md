# Introduction: The Second Scaling Problem

As I write this, large language models are redefining what it means to be a
software engineer.

A programmer can now give an agent a goal and a repository, then watch it
search the code, edit files, run tests, diagnose failures, and try again. Run
dozens of agents at once and one person begins to look less like an individual
programmer and more like an architect, project manager, and lead engineer for a
large implementation team. The agents do not sleep. They can produce code
faster than their human lead can possibly read it.

Responsibilities that once arrived after years of experience now arrive on the
first day. How should the work be divided? Which interfaces must remain stable?
How do we know that several independently plausible changes still make one
system? Which evidence is good enough to release? What should happen when the
system fails in a way nobody understands?

In that sense, we are all senior engineers now, whether or not we are ready.

This sounds like a new problem. It is also an old one.

When I arrived at Microsoft in 1993, one of the first books I was given to read
was Fred Brooks's *The Mythical Man-Month*. I was a recent college graduate and
eager to learn how real software was built. The lesson I carried away was
simple: software teams should be small. As a team grows, the number of
relationships grows faster than the number of people. Eventually everybody is
talking, coordinating, and waiting instead of programming.

Not long afterward, I joined the Trident team.

Trident was the new browser engine being built for Internet Explorer 4. It was
a wholesale replacement for the engine behind Internet Explorer 3, and it had
all the ingredients of what Brooks called the *second-system effect*: after
building one system, engineers are tempted to put every postponed ambition
into its successor.

By my recollection, I was about the seventh engineer on the team. We were full
of ideas about what a browser should become. HTML had been treated mainly as a
language for painting a static page. We thought the page should be alive: its
structure should be exposed to programs, its contents and style should change
in response to events, and the browser engine itself should be a programmable
component. This work helped establish what Microsoft called Dynamic HTML.
Related APIs and programming patterns would later be described as Ajax, and
many of the underlying ideas would become ordinary parts of HTML5 and the
modern web platform.

It was not a modest rewrite. Microsoft had concluded that the web might make
the operating system irrelevant, and the company was determined not to become
irrelevant with it. We were trying to catch Netscape while also changing what
a web browser was. The Internet Explorer effort around our small team grew to
more than six hundred people.

The project seemed to violate Brooks's warnings in both directions. We were
building an ambitious second system and adding people at extraordinary speed.
And yet we shipped Internet Explorer 4, followed by 5 and 6, with Trident at
their center.

Near a release, proposed changes went before the war team. The meeting was run
by a formidable project manager who had worked on Windows 95. I have forgotten
her name, but I have not forgotten the format. A team would come in and get
about sixty seconds to explain a bug, justify fixing it now, and account for
the risk. The answer was yes or no. Nobody got to merge a late change merely
because its author cared deeply about it.

Approval was only the start. I remember late nights in the Internet Explorer
test lab, where rows of physical computers represented the hardware and
software configurations our customers actually used. A change entered a queue
and moved through builds and tests. When my change reached the front, I needed
to be ready. If a machine failed, I had to find out why, minute by minute, or
the change would be bounced and the queue would move on without it.

At first I thought this proved Brooks wrong. Of course it did not. Brooks had
also asked how hundreds of people could be organized to build one system.
Microsoft had not made the communication problem disappear. The six hundred
people were not one six-hundred-person conversation. The work was divided into
components with owners. A small group made release decisions.
Changes moved through a controlled queue. Test results settled arguments that
could not be settled by confidence or seniority. A failed change could be
removed without stopping everybody else.

This was not always pleasant, and it did not always produce beautiful
software. It did produce a browser, on a fixed schedule, from a codebase too
large for anybody to understand as a whole. Microsoft had learned how to turn
some of the coordination among people into rules, interfaces, records, and
machines.

A decade later I saw a different version of the same method at Google. Search
engineers regularly had creative ideas for changing the ranking algorithm.
The best ideas were presented to a small group of senior search leaders who
asked hard questions about the evidence. An idea that sounded good was not
enough. There were experiments, measurements, comparisons, and staged
launches. Again, a large engineering organization was able to move quickly not
because every engineer agreed, but because it had built a disciplined way to
turn disputed claims into evidence and decisions.

I spent more than twenty years as a software engineer. At Microsoft I worked
on Internet Explorer and ASP.NET. At a startup and then at BEA, I helped design
WebLogic Workshop and created XMLBeans. At Google I worked on ranking
algorithms for web search and image search, and I led the early Google Talk
effort. I also created Pencil Code, a programming environment for students.
These systems had different purposes, but the difficult part was rarely the
act of typing the code. The difficult part was arranging the work so that many
changes, made by many people over many years, continued to form one working
system.

In 2015 I left Google for academia. I am now a professor of computer science,
and much of my research has tried to unravel what large neural networks learn
inside: where a model stores a fact, how it represents a concept, and why it
produces one answer rather than another.

This book is about a different problem: what those models are doing to the
practice of software engineering.

The old large projects came with an organization. There were component owners,
test teams, release managers, war rooms, design reviews, production engineers,
and executives who could accept or reject a risk. A programmer working with
coding agents can acquire the code-production capacity of such an organization
without acquiring any of its surrounding structure.

Coding agents create a second scaling problem. The first was coordinating
hundreds of human programmers. The new problem is controlling more
machine-produced code than the responsible engineers can read.

This book joins the new practice of directing LLM agents with the established
practice of large-scale software engineering. Directing agents means granting
authority, supplying context, interpreting their actions, and deciding when
to intervene. Large-scale engineering means constructing a system that can
be understood, tested, released, diagnosed, and changed even though no one
person knows all of its code.

It is not enough to have agents review one another. More production creates
more work to integrate and more places for errors to hide. Nor can the human
stand behind the agents and read every line. Build gates, release procedures,
ownership boundaries, and independent tests existed precisely because nobody
could read every line then either.

Producing code is not the same thing as producing software. A large program
must keep working after the conversation that created it is forgotten. It must
behave correctly on cases its authors did not anticipate. It must survive
changes made by people—or machines—that do not understand the whole system. It
must be possible to diagnose, repair, and improve without starting over.

This book is about the engineering practice that must surround machine-written
code. It is not a collection of prompting tricks. A good prompt can improve a
candidate change, just as a good sixty-second presentation could improve the
odds of getting a bug fix approved by the war team. The presentation did not
make the change safe. Independent builds, tests, and review gates supplied the
evidence for accepting it.

This is only one slice of software engineering. Engineers spend their days
clarifying needs that arrive disguised as solutions, fitting changes into old
systems, explaining tradeoffs to people with different responsibilities,
responding to failures, planning migrations, and finding out which decisions
they are actually empowered to make. Technical and organizational structure
cannot be pulled apart cleanly. An invariant without an owner will eventually
be waived. A test nobody trusts will not settle an argument. A release gate
that takes three days will be bypassed when the schedule tightens.

The slice examined here is the construction of trustworthy technical evidence:
how to make an execution repeat, expose the facts that matter, state decisions
precisely, reject forbidden artifacts, search for counterexamples, and keep
some judgment independent of the machine that produced the code. These methods
do not replace communication, operations, product judgment, security, or
organizational change. They make disputed technical claims explicit and
testable. A disagreement is easier to resolve when the claim has a name, an
owner, and a reproducible experiment.

The central requirement is reproducibility. A test result is useful only if
the same test can be run again. A comparison is useful only if the two sides
are exposed to the same conditions. A bug can be localized only if the path to
the bug can be replayed. Software engineering scales because ordinary programs
repeat their behavior cheaply and because each layer can rely on the layers
below it to keep doing what they did before.

An LLM does not have this property. Ask it the same question twice and it may
take two different paths. This unpredictability is useful: it lets the model
handle cases nobody knew how to specify in advance. But the unpredictability
must end at the artifact. The tool is unpredictable. The artifact must not be.

Without that boundary, machine-written development becomes machine learning by
hand. Generate a candidate, run a score, keep whatever looks better, and try
again. If the execution inputs and artifact identity change between trials,
the scores do not compare the same experiment. If no evidence is reserved from
the producer, a higher score need not predict behavior on the next case.

The technical discipline developed in this book begins by identifying the
artifact under test and controlling or recording the inputs to its execution.
We decide what facts about the system must be visible. We build checks that a
machine can run for us. We reserve tests and reviewers that are not
allowed to help create the answer. We keep each change within the distance our
checks can see. We structure the code so pieces can be evaluated separately.
And we use human attention for the work that remains scarce: deciding what
matters, choosing what to measure, and understanding failures well enough to
improve the system around the next change.

In the Internet Explorer lab, I sat beside the queue because one change could
occupy a roomful of machines before it was permitted to join the product.
Today's coding agents can fill that queue at a rate we could not have imagined.
Our task is not to stand behind them and read every line. It is to build a
system that makes every important claim face evidence before the code is
allowed through.
