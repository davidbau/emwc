# Introduction: The Second Scaling Problem

As I write this, large language models are redefining what it means to be a
software engineer.

A programmer can now give an agent a goal and a repository, then watch it
search the code, edit files, run tests, diagnose failures, and try again. Run
dozens of agents at once and one person begins to look less like an individual
programmer and more like an architect, project manager, and lead engineer for a
large implementation team. The agents do not sleep. They can produce code
faster than their human lead can possibly read it.

Questions about decomposition, interfaces, integration, release evidence, and
unexplained failures now arrive on the first day. These are old questions.

When I arrived at Microsoft in 1993, one of the first books I was given to read
was Fred Brooks's *The Mythical Man-Month*. I was a recent college graduate and
eager to learn how real software was built. Brooks had managed IBM's OS/360
project; his famous law was that adding people to a late project makes it
later, because the newcomers must be taught and the communication paths
multiply. He proposed a “surgical team”: one chief programmer responsible for
the system's conceptual integrity, supported by specialists rather than ten
programmers independently negotiating every decision.[^brooks] The lesson I
carried away was simpler: software teams should be small.

Not long afterward, I joined the Trident team.

Trident was the new browser engine being built for Internet Explorer 4, a
wholesale replacement for the engine behind Internet Explorer 3. It had all
the ingredients of what Brooks called the *second-system effect*: the second
designer has both confidence and a backlog, and tries to include every feature
deferred from the first system.

By my recollection, I was about the seventh engineer on the team. We were full
of ideas about what a browser should become. HTML had been treated mainly as a
language for painting a static page. We thought the page should be alive: its
structure should be exposed to programs, its contents and style should change
in response to events, and the browser engine itself should be a programmable
component. This work helped establish what Microsoft called Dynamic HTML.
Scripts could address the document as an object tree, change elements and
style after loading, and respond to events without fetching a new page.
Microsoft demonstrated the technology in 1996 under Trident's internal name
and shipped it in IE4 in September 1997. Joined with Microsoft's later
`XMLHTTP` request object, the same programmable-page model became the basis of
what was later named Ajax.[^trident]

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
asked hard questions about the evidence. Raters compared old and proposed
results side by side; live experiments exposed a change to a small fraction of
traffic; engineers examined several metrics before approving a launch. The
ratings did not directly reorder live results. They were evidence about a
proposed algorithm.[^search-evaluation] A large engineering organization could
move quickly because it had a disciplined way to turn a disputed claim into an
experiment and a decision.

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
practice of large-scale software engineering. Agents cannot solve the scaling
problem merely by reviewing one another, and a person cannot read every line.
Build gates, ownership boundaries, simulators, type systems, and independent
tests were invented for systems nobody could read in full. They are no longer
techniques reserved for unusually large organizations. One engineer can need
them on the first day of an agent-written project.

When machines write more code than people can read, software engineering keeps
the resulting explosion of complexity under intentional human control:
understand the system, express what it should do, expose mismatches, and build
a process that improves both the system and our understanding of it.

This is not a loop of bug reports and patches. A failure can contradict the
implementation, but it can also contradict the specification, the design, the
architecture, the observation, or our idea of the problem. The agent will
usually repair the immediate bug. The engineer must decide what the failure
has taught and put that discovery into a form that changes future work. A new
domain distinction may belong in a schema; a recurring misuse in a type or
static rule; a race in a deterministic simulator; a misunderstood outcome in
a revised specification. The system improves when its process can retain such
discoveries rather than rediscover them one patch at a time.

The book begins at the bottom of this process. An experiment must repeat before
two runs can support a comparison. The system must reveal the state and events
that distinguish success from failure. Its important decisions need compact,
durable languages that both people and machines can use. Testing must search
for cases that contradict the current artifact, while holdouts keep some of
that evidence outside the builder's reach. Coverage and profiles show where
the account remains thin; simulation constructs worlds that reach those
places; verification turns selected parts of the specification into artifact
constraints. Small changes and checkable architecture let each discovery
survive the next one.

Human responsibility runs through the entire process. Engineers decide which
differences deserve names, which promises must hold in every admitted case,
which uncertainty is acceptable, and which result means that the project has
misunderstood what it is building. That work cannot be delegated to the system
whose behavior is in question.

This is only one slice of software engineering. Engineers still clarify needs
that arrive disguised as solutions, fit changes into old institutions, explain
tradeoffs, operate services, plan migrations, negotiate authority, and live
with consequences outside the repository. Technical and organizational
structure cannot be pulled apart cleanly. An invariant without an owner will
eventually be waived. A test nobody trusts will not settle an argument. A gate
that takes three days will be bypassed when the schedule tightens.

In the Internet Explorer lab, I sat beside the queue because one change could
occupy a roomful of machines before it was permitted to join the product.
Today's coding agents can fill that queue at a rate we could not have imagined.
Our task is not to stand behind them and read every line. It is to build the
technical and human process through which all that code can become one system
that we continue to understand and deliberately improve.

## Source notes

[^brooks]: Frederick P. Brooks Jr., *The Mythical Man-Month* (Addison-Wesley,
    1975), especially “The Surgical Team” and “The Second-System Effect.” The
    proposed surgical team had ten people; it was not a five-person limit.

[^trident]: Microsoft, [“Microsoft Demonstrates Dynamic HTML Technology at
    Site Builder
    Conference”](https://news.microsoft.com/1996/10/28/microsoft-demonstrates-dynamic-html-technology-at-site-builder-conference/),
    October 28, 1996. Internet Explorer 4 shipped the Trident/MSHTML engine in
    1997. The later `XMLHTTP` control allowed a script to exchange data without
    navigating the page; the name *Ajax* came later.

[^search-evaluation]: Google, [“How insights from people around the world make
    Google Search
    better”](https://blog.google/products-and-platforms/products/search/raters-experiments-improve-google-search/),
    2020, and [“Search Engine Testing and
    Evaluation”](https://www.google.com/search/howsearchworks/how-search-works/rigorous-testing/).
