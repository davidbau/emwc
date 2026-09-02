# Conclusion: Making Improvement Cumulative

The Internet Explorer test lab did not make a change correct. It made a set
of questions answerable: did this artifact build, did it start on this
configuration, which test failed, which change introduced the failure. The
war team answered different questions: is the defect worth a late change,
who owns the risk, is the evidence strong enough to proceed. Microsoft did
not scale the browser by finding six hundred people who could hold it in
their heads. It built a process through which bounded changes and
discoveries accumulated into one product.

Coding agents create the same need on a faster clock. A repository becomes
large before its conventions, owners, and tests can grow. Plausible code
outruns the process needed to understand and improve it.

We have seen this mismatch in every case in the book. The code arrives
quickly. The difficult work is deciding what it means, exposing where it
fails, and preserving what the failure taught us.

Reproducibility and observability let experience teach us. Specification
preserves what we decide. Tests, holdouts, simulation, and verification
expose different gaps between intention and artifact. None supplies a final
certificate.

A program may repeat the wrong answer, and a proof may establish the wrong
proposition. A failure can revise any layer. That revision is the cycle. We
change the implementation when it violates the claim, the specification when
it missed a distinction, and the architecture when it makes the needed
experiment impossible.

Agents can take part in every step. The engineer still decides which outcome
matters, which promise must always hold, and whether a surprise reveals a bug
or a mistaken product.

Schemas, models, tests, and traces make those intentions durable. This is why
human-readable artifacts still matter when machines type most of the code.
They are where we can state an intention, dispute it, and recognize
whether the result deserves to survive.
A system that can only be changed is not under control.

Code has become cheap. Coherent improvement has not. Software engineering
produces a system and a process that can become better tomorrow without
escaping our understanding.
