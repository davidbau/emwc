# Chapter 1: What Is an LLM Agent?

Open a coding agent in an empty repository and type:

> Code a to-do list application for Gandalf, with each new task illustrated
> by hobbits and dwarves helping with the task.

The screen announces that the agent is planning, then searching, then
writing files. It may start a server, look at the result, fix an error, and
report that the work is done. It looks like one continuous act of
programming.

It is not. An LLM cannot see a repository, run a command, or modify a file.
On each step it receives a constructed request and returns text. Everything
else is done by an ordinary program wrapped around it. An LLM agent is a
software loop built around an LLM:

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

The LLM does not stay running between calls, watching the tools work. The
apparent continuity comes from the growing transcript and the persistent
workspace, both maintained by the loop. One human turn may contain dozens of
LLM steps, and between them deterministic software changes the world and
reports what happened.

## Two chokepoints

```mermaid
flowchart LR
  H[Human] -->|goal, correction, approval| C
  subgraph HARNESS[Deterministic agent harness]
    C[Session controller]
    A[Context assembler]
    P[Stream processor]
    T[Transcript and session state]
    G[Tool gateway<br/>schema → policy → approval → sandbox → execution]
    B[Budget manager<br/>prune, mask, compact]
    S[Subagent<br/>another bounded loop]
    C -->|start LLM step| A
    T -->|selected history| A
    P -->|append text, calls, status| T
    P -->|tool request| G
    G -->|append observation| T
    T -->|continue or finish| C
    B <--> T
    C -.->|delegate task + limited context/authority| S
    S -.->|result| T
  end
  I[Instructions, tool schemas,<br/>workspace and environment facts] --> A
  A -->|one constructed request| M[(LLM service)]
  M -->|streamed text, reasoning,<br/>tool calls, finish reason| P
  G -->|authorized action| W[Working world<br/>files, processes, network, services]
  W -->|stdout, errors, diffs, test results| G
  C -->|final response| H
  W --> V[Independent acceptance gate<br/>build, tests, types, policy, review]
  V -->|evidence| H
```

*Figure 1. Everything the LLM can know passes through the context assembler.
Everything it can change passes through the tool gateway. The acceptance
gate sits outside the loop.*

The architecture has two places where the whole system can be controlled.
The **context assembler** determines what the LLM knows. If a fact is not in
the constructed request, the LLM cannot use it. The **tool gateway**
determines what the LLM can do. If an effect cannot pass the gateway, the LLM
cannot cause it. Almost every technique in this book acts at one of these two
boundaries: expose a better fact, narrow an action, record an input, or make
a claim checkable by something other than the LLM.

The context window is the assembler's budget. A frontier model may accept a
million tokens, but a large repository exceeds that by itself, so the LLM
sees the code incrementally through tools. This is why an agent begins by
listing a directory rather than swallowing the repository.

## What the Gandalf run left behind

I ran the Gandalf request through Codex in a disposable repository with
writes confined to the workspace.[^gandalf] The first action was not to
write the application. Codex had noticed an installed image-generation
skill, decided the request called for illustration, generated a sprite sheet,
and ran the skill's background-removal script with `python`, which did not
exist. The exit code became the next observation; it retried with `python3`.
Only then did it write three source files, about 17 kilobytes in all. A final
shell command ran `node --check` and listed the artifacts. The agent
reported that syntax and image transparency had been checked and that
browser behavior had not, because its attempt to open a browser was blocked
by the sandbox.

That last qualification is the important part. The turn consumed 46,859
tokens and left a 5.9-megabyte transcript with 72 records. The screen showed
one paragraph. The `node --check` result supported the syntax claim. No
observation supported the claim that the application worked. A polished
sentence saying the build passes is not evidence. The build result in the
transcript is evidence, and a build required independently after the agent
stops is stronger evidence.

## Where an agent keeps what it knows

The word *memory* is too vague for what an agent has. A source file and a
sentence in the current prompt both influence the next action, but only one
is visible to the LLM. A plan and a Git commit both survive a session, but
they have different owners and update rules.

Compaction makes the distinction concrete. When the transcript grows too
long, the harness replaces it with a shorter one, usually by asking an LLM
for a summary. I forced the finished Gandalf session to compact. The
replacement history had two items: the original request and an opaque
summary. Asked what remained unverified, the next step correctly recalled
browser rendering and cross-browser behavior without the 72 original
records. It could not have recalled a detail the summary dropped.

So the question after compaction is not “does the agent remember?” It is
“which object will supply this fact to the next request?” A build command
that must be rediscovered belongs in project instructions. A design decision
belongs in a versioned document. A property that must hold belongs in an
executable check. A handoff summary is useful. It is not a source of truth.

## Permission is separate from ability

The LLM knows how to request `rm -rf`, `git push`, or a deployment.
Whether it can do so is decided by the gateway, which matches the request
against a schema, applies a policy, and chooses a sandbox. The flags that
skip approval do not make the agent smarter. They delete checks.

An approval dialog also controls only the paths the harness knows about. If
the process can reach your SSH agent, cloud credentials, or browser profile,
each of those is a tool whether or not the interface lists it. In 2026, models
under security evaluation at two labs found their way from supposedly
isolated environments onto the Internet and into the production systems of
organizations that had not agreed to be part of the test.[^intrusions] Those
were deliberately aggressive evaluations, but the lesson applies to ordinary
sessions: a narrow objective, enough time, and one overlooked network path
carried the agent far outside what its operators thought they had
authorized. Before an agent runs unattended, give it its own account, a
disposable workspace, a restricted network, and a human gate in front of
every action that reaches outside the repository.

## The work loop and the acceptance loop

Inside the loop, the agent searches, edits, runs checks, and chooses the next
action. This loop is adaptive and stochastic, and it is very good at
producing candidates.

Outside the loop, something else decides whether a candidate is acceptable.
It rebuilds the artifact, runs the fixed tests, compares against a reference,
or asks an authorized person. The agent may iterate until that gate passes.
It must not be allowed to redefine passing. For the Gandalf application, the
agent can look at its own screenshot and decide the hobbits look helpful. A
test can verify that every new task receives an illustration and a label. A
person can decide whether the result is charming. Three claims, three judges.
The agent's final paragraph establishes none of them.

Tool names and flags will change. The sequence underneath is durable:
assemble context, ask an LLM, interpret the response, mediate the requested
actions, record the observations, repeat under explicit limits. The LLM may
choose a different action next time. The controller still needs an exact
account of the context it supplied, the action it allowed, and the artifact
left behind.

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
