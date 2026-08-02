# Chapter 0: What Is an LLM Agent?

An LLM agent is not a model that has learned how to use a computer. It is a
model placed inside a software loop.

The loop shows the model a description of its situation. The model replies
with words and, sometimes, a request to use a tool. Ordinary software checks
that request, runs the tool, captures what happened, and shows the result to the
model. This repeats until the model gives a final answer or the software around
it makes the loop stop.

That distinction is the beginning of using agents intelligently. The model is
the unpredictable component. The agent is the whole system built around it.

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

    C -->|start model step| A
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

*Figure 1. A coding agent has two chokepoints. Everything the model can know is
put into a model request. Everything it can change is mediated by a tool. The
acceptance gate is drawn outside the agent loop because asking the agent to
check its own work is not the same as independently requiring the work to
pass.*

## The loop

Stripped of streaming, retries, parallelism, and user interface work, a coding
agent can be written as this pseudocode:

```text
append the user's request to the session

repeat:
    visible_context = assemble(
        instructions,
        selected_session_history,
        current_environment,
        available_tool_descriptions
    )

    response = ask_model(visible_context)
    append response to the session

    if response contains no tool requests:
        return response to the user

    for each tool request:
        result = validate_authorize_and_execute(request)
        append result to the session

    if the context is becoming full:
        compact_or_prune_the_history()
```

The model call in the middle is not intrinsically agentic. Given an input, the
model produces an output. Agency comes from putting that call in a feedback
loop whose output can cause actions and whose actions become the next input.

This is not merely a pedagogical simplification. Three large open-source coding
agents—Codex, Gemini CLI, and OpenCode—organize their production systems around
this loop. They disagree about types, process boundaries, provider APIs,
permission languages, and user interfaces. They agree that a model step either
finishes the work or emits tool calls whose results must be placed back in the
conversation before the next model step.

The shape of the loop is older than language models. Interactive programs have
long alternated between reading an observation, selecting an action, changing
some state, and reading again. What changed was the component selecting the
action. The ReAct work made the alternation explicit for language models by
interleaving reasoning, actions, and returned observations. Toolformer studied
how a model could learn when to call an external API and how to incorporate its
result.[^react] A coding agent turns that basic pattern into an engineering
system with persistent sessions, tools that can alter valuable artifacts,
permission boundaries, and acceptance criteria.

This history also prevents a common category error. The model may select an
action in the loop, but the harness defines the action's semantics. A request
named `edit_file` has no effect until ordinary software decides which file it
may address, how the patch is interpreted, what is recorded, and whether the
operation is allowed.

## A turn is not a model call

The word *turn* is overloaded, which makes agent behavior harder to reason
about than it needs to be. It helps to name three different units:

- A **session** is the durable conversation, possibly resumed tomorrow.
- A **human turn** begins with one user request and ends when control returns to
  the user.
- A **model step** is one request to the language model and its streamed
  response.

One human turn can contain dozens of model steps. Suppose the user asks the
agent to fix a failing test. A typical trace is:

```text
human: fix the failing authentication test
model step 1: request a repository search
tool: return matching file names and lines
model step 2: request two file reads
tools: return file contents
model step 3: request an edit
tool: apply the edit and return a diff
model step 4: request the test command
tool: return the failing test output
model step 5: request another read and another edit
tools: return the source and the new diff
model step 6: request the test command
tool: return a passing result
model step 7: explain the completed change
```

The user experiences one turn. The model has been invoked seven times. Between
invocations, deterministic software changed the world and reported what
happened.

This distinction explains several familiar surprises. A model can be excellent
at reasoning and the agent can still fail because a tool result was truncated.
The model can ask for the right test and the agent can still fail because the
command ran in the wrong directory. A session can resume successfully even
though the model has no persistent internal state, because the harness rebuilt
its input from a transcript. These are properties of the agent system, not of
the model in isolation.

## What the model can see

The model does not sit inside the repository. It does not watch the terminal,
remember yesterday's session, or notice that a file changed. On every model
step it receives a constructed request.

That request usually contains several layers:

1. Product instructions define the model's role and general operating rules.
2. Project and user instructions add local conventions and the current goal.
3. A selected portion of conversation history carries prior messages, tool
   calls, and tool results.
4. Environment facts describe such things as the working directory, platform,
   current time, repository state, or editor selection.
5. Tool descriptions give names, prose descriptions, and argument schemas for
   actions the model may request.

Files enter this context only when some component reads or injects them. A file
mentioned in a project instruction may be loaded automatically. A file found by
a search may be returned by a tool. A source file may be read because the model
asked to read it. But a file that never crosses this boundary is not known to
the model during that step.

This makes the context assembler one of the two central chokepoints in Figure
1. It determines the agent's effective knowledge. When an agent repeatedly
misses an architectural constraint, the durable remedy is often not a more
forceful one-time prompt. It may be a checked project instruction, a better
search tool, a smaller task boundary, a state report, or a test result that
puts the relevant fact into every step where it matters.

### Context is a budget, not a notebook

Every item sent to the model consumes a finite context window. Long sessions
accumulate user messages, reasoning, source excerpts, command output, diffs,
images, and tool schemas. Eventually something must be left out.

Production agents therefore curate history. They truncate large command
outputs, hide obsolete tool results, preserve recent turns, summarize older
work, or start a new context window with a compacted state. Codex checks token
pressure before and during a turn. Gemini CLI has both history-management and
chat-compression paths. OpenCode can prune old tool output and run a dedicated
compaction agent whose summary becomes part of the session.

Compaction is lossy. A correction spoken twenty minutes ago can disappear from
the active context even though it remains in the stored transcript. A summary
can preserve the decision and lose the reason. A fresh session can load the
project's instruction file and omit the improvised rule that existed only in
chat.

For engineering work, a conversation is therefore a poor place to keep a fact
that must remain true. Put persistent constraints in versioned files. Better
yet, turn them into checks.

## Tools turn language into consequences

The model does not call the operating system in the ordinary sense. It emits a
structured object that resembles this:

```json
{
  "name": "run_command",
  "arguments": { "command": "npm test", "working_directory": "web" }
}
```

The tool gateway receives the object. A mature gateway does substantially more
than look up a function and call it. It may:

1. Check that the tool exists and that its arguments match a schema.
2. Apply project, organization, and session policy.
3. Ask the human to approve an action whose authority has not been granted.
4. Select a sandbox and construct a restricted execution environment.
5. Run hooks before and after execution.
6. Execute, cancel, time out, or retry the operation.
7. Capture output, errors, changed files, timing, and other metadata.
8. Truncate or encode the result so it fits back into model context.
9. Append the call and result to the durable session.

This gateway is the second chokepoint in Figure 1. The model can *propose* an
action; the harness decides what that proposal means and whether it becomes an
effect in the world.

Tool design determines far more than convenience. A screen-reading tool makes
visible output observable. A state-dump tool makes hidden state observable. A
test runner turns a behavioral requirement into a fact the model can react to.
A type checker removes whole classes of candidate programs. A tool that returns
only "failed" forces the model to guess; one that returns the first divergence,
the seed, and the responsible source location permits a directed correction.

The agent's apparent intelligence is partly a property of this interface. The
same model looks much more capable when its tools expose the right facts.

## Authority is separate from capability

Knowing how to issue a command is not authority to issue it. Production agents
encode this distinction in permission and sandbox systems.

A tool request can be allowed, denied, or referred to the user. The decision
may depend on the tool, its arguments, the directory, the command prefix, the
current mode, whether the action is read-only, and whether a previous approval
was only for one use. The permitted command may then run inside a sandbox that
restricts files, processes, credentials, or the network.

The three source systems make different policy choices, but none treats
permission as a sentence in the model prompt alone. Gemini CLI's scheduler has
explicit validation, policy, confirmation, execution, and terminal states.
Codex passes tool calls through registered runtimes with approval and sandbox
policy attached to the captured step. OpenCode wraps tools with a permission
service and lifecycle hooks before execution.

This separation has two benefits. It limits damage when the model is mistaken,
and it keeps authority legible to the human. "The model was told not to" is a
behavioral hope. "The process could not write outside this worktree" is a
system property.

## Memory lives outside the model

For the purposes of an agent architecture, the model is best treated as
stateless. The harness supplies apparent memory by sending prior information
again.

Several different mechanisms are casually called memory:

- The **transcript** records messages, tool calls, results, and lifecycle
  events within a session.
- **Project instructions** persist selected rules across sessions.
- **Compaction summaries** carry a lossy account of an older context into a
  newer one.
- **Workspace state** persists in files, version control, build artifacts, and
  running processes.
- A product may maintain an additional long-lived memory store and retrieve
  selected entries into a later request.

These mechanisms have different failure modes. A transcript can be complete
but too large to show the model. An instruction file can be current but wrong.
A summary can omit the detail that would have prevented a regression. A file
can persist an accidental workaround more reliably than the explanation that
would reveal it.

When a correction matters, ask what substrate carries it into the next model
step, the next human turn, and the next session. If the answer is "the model
will remember," it will not.

## Stopping is part of the design

The simple loop says to stop when the model returns no tool calls. Production
agents need more ways out:

- the model provides a final answer;
- the user cancels or steers the active work;
- a tool is denied or fails fatally;
- a time, cost, token, tool-call, or turn budget is exhausted;
- the provider refuses, rate-limits, or returns a malformed stream;
- repeated actions trigger loop detection;
- a stop hook or an external controller accepts or rejects the result;
- context cannot be compacted enough to continue.

Without explicit stop conditions, persistence becomes wandering. An agent can
repeat the same search, edit and revert the same lines, ask itself to continue,
or consume its context describing why it has not made progress. Limits and
loop detectors are not signs of a weak model. They are control-system
components.

## A subagent is another bounded loop

Modern coding agents can delegate a search, review, plan, or implementation to
a subagent. This sounds more exotic than it usually is. A subagent is commonly
another instance of the same model–tool loop with:

- a narrower task;
- a new or selected context;
- a particular system role;
- a restricted tool and permission set;
- a separate transcript or workspace;
- a result returned to the parent agent.

Isolation is the point. Copying the parent's entire conversation would spend
the same context twice and carry every distraction into the delegated task.
Giving the child unrestricted authority would make delegation a way around the
parent's safety boundary. Good delegation decides what information and
authority must cross the boundary, just as the main agent decides what crosses
the model and tool boundaries.

Multiple agents do not remove the need for evidence. Five agents agreeing from
the same incomplete context are five correlated guesses.

## The hidden work in a good coding agent

The loop is small. The harness is not.

In the source systems examined for this chapter, the central loop is surrounded
by code for provider adaptation, streaming, tool schemas, process control,
sandboxing, permission policy, project-instruction discovery, model routing,
context accounting, compaction, persistence, cancellation, retry, hooks,
telemetry, editor integration, protocol servers, and subagents. The model is
invoked at one carefully managed seam inside a mostly deterministic system.

Part of that harness is invisible instruction text. Coding agents are told to
inspect the repository rather than guess, to ground claims in tool results, to
run relevant tests, to report failures, and to continue until the task is
actually complete. These instructions matter. They turn good engineering
habits into default model behavior, and they explain some of the difference
between a bare chat model and a strong coding agent.

But an instruction is still an instruction to the same stochastic component
that wrote the code. The model may choose the wrong test, misread the result,
forget an earlier requirement after compaction, or declare success because the
visible symptom disappeared. Internal validation makes a better worker. It
does not make an independent judge.

## The work loop and the acceptance loop

Figure 1 draws an acceptance gate outside the agent. This is the boundary on
which the rest of this book depends.

Inside the work loop, the agent searches, edits, runs checks, interprets their
output, and decides what to try next. This loop is adaptive and partly
stochastic. It is excellent for producing candidate changes.

Outside it, an acceptance loop decides whether the candidate is admissible. It
rebuilds the artifact, runs fixed tests, checks types and policy, measures
behavior, compares against a reference, or asks an authorized human for a
decision. The acceptance gate must not disappear merely because the agent ran
similar commands during its work.

The separation is the software equivalent of holding out an evaluation set.
It prevents the producer from silently changing the question it is using to
judge itself. It also gives the organization a reproducible fact: this exact
artifact, in this exact environment, passed these exact checks.

An agent can be allowed to iterate until that gate passes. It should not be
allowed to redefine passing.

## How to use an agent intelligently

The architecture suggests where human leverage sits.

**Choose the goal.** State the behavior that should change, the constraints
that must not change, and the evidence that will count as completion. A prompt
is useful here, but it is only the first input to a longer system.

**Shape what becomes observable.** Give the agent commands that reveal the
facts it needs. Improve error messages. Record seeds. Expose hidden state. Stop
at the first divergence. A better observation can replace pages of prompting.

**Shape the action space.** Use types, schemas, narrow tools, sandboxed
worktrees, and explicit permission rules. Make dangerous or irrelevant actions
unavailable rather than merely discouraged.

**Put durable facts in durable substrates.** Move recurring corrections from
chat into versioned project instructions, and move invariants from instructions
into executable checks.

**Control step size with feedback.** Ask for changes small enough that the
available observations can localize a mistake. The useful step is not the
largest change the model can produce; it is the largest change the system can
check cheaply and unambiguously.

**Keep acceptance independent.** Let the agent use tests while it works. Then
run the required gate outside its discretion. Keep some evaluations out of the
optimization loop when overfitting is a risk.

**Know when context has decayed.** When the session is full of abandoned
theories and compensating edits, summarize the facts that survived testing and
start a clean session. This is not asking a different mind to take over. It is
constructing a better input for the next model step.

The prompt matters, but the strongest interventions are often downstream of
prompting. They determine what the model can observe, what actions can have
effects, what persists, and what evidence the result must satisfy.

## What remains stable

The products discussed here will change. Tool names, permission modes, context
limits, model APIs, and orchestration features will date quickly. The component
boundaries are more durable:

```text
assemble context
    → ask a model
        → interpret a streamed response
            → mediate requested actions
                → record observations
                    → repeat under explicit limits
```

Around that loop sit persistence, compaction, authority, observability, and
acceptance. To engineer machine-written code, we do not need to make the model
predictable. We need to build a predictable system around what the model
produces.

## Source note

This chapter was drafted from source-level comparison of pinned snapshots of
[Codex](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b),
[Gemini CLI](https://github.com/google-gemini/gemini-cli/tree/f47d6c6f7a1308d81f9f57acf7d279f0928c5249),
and [OpenCode](https://github.com/anomalyco/opencode/tree/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8).
The exact local source paths and control-flow anchors are recorded in
[`research/SOURCES.md`](../../research/SOURCES.md).

[^react]: Shunyu Yao et al., [“ReAct: Synergizing Reasoning and Acting in Language Models”](https://arxiv.org/abs/2210.03629), ICLR 2023; and Timo Schick et al., [“Toolformer: Language Models Can Teach Themselves to Use Tools”](https://arxiv.org/abs/2302.04761), NeurIPS 2023. These papers establish important model-and-tool patterns; the production harness described here adds the software boundaries needed for consequential coding work.
