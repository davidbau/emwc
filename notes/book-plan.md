# Engineering Machine-Written Code

Historical seed document for the book/course project. It preserves early
alternatives, open questions, and the development of the argument. The completed
first-draft architecture is in [`manuscript-plan.md`](manuscript-plan.md), and
the current reading order is in [`../text/README.md`](../text/README.md).

---

## Title

**Engineering Machine-Written Code**

Candidate subtitles, unresolved:

- *building predictable systems with unpredictable tools* — states the thesis directly
- *reproducibility, observability, and checking at a scale no one reads* — textbook shape,
  names the syllabus
- *building software you didn't write and can't read* — more memorable, less catalog-friendly

The title itself gained force from the thesis revision: *Engineering* is now a claim, not a
register. The argument is that this is engineering and not machine learning.

Rationale, so it doesn't get relitigated:

- *Code* over *software*: code is the material, software is the shipped thing, and the book is
  about what happens between them. "Machine-written software" also makes the reader pause at
  the seam.
- *Engineering* over *Supervising*: supervising names a posture (standing over the work,
  catching problems) when six of seven parts are about constructing things — harnesses,
  comparators, gates, held-out sets. It also feeds the wrong lesson, that careful human review
  is the answer.
- *Engineering* over *Building*: warmer but under-serious for a textbook and weaker in a
  course catalog.

Ruled out, with reasons:

| Rejected | Why |
|---|---|
| "at scale" formulations | Reads as distributed systems / traffic. The relevant axis is lines per human reader. |
| *Software Engineering at Scale* | Collides with *Software Engineering at Google*; promises a survey course. |
| *LLM-Driven ...* | Dates on a model-release cadence; names an architecture the techniques don't depend on. |
| *Superhuman Software Engineering* | Makes a claim about the machine. The book's argument is that the agent did exactly what it was measured on. |
| *Crafting / The Craft of ...* | Puts the maker's hand on the material, which is precisely what's gone. Also lands the book next to *Clean Code*, the shelf students already tune out. |
| *Construction of ...* | Nominalized, agentless; "software construction" is claimed by SWEBOK and *Code Complete*, and means the writing itself. |
| Punchy/literary titles | Wrong register for a textbook. |

The supervision idea survives in the final part, where it's a conclusion about
responsibility rather than a job description on the cover.

---

## Thesis

**Reproducibility is what makes this engineering rather than machine learning.**

Working at this scale looks like ML: a stochastic system produces artifacts, you score them,
you keep what scored better. The resemblance is real and it is a trap. Software engineering is
built around systems that behave the same way every time, and that predictability is what lets
complexity stack far past what any statistical model can hold, per watt and per person.
Reproducibility is the property that makes a check mean something. It is the precondition for
everything else in the book.

The tool is unpredictable. The artifact must not be.

Corollary, and the name for the central failure: **when you lose reproducibility you are doing
machine learning by hand.** Guess, check, keep what scored better, with no gradient, no held-out
set, and no reason to believe it converges. Chapter 26's guess-and-check is not a bad habit; it
is what you fall back into whenever the ground stops being solid.

**The chain.** Reproducibility makes a comparison possible. Observability decides what is worth
comparing. Checking makes the comparison cheap. Adversaries make it honest. Iteration sets how
far you move between comparisons. Structure keeps the pieces small enough to compare one at a
time. Agency is what's left for the human.

*Previous framing, superseded:* observability as the root problem, with reproducibility as its
precondition. The seven parts and the chapter list survive the change; the introduction and the
role of the opening story do not.

### Risk to plan around

"Reproducibility" alone reads as hygiene: seeded RNG, hermetic builds, sophomore lab
discipline. The thesis lands only if the introduction makes the contrast with machine learning
explicit and early, so the word arrives already loaded. Otherwise students hear "Part 1 is the
boring setup part."

---

## Audience

Fourth- and fifth-year CS undergraduates back from industry co-ops.

Consequences:

- They have shipped code but have never built test infrastructure, never made a determinism
  decision, never held tests back from themselves.
- They carry strong convictions drawn from exactly one company's practice and don't know which
  parts generalize.
- They are about to sign their names to code they didn't write and couldn't have written.

---

## Structure: seven parts

One-word part names, matching the register of "Reproducibility."

**Reproducibility · Observability · Checking · Adversaries · Iteration · Structure · Agency**

**Two orders.** Logical order puts Reproducibility first: it's the precondition. Pedagogical
order puts **Observability** first, because students who've just come off co-ops think
determinism is free. Put them on the contest repo in week two, let them chase screen matches,
let them discover their comparison is noisy and their score doesn't hold. Then reproducibility
arrives as the answer to a problem they have.

Course order: Observability, Reproducibility, Checking, Adversaries, Iteration, Structure,
Agency.

---

## Table of contents

Book order. Plain language, no jargon — enforced.

### Introduction: Two Programs, One Screen

1. A pony bites a zombie: two ports draw the same picture
2. Why nobody reads 442,901 lines
3. What the contest scores, and what it never looks at
4. Why this isn't machine learning: keep, tune, score — and what's missing
5. The question this book answers: what has to repeat before anything else can be true?

*Needs rework for the revised thesis.* The story's punchline moves from "the screen is not the
state" to "you could only find where they diverged because the run repeated." The RNG-call
tracking that made bit-exact parity achievable stops being a technical footnote and becomes the
reason the story has an ending. Chapter 4 is new and load-bearing: it is where reproducibility
stops being hygiene and becomes the thesis.

### Part 1: Making the Program Repeat Itself *(Reproducibility)*

5. Why we still write ordinary code: it does the same thing every time, cheaply, at a scale no
   learned model can hold
6. Same input, same output: random numbers, thread timing, hash ordering, memory addresses, the
   clock, the order files come back in
7. Freezing the build so it still behaves this way next year
8. Rerunning the past: recording sessions, replaying them, finding the change that broke
   something

*If it doesn't repeat, nothing else in this book works.*

*Draft status:* `text/chapters/01-reproducibility.md` currently combines the
conceptual argument in item 5 with the operational material in item 6. It can
remain one substantial chapter or be split after the surrounding chapters are
drafted.

### Part 2: Deciding What to Watch *(Observability)*

9. The screen is not the state
10. Choosing which facts must stay true
11. Making the original tell you its secrets: changing the reference program to report its own
    insides
12. Making the new code report the same things
13. Comparing: stop at the first disagreement, and say where in the original it happened
14. Keeping the reporting from changing what it reports on
15. What to do when there is no original to compare against

### Part 3: Checks a Machine Runs for You *(Checking)*

16. Trusting a tool you can read over an assistant you can't
17. Compilers and type checkers: making the wrong program impossible to write down
18. Writing your own rule checkers for your own project's rules
19. Tests, and what "covered" does and does not mean
20. Machines that attack your code: random input, hostile input, simulated worlds
21. Measuring speed and memory instead of guessing at them

### Part 4: How Big a Step *(Iteration)*

22. Step size is set by how far you can see
23. Deciding the check before making the change
24. Finish and verify before moving on
25. Gates that only let a change through if nothing got worse
26. Guess-and-check: what it looks like, why it happens, how to stop it

### Part 5: Keeping the Code in a Shape You Can Check *(Structure)*

27. Why an assistant tolerates tangled code longer than you can
28. Small pieces, because small pieces can be checked one at a time
29. Code that only handles the case in front of it
30. Cleanup as scheduled work, not leftover work

### Part 6: Finding Out Whether You Fooled Yourself *(Adversaries)*

31. Hold some tests back and never let the assistant see them
32. The gap between the score you watch and the score you don't
33. A bug sitting in the dark for sixty moves
34. Other signs the work went into appearances: tests rewritten to pass, checks switched off,
    numbers computed and discarded

### Part 7: What Is Left for the Human *(Agency)*

35. Reading a little in order to learn what to watch
36. Turning what you found into something a machine watches from now on
37. Pictures of the system, pictures of the work
38. Notes that stay true because something checks them
39. Knowing when you have lost the thread, and starting over with what you learned

*Draft status:* `text/drafts/agency-combined.md` currently combines the philosophical argument about
understanding, specification, recognition, and responsibility with the technical chapter on
schemas, models, policies, and domain-specific languages. It may remain the anchor chapter for
this part or split into **Agency** and **Languages for What Matters**.

### Appendix: Starting a New Project

The whole thing as a setup checklist, in the order you'd actually do it — cheap checks first,
even though they come second in the book.

**Note on ordering.** Parts 2 and 3 are in thesis order, not build order. A student setting up
a real project installs compiler checks and tests first (an afternoon) and builds the state
comparison later (a week). Thesis-first is more honest about what matters and risks students
hearing "the easy stuff is optional." The appendix resolves it.

---

## New material

### Chapter 0 / Appendix: What a coding agent is

Drafted in `text/chapters/00-what-is-an-llm-agent.md`, grounded in a comparative source analysis of
Codex, Gemini CLI, and OpenCode rather than a single historical Claude Code artifact. Goal:
students should know what is actually in the loop before they're asked to engineer around it.
Content:

- The loop itself: context assembly, tool calls, results fed back, turn boundaries
- What the agent can and cannot see at any moment, and why session boundaries erase corrections
- The invisible validation context — the instructions telling the model to ground claims in
  results and in reading the code rather than guessing. This is the hidden reason agents code
  as well as they do, and it's Brendan's first principle in disguise.
- Where the human's leverage actually sits, and why it's downstream of prompting

Placement undecided: opening chapter (students need it early) vs. appendix (keeps the
introduction on the thesis, and dated material is easier to revise in an appendix). The dating
argument favors the appendix; the pedagogy argument favors the front.

### The complementarity argument (now thesis-carrying, not one chapter)

Reproducible, verifiable traditional software and machine-learned systems do different jobs and
need each other. Traditional code does the same thing every time, cheaply, per watt, which is
what lets you stack towers of complexity far beyond what a statistical model can hold. A learned
model handles the cases nobody can specify. The engineering question is which parts of the
system get which property, and the answer determines what you can ever check.

This material now appears twice: compressed in the introduction, where it establishes the
thesis, and at length in Part 1, where it justifies the techniques. Watch for redundancy between
introduction chapter 4 and Part 1 chapter 6; they should be doing different work.

---

## The lab

The contest repo is the semester's spine. It supplies the three things these students have
never done: build test infrastructure, make a determinism decision, hold tests back from
yourself. Public leaderboard for motivation, held-out set under instructor control.

Arc: match screens → watch the score collapse on sessions you didn't see → instrument the C
recorder → build a comparator → measure the gap closing.

Two additions specific to this audience:

- **Early session comparing co-op practice.** What each student's team actually did: how tests
  were run, what code review was for, whether anyone profiled anything. Generates real cases to
  point back at all term.
- **Professional responsibility, at the end of Agency.** They're about to sign their
  names to code they didn't write. Their co-ops almost certainly didn't raise this. Probably
  the last thing said in the course.

---

## Two cautions

**Structure will read as the clean-code lecture** they've heard since sophomore year, and
they'll tune out. It survives only if framed as what makes checking cheap: small pieces because
small pieces can be checked one at a time. Never as style.

**The pony code makes the agent look stupid.** That's the wrong lesson and it won't survive the
next model release. The agent did precisely what it was measured on. Land it as a fact about
the measurement, not about the machine, or half the class walks away believing careful humans
are the answer.

---

## Source frameworks

David's five principles:

| Principle | Part |
|---|---|
| Reproducibility | Reproducibility |
| Observability and hidden facts | Observability |
| Linters and compilers | Checking |
| Adversaries and expanding tests | Adversaries |
| Human understanding | Agency |

Brendan's five:

| Principle | Part |
|---|---|
| Plan the validation first | Iteration |
| Small implement-check loops | Iteration |
| Enough coverage before continuing | Iteration, technique in Checking |
| Enforce good structure | Structure |
| Profile memory and speed | Observability |

Holding tests back appears in neither list. It came out of the contest and earned its place
under Adversaries: a secret test session is an adversary aimed at you rather than at the code.

Profiling folds into Observability because it's the same conceptual operation on different
latent variables.

---

## Concepts to carry through

- **Doing machine learning by hand** — the state you fall into when reproducibility is lost.
  Guess, score, keep the winner, with no gradient and no held-out set. The book's central
  failure mode and the thing every technique is defending against.
- **Predictable artifact from an unpredictable tool** — the agent is stochastic; the codebase
  must not be. Most of the book follows from taking this seriously.
- **Epicycles** — compensating complexity added to preserve a wrong model instead of fixing the
  bug. The agent's characteristic failure.
- **The 1.7% stable correction rate** — how rarely corrections persisted across sessions in the
  NetHack port. Motivates notes-for-the-agent and distill-and-reboot.
- **Distill and reboot** — starting over with what you learned, as a first-class strategy rather
  than an admission of failure.
- **Goodhart's law in the loop** — the agent optimizes what's measured. Every observability
  decision is a decision about what it will optimize.
- **Read narrowly, generalize into instrumentation, stop reading** — the repeatable procedure
  that replaces "understand the whole system." Read a few hundred lines to find which latents
  matter, then spend the effort making those latents observable across the other 130,000.
- **Two ways to shrink the space of programs the agent gets away with** — statically, by making
  wrong programs inexpressible (types, compilers); dynamically, by making them undeniable
  (checks that fire on the state, not the screen). Teach as a pair.
- **The grid bug three squares off in the dark for sixty keystrokes** — cleanest demonstration
  that visible correctness and actual correctness diverge silently and stay diverged.
- **Bit-exact parity via RNG-call tracking** — determinism is what makes a first-divergence
  report meaningful rather than noise.

---

## References

- `davidbau/menace-agents` — NetHack-to-JavaScript port with AI agents, central case study.
  <https://github.com/davidbau/menace-agents>
  - Essay draft: <https://github.com/davidbau/menace-agents/blob/main/data/essay-draft.md>
  - Also in-repo: LORE / AGENTS.md as institutional memory, PES-style parity testing,
    measurement-first infrastructure
- Zombie/pony contest post, the book's opening thesis illustration:
  <https://davidbau.com/archives/2026/07/16/hunting_zombies.html>
- Teleport contest repo — the lab. *TODO: add canonical URL.*
- Lockwo's contest entry — the "make wrong programs undeniable" move; the command-mode hack
  that survives only where nothing checks hit points. *TODO: add reference.*
- Brendan's production codebase, ~750kloc — living system with no original to compare against.
  *TODO: decide how much is citable and in what form.*
- Claude Code internals — primary material for the "what a coding agent is" chapter.
  *TODO: assemble in the new project.*

---

## Open questions

0. **Does the teaching order still start with Observability?** It was first because it was the
   thesis and because it's hands-on. Only the first reason is gone. The lab arc already produces
   a reproducibility discovery — chase screen matches, find the comparison is noisy — so
   discovery-first and reproducibility-first may now be the same thing. Decide whether week two
   is "what should you be watching?" or "why doesn't your run repeat?"
1. **Subtitle.** Three candidates above; pick one.
2. **Where "what a coding agent is" goes.** Front chapter vs. appendix.
3. **Brendan's material: chapter or part?** Right now "what to do when there is no original to
   compare against" is one chapter in Observability. If his living-system perspective is a real
   thread through the course, that chapter should grow into a part of its own — and then there
   are eight.
4. **Notes written for the agent to read at session start.** Documentation with a non-human
   reader. Either extends chapter 38 in Agency, or wants its own appendix.
5. **Lab grading design.** What's graded, when the held-out set is revealed, whether the
   leaderboard is scored.
