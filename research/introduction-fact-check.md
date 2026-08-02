# Introduction fact-check notes

These notes support `text/front-matter/introduction.md`. They are working notes, not
publication-ready endnotes.

## Brooks and team size

The draft deliberately does **not** say that Brooks recommended a maximum team
size of five. Chapter 3 of *The Mythical Man-Month* discusses Harlan Mills's
ten-person “surgical team,” then has a section titled “Scaling Up” that asks how
the concept can be used when several hundred people are brought to bear on a
job. The durable Brooks claim is about communication and coordination costs,
including the familiar law about adding people to a late project.

Sources:

- Fred Brooks, [*The Mythical Man-Month* (scanned text hosted by Carnegie
  Mellon)](https://www.cs.cmu.edu/afs/cs.cmu.edu/academic/class/15712-f17/www/papers/mythicalmanmonth00fred.pdf),
  especially Chapter 3, “The Surgical Team.”
- [Chapter 3 table of contents and preview](https://www.oreilly.com/library/view/mythical-man-month-the/0201835959/ch03.xhtml),
  O'Reilly.

The formulation in the introduction treats “teams should be small” as David's
recollection of what he took from the book at age twenty-three, not as a direct
quotation or exact statement by Brooks.

The revised introduction moves Brooks's more nuanced scaling point until after
the Internet Explorer story. It also invokes the “second-system effect” as a
way of describing the ambition of the Trident rewrite, not as a sourced claim
that Brooks himself analyzed Trident.

## Trident and Dynamic HTML

The introduction treats the initial team size, David's approximate place on
the team, and the rewrite of the IE3 engine as personal recollection. Public
sources support the less personal surrounding facts: MSHTML/Trident was the new
engine introduced with Internet Explorer 4, and Microsoft documentation
describes Dynamic HTML as introduced with IE4 to allow pages to respond to
client-side events.

Sources:

- Microsoft Learn, [“Dynamic HTML in IIS”](https://learn.microsoft.com/en-us/previous-versions/iis/6.0-sdk/ms525542%28v%3Dvs.90%29).
- Microsoft Security Response Center, [“The MSHTML Host Security FAQ”](https://www.microsoft.com/en-us/msrc/blog/2009/04/the-mshtml-host-security-faq-part-i-of-ii/), identifying Trident as Internet Explorer's rendering engine.
- U.S. Department of Justice, [*United States v. Microsoft* proposed findings](https://www.justice.gov/atr/us-v-microsoft-proposed-findings-fact), which identify Trident as Microsoft's code name for MSHTML.DLL and quote contemporary discussion of it as an HTML rendering and manipulation engine.

The sentence connecting this work to Ajax and the modern web platform is
deliberately about lineage and later terminology. It does not claim that one
Trident API was literally renamed “HTML5,” or that the Trident team alone
invented Ajax.

## Microsoft war teams

The general description of the war-team process is corroborated by Microsoft
accounts. A war team was a ship-quality oversight group, normally with a
representative from each product area. It decided which bugs to fix, which
features to cut, how to allocate resources, and whether to move a release date.
Meeting frequency increased to daily or several times per day near release.

Sources:

- Alan Page, Ken Johnston, and Bj Rollison, [*How We Test Software at
  Microsoft*, sample chapter](https://www.microsoftpressstore.com/content/images/9780735624252/samplepages/9780735624252.pdf),
  section “Shipping Software from the War Room.”
- Raymond Chen, [“You can't fight in here; this is the War
  Room!”](https://devblogs.microsoft.com/oldnewthing/20081111-00/?p=20243),
  Microsoft DevBlogs.

Public Department of Justice exhibits also contain 1997 email sent to an
“IE 4.0 War team,” confirming the name was in use for the product at that time:

- [Microsoft email exhibit concerning IE 4.0](https://www.justice.gov/sites/default/files/atr/legacy/2006/03/03/722.pdf),
  January 1997.

Raymond Chen's account is also useful for the operational detail that war
meetings could increase from weekly to daily or several times per day as a
release approached, and that an engineer could be called in to explain a new
bug personally.

## Identity of the meeting chair

Not resolved. Searches did not produce a reliable source identifying a woman
who had managed Windows 95 and then ran the Internet Explorer release war
meetings. Public histories identify Brad Silverberg, David Cole, and Joe
Belfiore in major Windows 95 and Internet Explorer management roles, but none
matches the recollection. The draft therefore preserves the personal memory
without supplying a name. Do not insert one without confirmation from David or
a primary source.

## Career details

The compact career paragraph is supported by David's public CV and biography:

- [David Bau's CV](https://baulab.info/cv.html)
- [David Bau's biography](https://davidbau.com/about/david_bau.html)
- [Pencil Code team](https://pencilcode.net/team.html)

The introduction uses personal recollections for the size and timing of the IE
team, the sixty-second bug-fix presentations, the physical test lab and commit
queue, and the Google search review process. Those details should be checked
against David's own records or colleagues before copy editing for publication.

## Working-engineer perspective

The introduction now states explicitly that the book covers a technical slice
of software engineering rather than the entire job. Gregor Hohpe's
[*37 Things One Architect Knows About IT Transformation*](https://architectelevator.com/book/37things/)
is a model for the desired altitude: move between technical mechanism,
organizational structure, communication, authority, and change without
turning the book into a survey of management topics. Hohpe's “Architect
Elevator” describes the translation needed between the technical engine room
and the places where strategy and authority reside. This book should maintain
that awareness while remaining focused on reproducibility, observation,
specification, verification, testing, and controlled change.
