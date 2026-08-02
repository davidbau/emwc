# Sources for the specification and agency parts

Source map for Chapters 10–13 and 30–32. The earlier combined working text is
preserved in
[`text/drafts/agency-combined.md`](../text/drafts/agency-combined.md).

## Chapter 10: programming as theory building

| Source | Contribution to Chapter 10 |
|---|---|
| Peter Naur, [“Programming as Theory Building”](https://gwern.net/doc/cs/algorithm/1985-naur.pdf), 1985 | Programming as knowledge held by programmers rather than text production; the programmer's theory maps the world to the program, justifies design choices, and supports intelligent modification; compiler-transfer and industrial-system cases show what documentation fails to carry |
| David Bau, [“The Art of Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html), 2026 | The loop of understanding implications, specifying a choice, recognizing the result, revising, and accepting responsibility; a modern account of the human work that remains when production is automated |
| Harold Abelson and Gerald Jay Sussman, [SICP preface](https://lfe.gitbooks.io/sicp/content/fm/preface-1.html) | Programs as carefully composed expressions of procedural ideas and computation as a medium for managing intellectual complexity |

## Chapter 11: languages for what matters

| Source | Contribution to Chapter 11 |
|---|---|
| E. F. Codd, [“A Relational Model of Data for Large Shared Data Banks”](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks), 1970 | Relations and a data sublanguage as a logical surface independent of internal storage; constraints, consistency, and representation independence as leverage |
| Object Management Group, [UML 2.5.1](https://www.omg.org/spec/UML/2.5.1/) | A broad standardized family of structural and behavioral notations; useful when a selected diagram answers a question, but not an automatic specification or maintained code connection |
| Marjan Mernik, Jan Heering, and Anthony Sloane, [“When and How to Develop Domain-Specific Languages”](https://ir.cwi.nl/pub/10893/10893D.pdf), 2005 | DSL benefits in domain expressiveness and usability, paired with the substantial cost of domain analysis and language implementation expertise |
| HL7, [FHIR R5 `StructureDefinition`](https://hl7.org/fhir/R5/structuredefinition.html) | Ambitious machine-readable domain modeling: resources and data types, extensions, constraints, profiles, version and publishing metadata, validation, and code-generation affordances |
| Cedar, [language reference](https://docs.cedarpolicy.com/) | Narrow human-readable authorization language separating policy from application implementation; principals, actions, resources, context, schema validation, and analyzability |

## Chapter 12: state machines and protocols

| Source | Contribution to Chapter 12 |
|---|---|
| David Harel, [“Statecharts: A Visual Formalism for Complex Systems”](https://www.state-machine.com/doc/Harel87.pdf), 1987 | Hierarchy, concurrency, and communication as extensions that make state-machine descriptions of complex reactive systems more compact and compositional |
| Bowen Alpern and Fred B. Schneider, [“Defining Liveness”](https://ecommons.cornell.edu/items/2ed32f4f-cc5c-413b-ba16-5498641f1939), 1985 | Formal distinction between safety properties, refutable by a finite bad prefix, and liveness properties, which require that something good eventually happen; every trace property decomposes into the two |
| IETF, [RFC 9293: Transmission Control Protocol](https://www.rfc-editor.org/rfc/rfc9293.html), 2022 | Mature protocol specified through connection states, state transitions, sequence and acknowledgment variables, retransmission, half-open and half-closed cases, simultaneous close, and normative requirements |
| Chris Newcombe et al., [“Use of Formal Methods at Amazon Web Services”](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf), 2014 | Precise few-hundred-line TLA+/PlusCal models of large concurrent fault-tolerant systems; TLC exploration found serious design errors missed by reviews and testing, including a 35-step failure trace |

## Chapter 13: specifications that run

| Source | Contribution to Chapter 13 |
|---|---|
| TC39, [ECMAScript specification](https://tc39.es/ecma262/) and [Test262](https://github.com/tc39/test262) | Algorithmic specification plus a separately maintained cross-engine conformance suite; tests aim at observable specified behavior, remain explicitly incomplete, and are required for mature new proposals |
| WHATWG, [HTML Living Standard](https://html.spec.whatwg.org/), and [Web Platform Tests](https://web-platform-tests.org/) | Living prose/algorithm standard connected to a shared suite run across independent browsers; specification, tests, and implementations expose and correct disagreements over time |
| RISC-V International, [Sail RISC-V model](https://github.com/riscv/sail-riscv) | Adopted formal ISA specification describing encodings and instruction semantics; one typed source supports executable emulators, documentation, coverage, test generation, relaxed-memory tooling, and theorem-prover definitions |
| Gerwin Klein et al., [“seL4: Formal Verification of an Operating-System Kernel”](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract), 2010 | Machine-checked refinement from abstract kernel specification to an 8,700-line C implementation, with compiler, assembly, hardware, and boot-code assumptions stated |
| Thomas Sewell, Magnus Myreen, and Gerwin Klein, [“Translation Validation for a Verified OS Kernel”](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract), 2013 | Extends the seL4 connection from C to compiled binary for covered functions and specified compiler settings, while continuing to state exclusions such as assembly and volatile hardware access |

## Human understanding and responsibility

| Source | Contribution to the chapter |
|---|---|
| David Bau, [“The Art of Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html) | Understanding implications, specifying a choice, recognizing the result, revising, and retaining human responsibility |
| Peter Naur, [“Programming as Theory Building”](https://gwern.net/doc/cs/algorithm/1985-naur.pdf) | Programming as the construction of a theory held by programmers; limits of program text and documentation as carriers of that theory |
| Harold Abelson and Gerald Jay Sussman, [SICP preface](https://lfe.gitbooks.io/sicp/content/fm/preface-1.html) | Programming languages as formal media for expressing ideas and managing intellectual complexity |

## Representation and language design

| Source | Contribution to the chapter |
|---|---|
| Object Management Group, [UML 2.5](https://www.omg.org/spec/UML/2.5/) | The traditional general-purpose family of software modeling notations used as a contrast with selecting a purpose-specific specification surface |
| Mernik, Heering, and Sloane, [“When and How to Develop Domain-Specific Languages”](https://ir.cwi.nl/pub/10893/10893D.pdf) | Benefits, costs, domain analysis, design choices, and implementation methods for DSLs |
| Charles Simonyi, [“The Death of Computer Languages, The Birth of Intentional Programming”](https://www.microsoft.com/en-us/research/publication/the-death-of-computer-languages-the-birth-of-intentional-programming/) | Historical attempt to preserve programmer intentions independently of implementation and surface notation |
| E. F. Codd, [“A Relational Model of Data for Large Shared Data Banks”](https://research.ibm.com/publications/a-relational-model-of-data-for-large-shared-data-banks) | A data language and model that separate logical relationships from internal representation |

## Large specification efforts

| Case | Sources | Contribution to the chapter |
|---|---|---|
| Web platform | [HTML Living Standard](https://html.spec.whatwg.org/), [ECMAScript](https://tc39.es/ecma262/), [Web Platform Tests](https://web-platform-tests.org/), [Test262](https://github.com/tc39/test262) | Breadth, legacy compatibility, precise pseudocode, conformance tests, independent implementations, and living governance |
| AWS/TLA+ | Newcombe et al., [“Use of Formal Methods at Amazon Web Services”](https://lamport.azurewebsites.net/tla/formal-methods-amazon.pdf) | Small precise models that omit implementation detail while exposing distributed-system state spaces and design errors |
| FHIR | HL7 [`StructureDefinition`](https://hl7.org/fhir/R4/structuredefinition.html) | A machine-readable domain ontology with resources, constraints, profiles, extensions, and generation uses |
| Cedar | [Language site](https://cedarpolicy.com/) and [reference guide](https://docs.cedarpolicy.com/) | Human-readable and analyzable authorization policy separated from application implementation |
| seL4 | Klein et al., [kernel verification](https://trustworthy.systems/publications/nictaabstracts/Klein_AEHCDEEKNSTW_10.abstract), Sewell et al., [binary verification](https://trustworthy.systems/publications/nictaabstracts/Sewell_MK_13.abstract) | Layered abstract and executable specifications, refinement proofs, security properties, binary connection, and explicit assumptions |
| Teleport/NetHack | [Teleport Contest announcement](https://mazesofmenace.ai/announcement/) and project-local artifacts | Executable reference behavior, deterministic replay, differential observation, and iterative recovery of a specification from a legacy implementation |

## Additional cases for sidebars

- [RISC-V ISA manual](https://riscv.github.io/riscv-isa-manual/snapshot/spec/)
  and its Sail-like instruction semantics.
- Unicode conformance algorithms and test data.
- IEEE 754 floating-point behavior.
- Cedar as a full student lab if it is only a short exhibit in the chapter.
- Parnas's A-7E requirements work and tabular specifications.

## Chapter 30: Understanding Without Reading Everything

| Source | Contribution to Chapter 30 |
|---|---|
| Peter Pirolli and Stuart Card, [“The Sensemaking Process and Leverage Points for Analyst Technology”](https://docslib.org/doc/10465622/the-sensemaking-process-and-leverage-points-for-analyst-technology-as-identified-through-cognitive-task-analysis), 2005 | Separates a foraging loop that searches, filters, reads, and extracts evidence from a sensemaking loop that develops representations and hypotheses; useful model for investigation rather than repository summarization |
| Jonathan Sillito, Gail Murphy, and Kris De Volder, [“Questions Programmers Ask During Software Evolution Tasks”](https://citeseerx.ist.psu.edu/document?doi=3dda5d9a5e4eb27760e8a4a381a1057ce0ba7d65&repid=rep1&type=pdf), 2006 | Empirical catalog of 44 question types, organized from finding initial focus through understanding dependencies and total impact; supports question-led navigation |
| Mark Weiser, [“Program Slicing”](https://courses.cs.washington.edu/courses/cse503/11au/readings/weiser-slicing-icse81.pdf), 1981 | Formalizes the experienced programmer's practice of retaining only code relevant to a chosen variable and program point; a precise intellectual ancestor of narrow reading |
| Simon Marlow, [“Indexing Code at Scale with Glean”](https://engineering.fb.com/2024/12/19/developer-tools/glean-open-source-code-indexing/), 2024 | Meta's open fact store and query system for cross-language definitions, references, types, call relationships, navigation, documentation, semantic change summaries, and incident-to-change links; understanding infrastructure at monorepo scale |
| David Bau, [“The Teleport Contest”](https://mazesofmenace.ai/announcement/), 2026 | Session viewer aligns C and JavaScript RNG profiles, screen differences, keystrokes, and board state on one timeline; example of converting a narrow human investigation into instrumentation usable across hundreds of thousands of generated lines |

## Chapter 31: Recognizing What You Built

| Source | Contribution to Chapter 31 |
|---|---|
| David Bau, [“The Art of Wanting”](https://davidbau.com/archives/2026/01/14/the_art_of_wanting.html), 2026 | Understand implications, specify the choice, recognize the result, and repeat; recognition and responsibility become more important as automated production outruns up-front comprehension |
| Michael Jackson, [“The World and the Machine”](https://doi.org/10.1145/225014.225041), 1995, and Pamela Zave and Michael Jackson, [“Four Dark Corners of Requirements Engineering”](https://doi.org/10.1145/237432.237434), 1997 | Requirements concern desired relationships in the environment; machine specifications concern behavior at the shared interface. A machine can conform internally while failing its worldly purpose. |
| Horst Rittel and Melvin Webber, [“Dilemmas in a General Theory of Planning”](https://doi.org/10.1007/BF01405730), 1973 | For social-policy “wicked problems,” formulating the problem and proposing action are entangled, outcomes are judged rather than simply true or false, and there is no definitive stopping rule. Used with a warning not to call every software task wicked. |
| Donald Schön, [*The Reflective Practitioner*](https://www.socialworkerskills.eu/uploads/1/4/4/7/144711219/sch%C3%B6n_d._a.__1983_._the_reflective_practitioner.pdf), 1983 | Design as a reflective conversation in which a move changes the situation, the situation “talks back,” and the practitioner reframes the problem; intellectual basis for treating surprise as information rather than embarrassment |
| Nancy Leveson and Clark Turner, [“An Investigation of the Therac-25 Accidents”](https://www.cs.columbia.edu/~junfeng/08fa-e6998/sched/readings/therac25.pdf), 1993 | Six overdose accidents; cryptic and frequent malfunction displays, operator reports, disabled print records, inability to reproduce, organizational disbelief, and eventual reproduction with an experienced operator show catastrophic failure of recognition as well as design |
| Vicent Martí, [“Move Fast and Fix Things”](https://github.blog/engineering/move-fast/), 2016 | GitHub Scientist shadowed old and new Git implementations on production inputs, returned the control result, and compared outcome and performance over tens of millions of cases before cutover; positive case of engineering a recognition loop |

## Chapter 32: Responsibility

| Source | Contribution to Chapter 32 |
|---|---|
| ACM/IEEE-CS, [Software Engineering Code of Ethics and Professional Practice](https://www.computer.org/education/code-of-ethics) | Places public interest first and treats product quality, independent judgment, management practice, review, testing, disclosure, and realistic estimates as professional obligations distributed across engineers and leaders |
| ACM, [Code of Ethics and Professional Conduct](https://www.acm.org/code-of-ethics) (2018) | Requires thorough and objective evaluation of systems and impacts, including possible risks; major risks must be reported, and systems with unpredictable future risks require repeated reassessment or should not be deployed |
| John Rushby, [*Understanding and Evaluating Assurance Cases*](https://ntrs.nasa.gov/archive/nasa/casi.ntrs.nasa.gov/20160000772.pdf), NASA CR-2015-218802 | An assurance case connects an explicit claim to evidence through an argument, while exposing assumptions, defeaters, and limits; it supports warranted judgment rather than furnishing automatic proof |
| David L. Parnas, [“Software Aspects of Strategic Defense Systems”](https://web.stanford.edu/class/cs99r/readings/parnas1.pdf), 1985 | Case in which the responsible technical conclusion was that the required first-use trustworthiness could not be established; distinguishes research progress and program construction from evidence adequate to the system claim |
| Madeleine Clare Elish, [“Moral Crumple Zones”](https://doi.org/10.17351/ests2019.260), 2019 | Shows how blame can be concentrated on the nearest human actor even when meaningful control and system agency are distributed across designers, managers, organizations, and time |
| NTSB, [*Collision Between Vehicle Controlled by Developmental Automated Driving System and Pedestrian*](https://www.ntsb.gov/investigations/AccidentReports/Reports/HAR1903.pdf), HAR-19/03, 2019 | The Tempe Uber crash combined an inattentive operator with inadequate company risk assessment, operator oversight, automation-complacency countermeasures, state oversight, and safety culture; demonstrates why naming a human fallback does not create an adequate control system |
