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
large before convention, ownership, and test infrastructure have had time to
grow. The first generated implementation may be quite good, and that is why
it is dangerous to mistake generation for engineering. Plausible code
outruns the process needed to understand and improve it.

The ten disciplines in this book form a cycle. Reproducibility and
observability let experience teach us something. Specification preserves
what we decide. Testing, holdouts, coverage, simulation, and verification
each expose a different gap between what we intended and what we built.
Controlled change incorporates the lesson without discarding what already
works. No discipline supplies a final certificate. A reproducible program
may be wrong; a complete trace may observe the wrong facts; a precise
specification may describe an unwanted system; a proof may establish the
wrong proposition. The cycle works because a failure can revise any layer.
Patch the implementation when the implementation is wrong. Revise the
specification when it omitted a distinction. Change the architecture when
the needed experiment is impossible. Change the project when its process
suppresses bad news.

Agents can take part in every step. Their speed is the reason these
mechanisms matter, not a reason to remove the person from the cycle. The
engineer decides which outcome deserves attention, which promise must hold
in every case, what evidence is independent enough, and whether a surprising
result reveals a bug or a mistaken idea of the product. Human-readable code
and the schemas, models, tests, and traces around it remain important even
when humans type little of it, because they are the media in which
intentions become durable and machine output becomes inspectable. A system
that can only be changed is not a system we control.

Code has become cheap. Coherent improvement has not. The product of software
engineering is not a working artifact today. It is a system, and a process,
that can become better tomorrow without escaping our understanding.
