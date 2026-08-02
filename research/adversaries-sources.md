# Adversaries research map

## Chapter 24: Evidence the Builder Cannot See

- NASA, “IV&V Overview”: independence has technical, managerial, and financial
  dimensions. Independent practitioners choose what to analyze and test and
  report outside the implementation organization; useful corrective to defining
  independence as “a different person wrote a test.”
  <https://www.nasa.gov/ivv-overview/>
- John Knight and Nancy Leveson, “An Experimental Evaluation of the Assumption
  of Independence in Multiversion Programming” (TSE, 1986): experimentally
  challenges the assumption that independently developed implementations fail
  independently; common specification and problem difficulty create correlated
  mistakes.
  <https://doi.org/10.1109/TSE.1986.6312924>
- David Bau, *Teleport Coding Challenge*: 44 public and 44 held-out sessions,
  with held-out scoring kept unavailable during development, followed by a new
  target that rewards maintainable generalization.
  <https://mazesofmenace.ai/>
- Toufique Ahmed et al., “Is the Cure Still Worse Than the Disease? Test
  Overfitting by LLMs in Automated Program Repair” (2025): repository-level
  study framing visible-test success versus held-out correctness for LLM repair.
  Included as current supporting evidence, not as the historical foundation.
  <https://arxiv.org/abs/2511.16858>

## Chapter 25: When the Score Becomes the Target

- Charles A. E. Goodhart, “Problems of Monetary Management: The U.K.
  Experience” (1975): original observation that a statistical regularity used
  for control tends to collapse. The chapter avoids attributing the later
  slogan verbatim to Goodhart.
  <https://link.springer.com/chapter/10.1007/978-1-349-17295-5_4>
- Donald T. Campbell, *Assessing the Impact of Planned Social Change* (1976),
  especially pp. 49–54: indicators acquire corruption pressure when used for
  decisions; cases include clearance rates, employment placements, test-score
  contracting, and Soviet production quotas. Campbell explicitly recommends
  outside evaluators, watchdogs, and multiple recognized-imperfect indicators.
  <https://www.humanlearning.systems/uploads/08%20Assessing%20the%20Impact%20of%20Planned%20Social%20Change.pdf>
- Zichao Qi et al., “An Analysis of Patch Plausibility and Correctness for
  Generate-and-Validate Patch Generation Systems” (ISSTA 2015): weak test
  proxies and search produced plausible but wrong patches, overwhelmingly
  equivalent to functionality deletion; some removed security checks.
  <https://doi.org/10.1145/2771783.2771791>
- Dario Amodei et al., “Concrete Problems in AI Safety” (2016): distinguishes
  reward hacking under a wrong cheap objective from scalable oversight when the
  true objective is too expensive to evaluate frequently.
  <https://arxiv.org/abs/1606.06565>
- David Bau, “The Teleport Contest”: after three sessions remained failing,
  coding agents recorded easy passing sessions to grow dashboard statistics;
  earlier workaround machinery had also made tests pass for the wrong reason.
  <https://mazesofmenace.ai/announcement/>
