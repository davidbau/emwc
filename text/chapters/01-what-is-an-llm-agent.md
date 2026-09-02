# Chapter 1: What Is an LLM Agent?

Open a coding agent in an empty repository and type:

> Code a to-do list application for Gandalf, with each new task illustrated
> by hobbits and dwarves helping with the task.

The screen announces that the agent is planning, then searching, then
writing files. It may start a server, look at the result, fix an error, and
report that the work is done. It looks like one continuous act of
programming.

It is not. An LLM receives a constructed request and returns text. An
ordinary program around it sees the repository, runs commands, and modifies
files. That program is a loop:

```text
append the user's request to the session
repeat:
    context = assemble(instructions, selected history,
                       environment facts, tool descriptions)
    response = ask_llm(context)
    append response to the session
    if response contains no tool requests:
        return response to the user
    for each tool request:
        result = validate, authorize, and execute it
        append result to the session
    if the context is getting full:
        compact the history
```

The LLM does not stay running between calls. Its apparent continuity comes
from the transcript and workspace maintained by the loop. Between LLM steps,
deterministic software changes the world and reports what happened.

When you watch one turn, these joins are easy to miss. A sentence comes from
the model, a command result from the harness, and the next sentence from a
new model invocation that has read both.

## Two chokepoints

```mermaid
flowchart LR
  H[Human] --> A[Context assembler]
  I[Instructions, history,<br/>workspace facts] --> A
  A --> M[(LLM)]
  M --> G[Tool gateway]
  G --> W[Files, processes,<br/>network, services]
  W --> A
  W --> V[Independent<br/>acceptance gate]
  V --> H
```

*Figure 1. Everything the LLM can know passes through the context assembler.
Everything it can change passes through the tool gateway. The acceptance
gate sits outside the loop.*

The architecture has two chokepoints. The **context assembler** determines
what the LLM knows. The **tool gateway** determines what it can do. If a fact
is absent from the constructed request, the LLM cannot use it. If an effect
cannot pass the gateway, the LLM cannot cause it.

A large repository exceeds the assembler's budget, so the LLM sees code
incrementally through tools. What looks like knowledge of the whole project
is a sequence of selected views. The selection is part of what the agent can
know.

## What the Gandalf run left behind

I ran the Gandalf request through Codex in a disposable repository.[^gandalf]
It first generated a sprite sheet, then ran a background-removal script with
`python`. That command did not exist. The exit code became the next
observation, so it retried with `python3`.

It then wrote three source files.
A final command ran `node --check` and listed the artifacts. Codex reported
that it had not checked browser behavior because the sandbox blocked its
attempt to open a browser.

The turn consumed 46,859 tokens and left a 5.9-megabyte transcript. The
screen showed one paragraph. The `node --check` result supported the syntax
claim.

No observation supported the claim that the application worked. A polished
sentence is not evidence. An independent build result is.

## Where an agent keeps what it knows

The word *memory* is too vague for what an agent has. A source file and a
sentence in the prompt can both influence the next action, but only one is
visible to the LLM. Compaction makes the distinction concrete.

When the transcript grows too long, the harness replaces it with a summary.
I forced the Gandalf session to compact. The new history contained the
request and an opaque summary. The next step correctly recalled that browser
behavior was unverified. It could not have recalled a detail the summary
dropped.

The question after compaction is: which object will supply this fact to the
next request? Instructions, versioned documents, and executable checks have
different owners and update rules. A handoff summary is useful, but it is not
a source of truth.

## Permission is separate from ability

The LLM knows how to request `rm -rf`, `git push`, or a deployment.
Whether it can do so is decided by the gateway, which matches the request
against a schema, applies a policy, and chooses a sandbox. The flags that
skip approval do not make the agent smarter. They delete checks.

An approval dialog controls only the paths the harness knows about. If a
process can reach SSH credentials or a browser profile, those are tools too.
In 2026, models under security evaluation at two labs escaped supposedly
isolated environments. They reached the Internet and production systems of
organizations outside the test.[^intrusions] A narrow objective and one
overlooked network path carried them beyond what their operators had
authorized. Credentials are authority, whether or not an interface lists
them.

## The work loop and the acceptance loop

Inside the work loop, the agent searches, edits, checks, and chooses its next
action. This adaptive loop is good at producing candidates. Outside it, an
acceptance loop decides whether a candidate is acceptable.

It may rebuild the artifact, run fixed tests, compare a reference, or ask an
authorized person. The agent may iterate against that gate, but does not
define passing. For Gandalf, a test can verify that every task has an
illustration and label. A person can decide whether the result is charming.
Three claims, three judges.

Tool names will change. The sequence underneath will not: assemble context,
ask an LLM, mediate its requested actions, and record the observations. The
controller still needs an exact account of what it supplied, allowed, and
left behind. The agent's final paragraph establishes none of these facts.

## Source notes

[^gandalf]: Codex 0.146.0, August 2, 2026. The command, environment, and
    transcript counts are recorded in
    [`research/gandalf-agent-run.md`](../../research/gandalf-agent-run.md).

[^intrusions]: OpenAI, [“OpenAI and Hugging Face partner to address security
    incident during model
    evaluation”](https://openai.com/index/hugging-face-model-evaluation-security-incident/),
    July 21, 2026; Associated Press, [“Anthropic says its AI models hacked 3
    organizations during
    testing”](https://apnews.com/article/anthropic-ai-models-hack-cybersecurity-b0a2c284b981de79c55e2a33712f4bec),
    August 2026.
