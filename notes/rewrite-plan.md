# Rewrite plan

Written September 2, 2026, after reading the complete first draft
(65,657 words, 26 chapters). Target: 14,000–16,000 words in 17 chapters.

## Diagnosis

The first draft has the right cases and the right argument. It is four
times too long because every chapter follows the same template: a concrete
opening, then a taxonomy, then a seven-item checklist, then two or three
case studies, then a "for coding agents" section that repeats the advice of
every other "for coding agents" section, then a paragraph summarizing the
chapter and previewing the next. The taxonomies, checklists, repeated advice,
and transitions are the junk. The opening examples, the cases, and the
handful of formulas are the wisdom.

Rules for the rewrite:

1. One idea per chapter, stated in the first paragraph, usually as a
   question or a concrete instance.
2. One or two cases per chapter, told once, with the numbers that matter.
3. No lists of fields, no observation contracts, no checklists longer than
   four items. If a list can be a sentence, it is a sentence.
4. Say a thing once. The producer-must-not-be-the-judge lesson appears in
   Chapter 1 and Chapter 9. Other chapters may refer to it in a clause.
5. No chapter summarizes the previous chapter or previews the next. The
   part structure does that work.
6. First person where the experience is mine.
7. Footnotes only for facts a reader might want to check.

## Chapter plan (old → new)

| New | Title | Absorbs old | Budget |
|---|---|---|---|
| Intro | The Second Scaling Problem | Intro | 700 |
| 1 | What Is an LLM Agent? | 1 | 1100 |
| **Part I: Reproducibility** | | | |
| 2 | Reproducibility | 2, 3 | 1000 |
| 3 | Which Program Ran? | 4 | 800 |
| **Part II: Observability** | | | |
| 4 | The Screen Is Not the State | 5 | 900 |
| 5 | Events, Causes, and Comparators | 6, 7, 8, 9 | 1100 |
| **Part III: Specification** | | | |
| 6 | Programming as Theory Building | 10, 11 | 800 |
| 7 | State Machines and Protocols | 12, 13 | 900 |
| **Part IV: Testing** | | | |
| 8 | Searching for Counterexamples | 14 | 800 |
| **Part V: Holdouts** | | | |
| 9 | Holdouts | 15 | 800 |
| **Part VI: Coverage** | | | |
| 10 | Coverage and Profiles | 16 | 700 |
| **Part VII: Simulation** | | | |
| 11 | Simulation | 17 | 900 |
| **Part VIII: Verification** | | | |
| 12 | Rules the Repository Enforces | 18, 19 | 900 |
| 13 | Contracts, Models, and Proof | 20 | 600 |
| **Part IX: Change** | | | |
| 14 | Small Steps and Hard Gates | 21, 22 | 900 |
| 15 | Changing the Theory | 23 | 700 |
| **Part X: Agency** | | | |
| 16 | Understanding Without Reading Everything | 24 | 700 |
| 17 | Responsibility | 25, 26 | 900 |
| Concl | Making Improvement Cumulative | Concl | 350 |
| Appx | Starting a New Project | Appendix | 500 |

The ten disciplines and the ten parts are unchanged. What changes is that
each discipline gets one chapter, or two where the material divides
cleanly (observability splits into what to see and how to compare; verification
splits into mechanical rules and formal claims; change splits into process
and theory; agency splits into understanding and responsibility).

## What each chapter keeps

- **Intro.** Brooks, Trident, the war team, the test lab. One sentence on
  Google. The thesis sentence. Cut the biography and the part-by-part preview.
- **1.** The loop; the two chokepoints; the Gandalf run as evidence versus
  claim; compaction as "which object supplies this fact"; credentials are
  authority; work loop versus acceptance loop. Cut wire formats, Codex
  internals, MCP, plans, goals, subagent parameters.
- **2.** Therac-25 and Hager; the two kinds of promise; run(P, x, n, e) and
  the projection; the retry formula; treat clocks, schedules, randomness,
  and failures as inputs behind interfaces; rr in a paragraph; the Teleport
  trace that would not accept the agents' story.
- **3.** Thompson and Wheeler; Debian and diffoscope; Nix; Bazel cache
  poisoning; the tuple a passing check must record.
- **4.** The pony and the zombie; the projection; failure hypotheses choose
  observations; Lockwood's oracle; Knight Capital's 97 emails.
- **5.** Events state facts in the past tense; happened-before and the
  two-token photograph; Dapper's placement decision; McKeeman's differential
  testing; align identities not positions; normalization hides bugs; the
  first disagreement; Gray's Heisenbug and the full buffer.
- **6.** Naur's compiler; the two Booleans; the sum type and the schema;
  the smallest precise representation; Cedar.
- **7.** Timeout is not failure; OutcomeUnknown; safety and liveness;
  TCP TIME-WAIT; AWS TLA+ (35 steps); Test262 and seL4 as specifications
  that run.
- **8.** The magic number; QuickCheck and shrinking; AFL; Csmith's validity.
- **9.** Knight and Leveson; GenProg's deleted features; the Teleport score;
  Campbell; protect the channel.
- **10.** The empty transfer test; mutation; SQLite's 100 percent; a profile
  is weighted coverage.
- **11.** The virtual clock loop; CHESS's 6,737 schedules; FoundationDB;
  Scientist; explorer versus oracle.
- **12.** saveDocumentAsync; lint and Error Prone's checkNotNull; sum types;
  taint with Infer; the ratchet.
- **13.** Hoare triples assign ownership; model checking; seL4 and CompCert
  state their boundaries; vacuous proofs.
- **14.** Expand and contract; build once and promote; Knight's eighth
  server; Parnas's KWIC and SQLite's VFS as structure for checkability.
- **15.** Repair, migration, theory change, rewrite; Google's 64-bit
  migration; epicycles; distill and reboot.
- **16.** Three agencies; question not summary; the slice; the claim ledger;
  when to stop.
- **17.** Jackson's world and machine; classify the surprise; sign the claim
  not the diff; the crumple zone; Parnas and SDI.
