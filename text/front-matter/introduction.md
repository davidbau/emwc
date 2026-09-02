# Introduction: The Second Scaling Problem

A programmer can now hand an agent a goal and a repository and watch it
search the code, edit files, run tests, diagnose failures, and try again. Run
a dozen agents at once and the programmer starts to look like the lead of a
large implementation team. The agents do not sleep. They write code faster
than the person directing them can read it.

The questions this raises are old ones. When I arrived at Microsoft in 1993,
the first book I was handed was Fred Brooks's *The Mythical Man-Month*.
Brooks had managed IBM's OS/360. His law was that adding people to a late
project makes it later, and his remedy was the surgical team: one chief
programmer responsible for the design, supported by a few
specialists.[^brooks] The lesson I took away was that software teams should
be small.

Then I joined the Trident team, which was building a new engine for Internet
Explorer 4. I was about the seventh engineer. We wanted the web page to be
alive: its structure exposed to scripts, its content and style changeable
after loading. The result shipped in 1997 as Dynamic HTML, and with the
later `XMLHTTP` object it became the basis of what was eventually called
Ajax.[^trident] Microsoft had decided that the web might make the operating
system irrelevant, and the Internet Explorer effort around our small team
grew to more than six hundred people.

By Brooks's account this should have failed. It was an ambitious second
system, and we were adding people at extraordinary speed. Yet we shipped IE4,
then IE5, then IE6.

What made it work was not that six hundred people understood the browser.
Near a release, every proposed change went before the war team. A team got
about sixty seconds to explain the bug, justify fixing it now, and account
for the risk. The answer was yes or no. Approval was only the start. A change
then entered a queue in the test lab, where rows of physical machines
represented the configurations our customers actually used. When my change
reached the front, I had to be there. If a machine failed, I had to find out
why, minute by minute, or the change was bounced and the queue moved on.

Microsoft had not made Brooks's communication problem disappear. It had
turned much of the coordination among people into components with owners,
interfaces, a controlled queue, and test results that settled arguments
seniority could not.

Some of that machinery was invented by individual engineers. My friend
Dinarte Morais was troubled by two problems that a six-hundred-person team
could never fix by exhortation: memory leaks and performance degradation.
For memory, he replaced the system allocator in development builds with one
designed not for speed but for debuggability. A memory bug that once hid for
weeks now failed immediately and reproducibly, with enough evidence attached
that it was obvious what work would fix it. That made it hard for a bug to
hide, and just as important, it made it hard for an engineer to avoid fixing
one. For performance, he built a standard benchmark that ran on a clean set
of machines with a standard workload, and he attached a rule: any commit that
regressed the benchmark was rejected until the author recovered the
performance. Junior engineers complained that their feature was inherently
slow, that the customer requirement itself cost cycles. Dinarte would agree,
and then explain that they still had to get the performance back, even if
they had to steal it by making some unrelated part of the system faster.

Reproducibility, observability, verification, and incentives. Those were the
levers that kept a six-hundred-person effort improving over time instead of
decaying. A decade later I saw the same method at Google, where a proposed
change to search ranking was not argued about but measured: raters compared
old and new results side by side, and a live experiment exposed the change
to a sliver of traffic before anyone approved a launch.[^search]

The old large projects came with an organization. There were component
owners, test teams, release managers, and executives who could accept or
reject a risk. A programmer working with coding agents acquires the
code-production capacity of that organization without any of its structure.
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
behind them and read every line. It is to build the process through which
all that code becomes one system we still understand. In the era of LLMs, we
are all running a six-hundred-person engineering effort. We are all Dinarte.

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
