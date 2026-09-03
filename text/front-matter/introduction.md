# Introduction: The Second Scaling Problem

The secret for scaling up a massive software engineering project has
always been to recruit a Dinarte onto your team.

Who is Dinarte?

When working on the historic Internet Explorer project, that assembled a
team of 600 people to create a million-line codebase in a year.  The team
did their best to subdivide the problem into subteams, but a scriptable
web browser is a highly-integrated product, with tight interactions between
nearly every part of the system running in the same highly-visible process,
the code up being a monolithic mess in at least two ways.

Microsoft coder Dinarte Morais attacked two problems that exhortation could not
fix: memory leaks and performance degradation. He replaced the development
allocator with one built for debugging. Bugs that hid for weeks now failed
immediately and reproducibly, with evidence attached. He also built a
standard performance benchmark on clean machines. Any commit that regressed
it was rejected until its author recovered the performance, even elsewhere
in the system.

Junior engineers complained that a requested feature was inherently slow.
Dinarte would agree. Then he would explain that they still had to get the
performance back, even if they stole it from an unrelated part of the
system. His machinery made the property everybody's problem.

Reproducibility, observability, verification, and incentives. Those were the
levers that kept a six-hundred-person effort improving over time instead of
decaying. A decade later I saw the same method at Google, where a proposed
change to search ranking was not argued about but measured: raters compared
old and new results side by side, and a live experiment exposed the change
to a sliver of traffic before anyone approved a launch.[^search]

Old large projects came with component owners, test teams, release managers,
and executives who accepted risk. A programmer with coding agents acquires
that code-production capacity without its structure.
This is the second scaling problem. The first was coordinating hundreds of
programmers. The second is controlling more machine-written code than the
responsible engineers can read.

The techniques for this problem already exist. Build gates, ownership
boundaries, simulators, type systems, and independent tests were invented
for systems nobody could read in full, and one engineer can now need them on
the first day of a project.
The thesis of this book is that when machines write more code than people
can read, software engineering is the discipline that keeps the resulting
complexity under intentional human control: understand the system, say what
it should do, expose the mismatches, and build a process that improves both
the system and our understanding of it.

That last clause matters. The agent will usually repair the bug in front of
it. The engineer must decide what the failure taught and put the lesson
somewhere it will outlive the conversation: a schema, a static rule, a
simulator, a revised specification. A system improves when its process
retains such discoveries instead of rediscovering them one patch at a time.

In the test lab, I sat beside the queue because one change could occupy a
roomful of machines before it was allowed into the product. Coding agents can
fill that queue at a rate we could not have imagined. Our job is not to stand
behind them and read every line.

It is to build the process through which all that code becomes one system we
still understand. In the era of LLMs, we are all running a six-hundred-person
engineering effort. We are all Dinarte.

## Source notes

[^brooks]: Frederick P. Brooks Jr., *The Mythical Man-Month* (Addison-Wesley,
    1975), “The Surgical Team” and “The Second-System Effect.”

[^trident]: Microsoft, [“Microsoft Demonstrates Dynamic HTML Technology at
    Site Builder
    Conference”](https://news.microsoft.com/1996/10/28/microsoft-demonstrates-dynamic-html-technology-at-site-builder-conference/),
    October 28, 1996.

[^search]: Google, [“How insights from people around the world make Google
    Search
    better”](https://blog.google/products-and-platforms/products/search/raters-experiments-improve-google-search/),
    2020.
