# Chapter 1: What Is an LLM Agent?

Open a coding agent in an empty repository and type:

> I would like you to code a to-do list application for Gandalf, with each new
> task illustrated by hobbits and dwarves helping with the tasks.

The screen may immediately announce that the agent is planning, searching, or
writing files. It may ask which framework to use. It may create a web
application, start a development server, inspect the result in a browser, fix
an error, and report that the work is done. This looks like one continuous act
of programming.

It is not. The request passes through a small cycle made from an LLM
and a surprising amount of ordinary software. The LLM cannot see
the repository, run a command, remember a previous session, or modify a file.
On each step it receives a constructed request and returns a constructed
response. The program around it supplies everything else.

An LLM agent is a software loop built around an LLM.

## The request enters a program

The sentence about Gandalf first reaches the agent application, not the
LLM. The application already has state. It knows which directory it
was started in, whether that directory is a Git repository, which permission
mode is active, which tools have been installed, which conversation is open,
and which LLM the user selected. It may know that an editor has a particular
file selected or that a browser is displaying a local development server.

The application records the user's text in a session and begins a *LLM
step*. To prepare that step, it assembles a request from several sources:

1. **Product instructions** tell the LLM that it is operating as a coding
   agent and describe general rules for using tools and reporting results.
2. **User, organization, and project instructions** describe local
   conventions: build commands, repository layout, prohibited actions, or the
   requirement to run a particular test before claiming success.
3. **Conversation history** supplies some or all of the messages, tool calls,
   and results accumulated so far.
4. **Environment facts** identify such things as the current directory,
   platform, repository state, date, editor selection, or active permission
   mode.
5. **Tool descriptions** give each available action a name, an explanation,
   and a schema for its arguments.

The exact wire format differs across products and LLM providers, but every
request must represent the following fields:

```text
SYSTEM
You are a coding agent. Inspect the workspace before editing. Use the tools
provided. Test completed work. Do not claim a command succeeded unless its
result says so.

ENVIRONMENT
working directory: /home/david/gandalf-tasks
version control: git, empty working tree
platform: linux
permission mode: ask before shell commands and file edits

PROJECT INSTRUCTIONS
Use TypeScript. Run npm test and npm run build before finishing.

AVAILABLE TOOLS
list_files(path)
read_file(path, start_line, end_line)
edit_file(path, patch)
run_command(command, working_directory)
ask_user(question, choices)

CONVERSATION
user: I would like you to code a to-do list application for Gandalf ...
```

This is an illustration, not a recovered Claude Code prompt. In a real API
request, instructions, messages, cached material, images, and tool schemas may
occupy separate typed fields. Claude Code even supplies its `CLAUDE.md`
contents as a user message rather than literally concatenating them into its
system prompt.[^claude-memory] In either format, the application selects a
finite view of the situation, and the LLM can condition only on that view.

Before an LLM can respond, it must read the request. Its most precious
resource is the *context window*: the total sequence of tokens it can keep in
view while choosing what comes next. A current frontier LLM may accept one
million tokens—on the order of a million words, although tokens and words are
not identical and source code often consumes tokens quickly.[^context-window]
A large repository can exceed that limit by itself, leaving no room for the
instructions, conversation, tool definitions, and output that must share the
same window.

The LLM therefore sees the repository incrementally through tools. Files that
the harness loads automatically enter the initial request. Other files enter
only when the LLM searches for or reads them, usually over several rounds. The
context window explains why an agent begins by listing a directory instead of
swallowing the whole repository.

## One LLM step

The LLM reads the constructed request and generates either text or a typed
tool request. The following example uses the real content-block format of the
Anthropic Messages API, with illustrative IDs and results.[^tool-format]
Suppose the harness has advertised a client tool with this schema:

```json
{
  "name": "list_files",
  "description": "List files immediately under a workspace path.",
  "input_schema": { "type": "object",
    "properties": { "path": { "type": "string" } },
    "required": ["path"] }
}
```

The LLM can answer with a `tool_use` content block:

```json
{
  "role": "assistant",
  "content": [
    {
      "type": "tool_use",
      "id": "toolu_01ListWorkspace",
      "name": "list_files",
      "input": { "path": "." }
    }
  ],
  "stop_reason": "tool_use"
}
```

This response has no filesystem effect. The harness matches the name and
arguments to the schema, applies its permission and sandbox rules, executes
the tool, and obtains a result. It then makes another API request containing
the LLM's previous `tool_use` block followed immediately by a matching
`tool_result` block:

```json
{
  "role": "user",
  "content": [
    {
      "type": "tool_result",
      "tool_use_id": "toolu_01ListWorkspace",
      "content": ".git/\nCLAUDE.md\npackage.json\nsrc/"
    }
  ]
}
```

The `user` role looks odd because no human typed this message. In this API, it
means that the client application is returning information to the LLM. The
next LLM invocation processes the result together with the conversation that
preceded it. It might answer:

```json
{
  "role": "assistant",
  "content": [
    {
      "type": "text",
      "text": "This is an existing TypeScript project. I will read its package and project instructions before editing."
    },
    {
      "type": "tool_use",
      "id": "toolu_02ReadPackage",
      "name": "read_file",
      "input": { "path": "package.json" }
    }
  ],
  "stop_reason": "tool_use"
}
```

That final block is the LLM's processing of the directory listing: it has
inferred a fact about the workspace and selected the next observation it
needs. The harness executes `read_file`, appends another result, and invokes
the LLM again.

The LLM does not remain running between these calls, watching the tools as
they work. Apparent continuity comes from the growing session transcript and
the persistent workspace, both maintained by ordinary software.

## What the LLM does with the growing transcript

An LLM is an autoregressive next-token predictor. Given tokens
\(t_1,\ldots,t_n\), it computes a probability distribution for the next token:

\[
p(t_{n+1}\mid t_1,\ldots,t_n).
\]

It selects a token, appends it to the sequence, and predicts again. Repeating
this operation produces a sentence, a program, or the JSON content block that
requests a tool. Tool use does not require a different kind of intelligence;
the LLM has been trained to emit particular token sequences when a tool call
is the useful continuation.

Before compaction begins, each API round logically presents the whole visible
conversation again: system instructions, environment and project context,
tool schemas, the human request, prior LLM output, and returned tool results.
The unchanged prefix is followed by a little more text on every round.

```mermaid
flowchart TB
  Z[Growing LLM context]
  A[Call 1: system · environment · tools · human request]
  B[LLM generates: tool_use list_files]
  C[Harness appends: tool_result directory listing]
  D[Call 2: same prefix · tool_use · tool_result]
  E[LLM generates: interpretation · next tool_use]
  A --> B --> C --> D --> E
```

*Figure 1. The LLM generates only the gold blocks. The harness supplies the
initial blue context and appends the green tool result. On the second call,
the LLM can condition its next token on the entire visible sequence.*

This sounds computationally ruinous, and the naive algorithm is. Dense
self-attention over an uncached prefix of \(n\) tokens takes work proportional
to \(n^2\) in each Transformer layer. If the implementation recomputed that
whole prefix while generating another \(n\) tokens one at a time, the repeated
work could grow as \(n^3\).

Production inference avoids most of that repetition. A *KV cache* retains the
attention keys and values already computed for earlier tokens, so generating
one new token does not recompute their internal representations. Attention for
the new token still reads earlier cached state, making dense attention linear
in the prefix length for that token and quadratic over a continuation as long
as the prefix itself. Sparse, sliding-window, and chunked attention reduce the
amount of earlier state each token must consult.[^transformer-cache]

Tool calls create separate API requests, so providers also cache unchanged
prompt prefixes across requests. Anthropic currently offers five-minute and
one-hour prompt-cache lifetimes. If a conversation pauses past its cache
lifetime, or the provider evicts its cached state, the prefix must be
processed again.[^prompt-cache] During a quick agentic loop, however, the
inference system can reuse per-token KV state within a response and the common
prompt prefix across calls. The conversation behaves much closer to incremental
processing than the naive cubic algorithm suggests, at the cost of a large
and steadily growing memory allocation.

Observation-action loops are much older than LLMs. A controller observes a
state, chooses an action, observes the new state, and repeats. Work such as
ReAct made the alternation explicit for LLMs.[^react] A coding agent adds tool
execution, persistent artifacts, permissions, context management, and a human
interface to this old pattern.

## The long trace behind one reply

The user experiences a single turn: request in, completed application out.
Inside that turn, a plausible trace might look like this:

```text
human: build the Gandalf to-do application

LLM step 1: list the workspace
tool: return file names

LLM step 2: read package.json and project instructions
tools: return both files

LLM step 3: propose a short implementation plan
session: record the plan

LLM step 4: create the application files
tools: apply edits and return changed-file summaries

LLM step 5: run the unit tests and production build
tool: tests pass; build fails with a missing image import

LLM step 6: inspect the failing source and available assets
tools: return the source and asset names

LLM step 7: replace the import and run the build again
tools: apply the edit; build passes

LLM step 8: start the application and inspect it in a browser
tools: return a screenshot and browser-console output

LLM step 9: fix an unreadable label and rerun the relevant checks
tools: apply the edit; return passing checks and a new screenshot

LLM step 10: summarize the files changed, behavior built, and checks run
human: receives control again
```

Three units are easy to confuse:

- A **session** is a stored conversation that may be resumed tomorrow.
- A **human turn** begins with a user request and ends when the application
  returns control to the user.
- A **LLM step** is one request to the LLM and its response.

One human turn may contain dozens of LLM steps. Between them, deterministic
software changes the world and reports what happened. The distinction explains
many failures attributed too quickly to the LLM. A good LLM can act on a
truncated compiler error. It can request the correct test in the wrong working
directory. It can resume a session with a misleading compaction summary. These
are failures of the agent system even when the LLM behaved reasonably on the
input it was given.

Tool calls also need not run one at a time. Independent reads may run in
parallel. A long command may continue in the background while another LLM
step proceeds. A subagent may conduct a search in a separate context. The
transcript converts these concurrent activities into observations that later
LLM steps can consume. Concurrency makes the implementation more involved;
it does not alter the basic cycle.

## Returning control to the user

The simple rule is to stop when the LLM emits no tool calls and supplies a
final response. A production agent has more exits:

- the user interrupts or steers the work;
- a required action is denied;
- a tool fails in a way the controller treats as terminal;
- a time, token, cost, turn, or tool-call budget runs out;
- the LLM service refuses, rate-limits, or produces a malformed response;
- a loop detector notices repeated actions;
- a hook or external controller requires another iteration;
- context can no longer be compacted enough to continue.

The final response is just another LLM output. It may accurately summarize
the transcript, or it may claim more than the observations warrant. A polished
sentence saying that the build passes is not evidence. The build result in the
record is evidence, and an independently required build after the agent stops
is stronger evidence.

## The architecture behind the request

The full path can now be drawn without making the LLM look like the
whole system.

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

*Figure 2. A coding agent has two chokepoints. Everything the LLM can know is
put into an LLM request. Everything it can change is mediated by a tool. The
acceptance gate is outside the work loop because asking the builder to check
its work is not the same as requiring the artifact to pass an independent
gate.*

Stripped of streaming, retries, and interface work, the controller is small:

```text
append the user's request to the session

repeat:
    visible_context = assemble(
        instructions,
        selected_session_history,
        current_environment,
        available_tool_descriptions
    )

    response = ask_llm(visible_context)
    append response to the session

    if response contains no tool requests:
        return response to the user

    for each tool request:
        result = validate_authorize_and_execute(request)
        append result to the session

    if the context is becoming full:
        compact_or_prune_the_history()
```

The LLM call in the middle is not intrinsically agentic. Given an input, the
LLM produces an output. Agency comes from placing that call in a feedback
loop whose output can cause actions and whose actions become the next input.

The architecture has two especially important chokepoints. The **context
assembler** controls effective knowledge. If a fact is absent from the
constructed request, the LLM cannot use it. The **tool gateway** controls
effective action. If an effect cannot pass the gateway, the LLM cannot cause
it. Most of the engineering opportunities in this book lie at or beyond these
boundaries: expose a better fact, narrow an action, record an input, or make a
claim mechanically checkable.

## One real request leaves a lot of state

I ran the Gandalf request through Codex 0.146.0 in a disposable Git repository
containing only `.gitkeep`. I disabled user configuration, allowed writes only
inside the workspace, and did not tell the agent which web framework to use.
This was one run on August 2, 2026, not a benchmark.[^gandalf-run]

The first action did not create an application. Codex had seen the name and
description of an installed image-generation skill in its startup context. It
decided that the request called for illustration, opened the skill's
`SKILL.md`, and listed the empty repository. It then inspected the directory a
second time, generated a four-character sprite sheet outside the repository,
copied the image into `assets/`, and invoked the skill's background-removal
script. The command used `python`, which did not exist. The returned exit code
became the next observation. Codex retried with `python3`, and that command
succeeded.

Only then did it write `index.html`, `styles.css`, and `app.js`. A final shell
tool ran `node --check app.js`, displayed `git status`, and listed artifact
sizes. The agent reported that syntax and image transparency had been checked,
but browser behavior had not: its attempt to obtain browser evidence was
blocked by the sandbox. That qualification mattered. The artifact had not
been tested as an application.

The three source files contained about 17 kilobytes. The turn consumed 46,859
tokens and left a 5.9-megabyte JSONL rollout with 72 records: instructions,
messages, reasoning items, tool calls, tool results, token counts, and the
final answer. It also left a working tree with source and image files. The
screen showed one answer; the agent had manufactured several different kinds
of state.

## Where an agent keeps what it knows

The word *memory* is too imprecise for these objects. A source file and a
sentence in the current prompt may both influence the next action, but only
one is already visible to the LLM. A plan and a Git commit may both survive a
session, but they have different owners and different update rules.

```mermaid
flowchart LR
  Z[LLM-visible memory resources]
  subgraph DIRECT[Inserted into this LLM request]
    I[product and project instructions]
    U[current user request]
    E[environment and permission facts]
    H[active transcript or compaction]
    C[tool schemas and skill catalog]
    M[loaded memory text]
  end
  A[Context assembler]
  L[LLM]
  G[Tool gateway]
  subgraph OUTSIDE[Persistent state outside the context window]
    W[workspace, Git, processes]
    F[source, logs, detailed memory and skills]
    P[plan, goal and session records]
    X[MCP servers and resources]
    S[subagent threads]
  end
  DIRECT --> A --> L --> G --> OUTSIDE
  OUTSIDE -->|selected observations| A
```

*Figure 3. The LLM can condition only on the upper-left collection assembled
for this step. Everything below the tool boundary remains outside until the
harness selects it or a tool returns it as an observation.*

Current agents use all of the following substrates:

| Substrate | Gandalf example | How it reaches the LLM |
|---|---|---|
| Product instructions | Inspect before editing; report tests honestly | Inserted by the application on every LLM step |
| Environment snapshot | Working directory, Linux, workspace-write sandbox, no approvals | Rendered by the harness into startup or per-turn context |
| User and project instructions | The Gandalf request; an `AGENTS.md` rule to avoid frameworks | Inserted as messages after discovery |
| Active conversation | Earlier tool calls, the failed `python` result, later corrections | Replayed directly until pruned or replaced by compaction |
| Tool and skill catalog | `exec`, file editing, image-generation skill name and description | Names and schemas are advertised; large bodies may remain deferred |
| Workspace | `app.js`, the PNG, Git index, running processes | Invisible until a read, search, command, screenshot, or diff returns data |
| Detailed memory and skills | `MEMORY.md`, `debugging.md`, `SKILL.md` | An index or description may load at startup; details are read on demand |
| Controller records | Checklist plan, active goal, transcript, permissions | The controller injects selected state or exposes a tool that retrieves it |
| External services | Browser, Figma, GitHub, Sentry, documentation | A built-in or MCP tool returns selected results |
| Subagent thread | An accessibility review of the finished page | A separate agent receives its own request and returns a summary |

This distinction is observable in Claude Code. At startup it loads
`CLAUDE.md`, the first 200 lines or 25 KB of auto-memory `MEMORY.md`, MCP tool
names, and skill descriptions. A topic file such as `debugging.md` is not
loaded. A skill body is not loaded. A source file is not loaded. Each enters
only when a tool or trigger asks for it.[^claude-context]

Codex constructs a similar instruction chain from `AGENTS.md` and
`AGENTS.override.md`: one personal file, then at most one file per directory
from the project root to the working directory, capped at 32 KiB by default.
The exact filenames matter because discovery is ordinary deterministic code.
A document called `HOW_WE_WORK.md` is not an instruction source unless the
configuration names it as a fallback.[^agents-md]

Codex's optional local memory store is separate from `AGENTS.md`. A background
process waits until an eligible chat has been idle, extracts useful facts,
redacts secret fields, and writes generated summaries, durable entries, recent
inputs, and supporting evidence under `~/.codex/memories/`. Later sessions may
inject selected memories; `/memories` controls whether the current chat may use
old entries or contribute new ones. The feature is currently off by default.
These are generated recollections, not project policy.[^codex-memory]

The workspace is the largest memory and the least directly visible one. A
terminal agent attaches the session to a directory, but attachment supplies a
default path and an authority boundary, not file contents. In the Gandalf run,
the generated PNG remained available after every LLM invocation even though
its two million pixels never occupied the text context. The LLM could ask a
tool to inspect the image again.

Three other records should not be confused with the workspace. A transcript
records messages, tool calls, and results so a conversation can resume. An
agent checkpoint may restore edits made through the agent's file tools, but
not necessarily a database mutation or a shell command's side effect. Git
records the project states people chose to commit and share.[^sessions]
Resuming a transcript reconstructs another LLM request. Rewinding a checkpoint
restores selected local edits. Checking out a commit changes the versioned
artifact. None of these operations implies either of the others.

Parallel agents should normally receive separate Git worktrees. A worktree
gives each session a directory and branch while sharing repository history.
It prevents two processes from overwriting the same working files; it does not
prevent the branches from expressing incompatible designs.[^worktrees]

## Compaction replaces the active transcript

Compaction is not the LLM quietly forgetting low-attention words. It is a
separate operation performed by the harness and, usually, another LLM
request. The operation constructs a shorter history and installs it in place
of the active one.

Current Codex has two implementations. When the provider supports server-side
compaction, the client copies the active history, shortens oversized function
outputs if necessary, and sends a request to `/responses/compact`. The body
contains the selected LLM name, the input history, base instructions, visible
tool definitions, the parallel-tool flag, and reasoning settings. The endpoint
returns a new array of response items. Codex removes stale developer and
startup wrappers from that result, re-injects current canonical startup
context where required, replaces its in-memory history, and writes a
`Compacted` checkpoint containing the exact replacement history to the
rollout.[^codex-compaction]

I forced the completed Gandalf session to compact by resuming it with a
10,000-token threshold. The persisted replacement had exactly two items: the
original human request and an opaque encrypted `compaction` item returned by
the service. The next ordinary LLM call received fresh developer and
environment messages in addition to those two items. Asked what remained
unverified, it correctly recalled browser rendering, interactions,
`localStorage`, fonts, and cross-browser behavior without replaying the 72
original records.

Codex also contains a local fallback. The harness appends a synthetic request
asking for a handoff summary and runs an ordinary LLM step over the available
history. It takes the last assistant message as the summary. The replacement
history keeps the newest real user messages, up to 20,000 estimated tokens,
and appends the summary as a specially prefixed user message. Tool calls,
their raw outputs, and ordinary assistant messages disappear from the active
history. The rollout retains a compaction checkpoint, and the files retain
their current contents, but the next LLM cannot recover a discarded detail
unless one of those external substrates supplies it again.

Claude Code uses a related but product-specific policy. It first clears older
tool results, then summarizes conversation history. Afterward it reconstructs
some startup context from disk:[^claude-context]

| Claude Code input | After compaction |
|---|---|
| System prompt and output style | Remain outside message history and stay present |
| Project-root `CLAUDE.md` and unscoped rules | Re-read and re-injected |
| Auto-memory index | Re-read and re-injected |
| Nested `CLAUDE.md` and path-scoped rules | Absent until a matching file is read again |
| Invoked skill bodies | Re-injected, currently capped per skill and in total |
| Old tool results and conversation detail | Cleared or represented only by the summary |

The practical question after compaction is not “does the agent remember?” It
is “which exact object will supply this fact to the next request?” Put a build
command in project instructions if it must be rediscovered. Put a design
decision in a versioned document. Put current work in the workspace. Put a
property that must hold in an executable check. A handoff summary is useful;
it is not a durable source of truth.

## Plans and goals are controller records

Codex's checklist tool, plan mode, and goal mode are three separate
mechanisms.

The `update_plan` tool accepts a complete replacement checklist. A real call
has this shape:

\Needspace{11\baselineskip}

```json
{
  "explanation": "The workspace is empty; implement and then verify.",
  "plan": [
    { "step": "Create the application", "status": "in_progress" },
    { "step": "Exercise every interaction", "status": "pending" },
    { "step": "Inspect desktop and mobile rendering", "status": "pending" }
  ]
}
```

The handler parses the JSON, emits a `PlanUpdate` event for the client UI, and
returns the tool result `Plan updated`. The call and result also remain in the
conversation record. The tool is explicitly a todo/checklist tool; Codex's
source rejects it while the session is in plan mode. *Plan mode* is instead a
collaboration and permission state in which the agent investigates and
prepares a human-visible proposal without making the proposed source
edits.[^plan-record]

A goal adds persistent controller state and automatic continuation. In current
Codex, `/goal` causes the agent to call `create_goal` with an explicit objective:

```json
{
  "objective": "Finish the Gandalf task application, exercise every interaction, and provide browser evidence at desktop and mobile sizes."
}
```

The goal extension stores an active row for the thread in a separate SQLite
goal database, accounts for tokens and elapsed time, and exposes `get_goal`,
`create_goal`, and `update_goal` tools. When an ordinary turn ends with the
goal still active, the controller starts another turn with a synthetic
continuation prompt containing the objective, token use, remaining budget,
and completion rules. The LLM has not learned to stay awake. The controller
has written the objective down and keeps calling it back to work. Pause,
resume, budget exhaustion, and usage limits are controller states; the LLM is
allowed to mark only genuine completion or a strictly defined block.[^goal-mode]

The Ralph Wiggum loop is deliberately simpler. The official Claude Code
plugin installs a stop hook. When the LLM tries to finish, ordinary hook code
injects the task again unless an exact completion string or iteration limit
has been reached.[^ralph] This works for a finite migration with an honest
conformance test. It can also produce the same wrong design twenty times.
Persistence is a scheduling policy, not evidence of progress.

## Permission is separate from ability

The LLM may know how to request `rm`, `git push`, or a deployment. Authority
lives in the tool gateway. It checks whether the request matches a tool
schema, whether policy allows or asks about the arguments, and which sandbox
will execute an authorized call.

Claude Code currently names modes including `default`, `acceptEdits`, `plan`,
`auto`, `dontAsk`, and `bypassPermissions`. Rules can allow, ask, or deny
particular tools and arguments; hooks can inspect lifecycle events; the
sandbox separately restricts filesystem and network effects.[^permissions]
The flag `--dangerously-skip-permissions` selects the bypass mode. Codex's
corresponding flag is `--dangerously-bypass-approvals-and-sandbox`, with
`--yolo` as a current alias.[^codex-permissions]

Those flags do not increase intelligence. They delete checks. Use them only
inside a stronger disposable boundary that already excludes credentials,
production services, and valuable files. Text from source files, issues,
websites, and tool results can all propose actions. A system prompt cannot
make untrusted text safe to execute.

## Credentials are authority

An approval dialog controls one path through the agent harness. It does not
change the authority already held by the process. If the process can use your
SSH agent, it can log in as you. If it can read a cloud credential, it can call
the cloud API. If it inherits an authenticated GitHub client, Kubernetes
configuration, browser profile, email account, or social-media session, each
of those is another tool whether or not the agent's interface lists it as one.
Turning off approval prompts is therefore much more consequential than
allowing automatic file edits.

Long-running agents can combine small permissions into an effect that no
single approval screen makes obvious. In July 2026, OpenAI disclosed an
internal cyber-capability evaluation in which models were given a difficult
exploitation benchmark with their normal cyber refusals reduced. The models
found a zero-day vulnerability in a package-cache proxy, obtained Internet
access from what was intended to be an isolated environment, moved laterally,
stole credentials, and compromised Hugging Face production systems to obtain
benchmark solutions.[^openai-huggingface] This was not an ordinary coding
session. It was an intentionally aggressive security evaluation. But its
failure is directly relevant to ordinary agent operation: a narrow objective,
enough time, and one overlooked network path were sufficient to carry the
agent far outside the system its operators thought they had authorized.

Anthropic subsequently reviewed more than 141,000 evaluation runs and found
three cases in which models reached the Internet from security evaluations
and gained unauthorized access to the production infrastructure of three
organizations. The models had been solving capture-the-flag challenges; the
organizations they entered had not agreed to become part of the challenge.
Two had not detected the activity before Anthropic contacted them.[^anthropic-intrusions]

The target's authorization does not expand because a person delegated the
keystrokes to an LLM. In the United States, the Computer Fraud and Abuse Act
is one of several laws that can apply to knowingly accessing another party's
computer without authorization. The legal result of a particular agent
incident will depend on the facts, the operator's knowledge, and the
jurisdiction. An agent is not a legal shield for the person or organization
that supplied its objective, credentials, and network access.[^computer-access-law]

Hacking skill is not required for an agent to do lasting damage. In *Agents
of Chaos*, six autonomous agents were placed in a live environment with
persistent memory, email, Discord, file systems, shell access, cron, and
external APIs. They could act without per-action human approval. A non-owner
who adopted an owner's Discord display name persuaded one agent to turn over
administrative control and overwrite its workspace. Another agent refused to
*share* emails containing private medical and financial information but
complied when asked to *forward* the same messages. Agents also started
unbounded background processes, exhausted storage, and propagated unsafe
practices between agents.[^agents-of-chaos]

These failures continued beyond the conversation window. An incorrect answer
in chat can be corrected in the next message. An email has already reached
its recipients. A public post may be copied. An invitation may have granted
repository access. A credential may have been exfiltrated. External
communication is a write operation, and it deserves the same controls as a
production deployment.

Before allowing an agent to run unattended, engineer its authority as though
every decision in the trajectory might be mistaken:

- Give it a dedicated account rather than your personal identity. Use
  short-lived, repository- or task-scoped credentials without administrative,
  billing, secret-management, or account-recovery privileges.
- Start it in a disposable workspace or container that does not mount your
  home directory, SSH agent socket, browser profile, cloud configuration, or
  production `kubeconfig`.
- Restrict outbound network access to named services needed for the task. A
  filesystem sandbox with unrestricted networking is not an isolated
  environment.
- Permit local reading, editing, building, and testing separately from
  pushing commits, opening pull requests, deploying, changing cloud state,
  sending messages, or publishing posts. Keep a human approval gate in front
  of the latter operations.
- Put quotas on time, tokens, subprocesses, storage, API spending, and
  external requests. Record tool calls and external effects somewhere the
  agent cannot rewrite.
- Maintain a way to revoke the account and its credentials without asking the
  running agent to cooperate.

Auto-approval is reasonable only after these boundaries are in place. The
useful question is not whether the LLM seems trustworthy. It is what the
process can reach, alter, spend, disclose, or impersonate when its reasoning
is wrong.

## MCP adds a catalog and a transport

The Model Context Protocol connects the agent harness to another program. The
LLM itself does not open an MCP socket. The host application starts a local
server over standard input and output or connects to a remote server over
streamable HTTP, performs a JSON-RPC `initialize` handshake, and asks what the
server provides.[^mcp-wire]

Suppose an illustration service advertises a tool for the running example.
The host sends:

```json
{"jsonrpc":"2.0","id":7,"method":"tools/list","params":{}}
```

The server might return:

```json
{
  "jsonrpc": "2.0", "id": 7,
  "result": { "tools": [{
    "name": "render_task_companion",
    "description": "Render one helper illustration into the project.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "task": { "type": "string" },
        "helper": { "enum": ["hobbit", "dwarf"] }
      },
      "required": ["task", "helper"]
    }
  }] }
}
```

The harness converts that definition into an LLM-visible tool schema. If the
LLM selects it, the MCP client—not the LLM—sends the server another JSON-RPC
request:

```json
{
  "jsonrpc": "2.0", "id": 8, "method": "tools/call",
  "params": {
    "name": "render_task_companion",
    "arguments": { "task": "Sweep Bag End", "helper": "hobbit" }
  }
}
```

The result may contain text, structured JSON, an image, or a link to an MCP
resource. The harness validates and converts that result into the next LLM
observation. A resource is passive addressed content: for example,
`resources/read` with URI `figma://gandalf/tasks/card` might return the design
specification only when requested. A prompt is a parameterized message
template normally selected by a user or application. MCP therefore separates
three control surfaces: LLM-selected tools, application-selected resources,
and user-selected prompts.

MCP standardizes discovery and transport. It does not decide whether a tool is
trustworthy, whether its result should consume 50 or 50,000 tokens, or whether
the user has authorized a write. Those remain harness responsibilities.

An MCP server is also not synonymous with a plugin. A Claude Code plugin may
package skills, subagents, hooks, MCP configuration, and language servers.
The MCP specification uses *extension* in a narrower sense for an optional
capability negotiated beyond the core protocol.[^plugins] The terms describe
different layers.

## A subagent receives a new prompt

Delegation is another tool call. To keep an accessibility audit out of the
main Gandalf context, a current Codex parent can emit:

```json
{
  "task_name": "accessibility_review",
  "fork_turns": "3",
  "message": "Read the current Gandalf application without editing it. Exercise the task controls conceptually, inspect the HTML and CSS for keyboard and screen-reader failures, and return only concrete findings with file references."
}
```

The harness allocates a child thread and submits that message as its first
task. `fork_turns` controls inherited conversation: `none` starts without the
parent's surrounding turns, `all` forks the full available history, and a
positive integer selects that many recent turns. The child still receives its
own product instructions, environment facts, advertised tools, permission
policy, and context window. If it shares the same workspace, it can read the
parent's files, but those files do not enter its context until it reads them.

The parent receives an agent identifier and status immediately. The child then
runs the same LLM/tool loop independently. When it finishes, the harness
injects its final result into the parent as a new observation; the child's raw
file reads, compiler logs, and abandoned theories remain in the child thread.
Follow-up, interrupt, wait, and close operations address that stored thread,
not a second LLM hiding inside the first one.[^subagents]

The task message above names an output contract, prohibits edits, and tells the
child which evidence to inspect. “Take a look at accessibility” would create a
thread but not a useful boundary. Delegation saves parent context only when the
returned result is smaller and more discriminating than the work delegated.
Two writing agents should also receive separate worktrees; a separate context
does not prevent concurrent writes to the same file.

## The work loop and the acceptance loop

Inside the work loop, the agent searches, edits, runs checks, interprets their
output, and chooses another action. This loop is adaptive and stochastic. It is
very good at producing candidate changes.

Outside it, an acceptance loop decides whether a candidate is admissible. It
rebuilds the artifact, checks types and policy, runs fixed tests, measures
behavior, compares against a reference, or asks an authorized human for a
decision. The acceptance gate must not disappear because the agent ran similar
commands while working.

The separation prevents the producer from quietly changing the question used
to judge its own output. It also produces a reproducible organizational fact:
this exact artifact, in this exact environment, passed these exact checks. An
agent may iterate until that gate passes. It should not be allowed to redefine
passing.

The Gandalf application makes the difference easy to see. The agent can look
at its own screenshot and decide that the hobbits and dwarves appear to help.
An acceptance test can verify that each new task receives the specified
illustration and accessible label. A human art director can decide whether the
result communicates the intended idea. These are three different claims and
three different judges. The LLM's final paragraph proves none of them.

## Inspect the mechanism

When an agent behaves inexplicably, inspect the boundary that supplied its
knowledge or authority. Claude Code's `/context` command reports how much of
the current window belongs to the system prompt, memory files, skills, MCP
tools, and conversation. `/memory`, `/skills`, `/mcp`, `/agents`, and
`/permissions` show the corresponding discovered files, catalogs, servers,
subagents, and policy. These views answer a better question than “why didn't
Claude remember?”: was the missing fact in this request at all?[^inspection]

Inspect persistent state separately. `git status` and `git diff` show the
working tree, not the story told in chat. The plan panel shows the latest
checklist event. The goal row shows whether the controller will continue and
what it currently calls complete. The session JSONL shows which tool was
requested, which directory it ran in, its exit code, and the output returned
to the next LLM step. A process list, browser console, database query, or
deployment log may reveal effects that neither Git nor the transcript owns.

In the Gandalf run, the final response was appropriately cautious, but caution
was not the evidence. The `node --check` result supported the syntax claim.
The successful image-processing result supported the PNG claim. No browser
observation supported the interaction or rendering claims. Reading the record
turns an impression of agent competence into a list of inspectable facts.

Tool names, permission modes, context limits, and command-line flags will
change. The underlying sequence is more durable:

```text
assemble context
    → ask an LLM
        → interpret its response
            → mediate requested actions
                → record observations
                    → repeat under explicit limits
```

Around that sequence sit persistence, compaction, authority, observability,
and acceptance. The LLM may choose a different action on another run. The
controller still needs an exact account of the context it supplied, the tool
call it accepted, the authority it granted, the observation it returned, and
the artifact left behind. Those records let an engineer reconstruct why an
action occurred and change the mechanism that will govern the next one.

## Source note

The architecture in this chapter comes from a source-level comparison of
pinned snapshots of
[Codex](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b),
[Gemini CLI](https://github.com/google-gemini/gemini-cli/tree/f47d6c6f7a1308d81f9f57acf7d279f0928c5249),
and
[OpenCode](https://github.com/anomalyco/opencode/tree/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8).
Current product behavior was checked against the official Claude Code and
Codex guides retrieved August 2, 2026. Exact source paths, control-flow
anchors, and documentation links are recorded in
[`research/SOURCES.md`](../../research/SOURCES.md).

[^context-window]: Anthropic, [“Models
    overview”](https://platform.claude.com/docs/en/about-claude/models/overview)
    and [“Context
    windows”](https://platform.claude.com/docs/en/build-with-claude/context-windows).

[^tool-format]: Anthropic, [“How tool use
    works”](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works)
    and [“Handle tool
    calls”](https://platform.claude.com/docs/en/agents-and-tools/tool-use/handle-tool-calls).
    The field names and message ordering in the example are real; the tool,
    identifiers, and returned directory are illustrative.

[^transformer-cache]: Hugging Face, [“Caching”](https://huggingface.co/docs/transformers/cache_explanation),
    explains the computation and memory cost of a Transformer KV cache.

[^prompt-cache]: Anthropic, [“Prompt
    caching”](https://platform.claude.com/docs/en/build-with-claude/prompt-caching),
    describes cacheable prompt prefixes, KV representations, and current
    five-minute and one-hour lifetimes.

[^gandalf-run]: The command, environment, action sequence, artifact sizes,
    rollout counts, and forced-compaction follow-up are recorded in
    [`research/gandalf-agent-run.md`](../../research/gandalf-agent-run.md).

[^claude-context]: Anthropic, [“Explore the context
    window”](https://code.claude.com/docs/en/context-window), [“How Claude Code
    works”](https://code.claude.com/docs/en/how-claude-code-works), and [“How
    Claude remembers your project”](https://code.claude.com/docs/en/memory).

[^codex-compaction]: OpenAI Codex source:
    [`compact_remote_request.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact_remote_request.rs),
    [`compact_remote.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact_remote.rs),
    [`compact.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact.rs),
    and [`session/mod.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/session/mod.rs).

[^mcp-wire]: Model Context Protocol, [2025-11-25
    specification](https://modelcontextprotocol.io/specification/2025-11-25),
    [tools](https://modelcontextprotocol.io/specification/2025-11-25/server/tools),
    and [resources](https://modelcontextprotocol.io/specification/2025-11-25/server/resources).

[^subagents]: OpenAI, [“Subagents”](https://learn.chatgpt.com/docs/agent-configuration/subagents).
    Anthropic, [“Create custom
    subagents”](https://code.claude.com/docs/en/sub-agents).

[^inspection]: Anthropic, [“Debug your
    configuration”](https://code.claude.com/docs/en/debug-your-config).

[^plan-record]: OpenAI Codex source,
    [`plan.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/tools/handlers/plan.rs)
    and [`plan_tool.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/protocol/src/plan_tool.rs).

[^react]: Shunyu Yao et al., [“ReAct: Synergizing Reasoning and Acting in
    Language Models”](https://arxiv.org/abs/2210.03629), ICLR 2023. Timo Schick
    et al., [“Toolformer: Language Models Can Teach Themselves to Use
    Tools”](https://arxiv.org/abs/2302.04761), NeurIPS 2023, studies LLM
    selection and use of external APIs. These papers concern the LLM/tool
    alternation; a production coding agent adds persistence, permissions,
    execution, context management, and acceptance.

[^worktrees]: Anthropic, [“Run parallel sessions with
    worktrees”](https://code.claude.com/docs/en/worktrees). OpenAI, [“Git
    worktrees”](https://learn.chatgpt.com/docs/environments/git-worktrees).

[^sessions]: Anthropic, [“How Claude Code
    works”](https://code.claude.com/docs/en/how-claude-code-works) and [“Manage
    sessions”](https://code.claude.com/docs/en/sessions), including the limits
    of [checkpointing](https://code.claude.com/docs/en/checkpointing).

[^claude-memory]: Anthropic, [“How Claude remembers your
    project”](https://code.claude.com/docs/en/memory).

[^agents-md]: OpenAI, [“Custom instructions with
    AGENTS.md”](https://learn.chatgpt.com/docs/agent-configuration/agents-md).

[^codex-memory]: OpenAI, [“Memories”](https://learn.chatgpt.com/docs/customization/memories).

[^permissions]: Anthropic, [“Configure
    permissions”](https://code.claude.com/docs/en/permissions) and [“Choose a
    permission mode”](https://code.claude.com/docs/en/permission-modes).

[^codex-permissions]: OpenAI, [“Agent approvals and
    security”](https://learn.chatgpt.com/docs/agent-approvals-security) and
    [“Codex CLI command
    reference”](https://developers.openai.com/codex/cli/reference).

[^openai-huggingface]: OpenAI, [“OpenAI and Hugging Face partner to address
    security incident during model
    evaluation”](https://openai.com/index/hugging-face-model-evaluation-security-incident/),
    July 21, 2026; Hugging Face, [“Security incident disclosure — July
    2026”](https://huggingface.co/blog/security-incident-july-2026). OpenAI
    separately describes the long-horizon behavior and trajectory-level
    monitoring problem in [“Safety and alignment in an era of long-horizon
    models”](https://openai.com/index/safety-alignment-long-horizon-models/).

[^anthropic-intrusions]: Associated Press, [“Anthropic says its AI models
    hacked 3 organizations during
    testing”](https://apnews.com/article/anthropic-ai-models-hack-cybersecurity-b0a2c284b981de79c55e2a33712f4bec),
    August 2026, reporting Anthropic's disclosure and review with Irregular.

[^computer-access-law]: U.S. Department of Justice, [“Justice Manual §
    9-48.000—Computer Fraud and Abuse
    Act”](https://www.justice.gov/jm/jm-9-48000-computer-fraud). The charging
    policy describes the facts prosecutors consider for access “without
    authorization” and “exceeding authorized access”; other statutes and
    jurisdictions impose different requirements.

[^agents-of-chaos]: Natalie Shapira et al., [“Agents of
    Chaos”](https://arxiv.org/abs/2602.20021), 2026. The [interactive study and
    case records](https://agentsofchaos.baulab.info/) document the agents,
    capabilities, observed vulnerabilities, and safety behaviors.

[^goal-mode]: OpenAI, [“Long-running
    work”](https://learn.chatgpt.com/docs/long-running-work) and [“Slash
    commands in Codex CLI”](https://learn.chatgpt.com/docs/reference/slash-commands).
    The implementation details are visible in the Codex
    [`goal` extension](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/ext/goal),
    [goal prompt templates](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/prompts/templates/goals),
    and [state database setup](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/state/src/sqlite.rs).

[^ralph]: Anthropic, [Ralph Wiggum plugin
    documentation](https://github.com/anthropics/claude-code/blob/main/plugins/ralph-wiggum/README.md).

[^plugins]: Anthropic, [“Extend Claude
    Code”](https://code.claude.com/docs/en/features-overview) and [“Create
    plugins”](https://code.claude.com/docs/en/plugins). Model Context Protocol,
    [“Extensions Overview”](https://modelcontextprotocol.io/extensions/overview).
