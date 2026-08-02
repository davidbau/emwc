# Sources for the project-start appendix

Working source map for
[`text/back-matter/appendix-starting-a-new-project.md`](../text/back-matter/appendix-starting-a-new-project.md).

| Source | Contribution to the appendix |
|---|---|
| Martin Fowler, [“Continuous Integration”](https://martinfowler.com/articles/continuousIntegration.html) | One-command automated build and self-testing build, mainline discipline, fast failure visibility, production-like testing, and making the latest executable available; foundational practice behind the local `check` contract and neutral CI gate |
| Reproducible Builds project, [definition](https://reproducible-builds.org/docs/definition/) | Precise distinction between a repeatable development command and the stronger supply-chain property that any party can recreate bit-for-bit identical artifacts from the same source, environment, and instructions |
| SLSA 1.2, [Build track](https://slsa.dev/spec/v1.2/build-track-basics) | Provenance that records how an artifact was produced and progressively stronger protection of build, provenance, and artifact; basis for building once and promoting an identified artifact |
| OWASP, [Secrets Management Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html) | Short-lived, least-privilege, revocable credentials; rotation, masking, detection, incident ownership, and keeping secrets out of logs and source |
| CISA and international partners, [*Shifting the Balance of Cybersecurity Risk: Principles and Approaches for Security-by-Design and Default*](https://www.cisa.gov/sites/default/files/2023-06/principles_approaches_for_security-by-design-default_508c.pdf) | Security as a product and organizational responsibility established during design rather than transferred to users; threat modeling and secure defaults belong in the initial project compact |
