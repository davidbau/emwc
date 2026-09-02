# Brief for the second editing pass

The manuscript in `text/` is a first-pass rewrite of a much longer draft. It
has the right structure, the right cases, and the right facts. It is still
about a third too long, and the excess is of one kind: imperative advice.
Your job is to remove that kind of prose and leave the thinking, without
changing structure, cases, facts, or footnotes.

Do not touch `book/`, `Makefile`, `notes/`, `research/`, or `figures/`.

## 1. Whose voice this is

The author is David Bau. Read these before editing anything, in this order:

1. `text/front-matter/introduction.md`, the paragraphs from "When I arrived
   at Microsoft" through "We are all Dinarte." These are the author's own
   stories in the author's own words. This is the register for the whole
   book.
2. `text/chapters/04-the-screen-is-not-the-state.md`, the first four
   paragraphs. They are adapted almost verbatim from the author's blog post
   "Hunting Zombies" (davidbau.com, July 16, 2026). Notice the three-word
   opening sentences and that the whole argument is one fight in a game.
3. Trefethen and Bau, *Numerical Linear Algebra*, Lecture 1
   (people.maths.ox.ac.uk/trefethen/lec1.ps). It opens: "You already know the
   formula for matrix-vector multiplication. Nevertheless, the purpose of this
   first lecture is to describe a way of interpreting such products that may
   be less familiar." The preface says each lecture is built around one or
   two central ideas and never gets lost in details. That is the model for a
   chapter here.
4. The introduction of "Locating and Editing Factual Associations in GPT"
   (arxiv.org/abs/2202.05262). First sentence: "Where does a large language
   model store its facts?" Second sentence states the finding. Third
   paragraph gives one concrete example, the Space Needle and Seattle, before
   any method. Open chapters the same way: question or instance, claim, one
   example.
5. "The Art of Wanting" (davidbau.com, January 14, 2026) and "The Teleport
   Contest" (mazesofmenace.ai/announcement) for the first-person argument
   style and for the facts behind every NetHack passage.

What these have in common: a plain declarative sentence, one idea at a time,
a concrete example chosen because it is the clearest one available, and no
sentence that exists to sound careful.

## 2. Rules

Keep:

- Every case study and every number that carries an argument. The list of
  cases per chapter is in `notes/rewrite-plan.md` under "What each chapter
  keeps." If a case is in that list, it stays, told once.
- Every footnote that supports a fact. Footnote labels must stay unique
  across the whole book (pandoc warns otherwise; see the check below).
- First person wherever it already appears. Never add a personal anecdote or
  a fact that is not already in the text or in `research/`.
- The dry lines that are already there ("exhaustive only in typography,"
  "a diagnostic that cannot be replayed is a rumor," "three claims, three
  judges"). Do not manufacture new ones.

Cut:

- Imperative advice paragraphs. Any paragraph whose sentences are mostly
  commands to the reader ("Make the clean build the short path. Pin the
  tools. Sandbox the actions. Record the digest.") is reduced to one
  sentence or deleted. The book teaches by cases, not by checklists.
- Lists. No list longer than four items anywhere. If a list can be a
  sentence, it becomes one. At most one bulleted or numbered list per
  chapter.
- The pattern "X is not Y. It is Z." At most once per section. The draft
  overuses it.
- Any sentence that comments on the text ("This chapter shows," "as we will
  see," "the lesson is"). Any recap of a previous chapter or preview of the
  next.
- Cushions: "it is worth noting," "importantly," "in practice," "note
  that," "of course," "clearly."
- Words: leverage, robust, holistic, ensure, utilize, landscape, navigate,
  delve, crucial, key (as an adjective), vibrant, seamless, empower.
- Second examples. Where a section has two examples making the same point,
  keep the more concrete one.
- Numbers that decorate rather than argue. Keep 6,737 schedules, 97 emails,
  35 steps, 46,859 tokens. Drop a figure if removing it changes nothing.

Sentence shape: average under twenty words, and never a sentence you have to
read twice. Paragraphs of three to five sentences. Semicolons rarely.
Em-dashes never; the draft has none and should stay that way.

## 3. Three examples of the cut

Before (Chapter 3):

> Agents are unusually good at making a dirty workspace look healthy. They
> install a missing package, set a variable, and rerun a command without
> noticing that none of the repairs entered the project. So make the clean
> build the short path: one command that builds from a fresh checkout,
> pinned tools and dependencies, sandboxed actions, a failure when
> generation changes tracked files, and a periodic rebuild elsewhere to
> compare. Build once, record the digest, test that artifact, and promote
> the same object.

After:

> Agents are unusually good at making a dirty workspace look healthy. They
> install a missing package, set a variable, and rerun a command without
> noticing that none of the repairs entered the project. The defense is to
> make the clean build the short path, and to promote the artifact that was
> tested rather than rebuild it.

Before (Chapter 11):

> Give the agent explicit boundaries: production logic may access time,
> randomness, network, storage, and process control only through named
> effects; both production and simulated adapters implement the same
> contract; every simulation run emits its seed and choice trace; workloads
> name their state coverage and invariants; and a failing run must replay
> before repair begins.

After: delete. Every clause restates something the FoundationDB case
already showed.

Before (Chapter 16):

> Ask the agent to maintain this ledger while it investigates, with links
> to symbols, traces, and commands, and with a statement of what each
> artifact establishes. An accurate citation to a function does not
> establish that the function runs. A passing test does not establish that
> its assertion covers the claim. Before an experiment, write the competing
> predictions. If the observation would be compatible with every
> explanation, it is not yet an experiment.

After:

> An accurate citation to a function does not establish that the function
> runs, and a passing test does not establish that its assertion covers the
> claim. Before an experiment, write the competing predictions. If the
> observation would be compatible with every explanation, it is not yet an
> experiment.

## 4. Numbers

Body words exclude everything from `## Source notes` onward. Count with:

```sh
for f in text/front-matter/introduction.md text/chapters/*.md \
         text/back-matter/conclusion.md \
         text/back-matter/appendix-starting-a-new-project.md; do
  printf '%6d  %s\n' "$(sed '/^## Source notes/,$d' "$f" | wc -w)" "$f"
done
```

Targets, body words:

| File | Now | Target |
|---|---:|---:|
| introduction | 977 | 900 |
| 01 what-is-an-llm-agent | 1331 | 950 |
| 02 reproducibility | 1319 | 950 |
| 03 which-program-ran | 978 | 700 |
| 04 the-screen-is-not-the-state | 1100 | 850 |
| 05 events-causes-and-comparators | 1370 | 1000 |
| 06 programming-as-theory-building | 1042 | 750 |
| 07 state-machines-and-protocols | 1114 | 850 |
| 08 searching-for-counterexamples | 812 | 650 |
| 09 holdouts | 887 | 700 |
| 10 coverage-and-profiles | 858 | 650 |
| 11 simulation | 1047 | 800 |
| 12 rules-the-repository-enforces | 1166 | 850 |
| 13 contracts-models-and-proof | 766 | 600 |
| 14 small-steps-and-hard-gates | 1185 | 850 |
| 15 changing-the-theory | 1028 | 750 |
| 16 understanding-without-reading-everything | 951 | 700 |
| 17 responsibility | 1428 | 1000 |
| conclusion | 425 | 350 |
| appendix | 708 | 500 |
| **total** | **20,492** | **15,350** |

That total puts the whole book, with notes, near 16,400 words, four times
smaller than the 65,657-word first draft. A chapter may land within ten
percent of its target. Do not go under a target by cutting a case.

The introduction is the author's own story and needs the least work. Do not
rewrite it; only trim.

## 5. Checks before you finish

```sh
pandoc --defaults=book/pandoc.yaml text/front-matter/introduction.md \
  $(ls text/chapters/*.md | sort) text/back-matter/conclusion.md \
  text/back-matter/appendix-starting-a-new-project.md -t latex -o /dev/null
```

must print no warnings. Then confirm:

- No list longer than four items, and at most one list per chapter.
- No paragraph over 120 words.
- No chapter whose first paragraph is a definition.
- Every footnote referenced in a chapter is defined in that chapter and
  nowhere else.
- Every case in `notes/rewrite-plan.md` still appears in its chapter.

Report the before-and-after table when done. Do not commit.
