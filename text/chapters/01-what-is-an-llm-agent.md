# Chapter 1: What Is an LLM Agent?

Open a coding agent in an empty repository and type:

> I would like you to code a to-do list application for Gandalf, with new
> tasks illustrated by hobbits and old obligations by scenes from Mordor.

The screen may immediately announce that the agent is planning, searching, or
writing files. It may ask which framework to use. It may create a web
application, start a development server, inspect the result in a browser, fix
an error, and report that the work is done. This looks like one continuous act
of programming.

It is not. The request passes through a small cycle made from a language model
and a surprising amount of ordinary software. The language model cannot see
the repository, run a command, remember a previous session, or modify a file.
On each step it receives a constructed request and returns a constructed
response. The program around it supplies everything else.

An LLM agent is a model placed inside a software loop.

## The request enters a program

The sentence about Gandalf first reaches the agent application, not the
language model. The application already has state. It knows which directory it
was started in, whether that directory is a Git repository, which permission
mode is active, which tools have been installed, which conversation is open,
and which model the user selected. It may know that an editor has a particular
file selected or that a browser is displaying a local development server.

The application records the user's text in a session and begins a *model
step*. To prepare that step, it assembles a request from several sources:

1. **Product instructions** tell the model that it is operating as a coding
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

The exact wire format differs across products and model providers, but the
constructed request is logically something like this:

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
system prompt.[^claude-memory] The engineering fact is the same: some program
chooses a finite representation of the situation and sends it to the model.

The repository itself is not in that request. A few automatically loaded
instructions may be present, but source files enter only when the application
or the model reads them. Ten thousand files can sit under the working
directory without consuming the model's context and without being known to the
model. A workspace is a field of possible observations, not an observation.

## One model step

The model reads the constructed request and predicts a response. A chat model
can ordinarily return text. A tool-using model can also return typed requests
that the agent application recognizes. The first response to the Gandalf task
might contain no user-facing prose at all. It might ask to list the directory:

```json
{
  "name": "list_files",
  "arguments": { "path": "." }
}
```

This object does not list anything. It is a proposal to the agent harness.
The harness checks that `list_files` exists and that its arguments match the
schema. It applies permission and sandbox rules, runs the implementation of
the tool, captures the result, and appends an observation to the session:

```text
TOOL RESULT: list_files
.git/
CLAUDE.md
package.json
src/
```

The harness then assembles another request. It includes enough history for the
model to see its call and the returned listing. The model may ask to read
`package.json` and `CLAUDE.md`. Those results produce another model step. The
cycle continues.

The model does not remain running between these steps, watching the tools as
they work. It is invoked again with a larger account of what happened. Apparent
continuity comes from the session transcript and the state of the workspace,
both maintained outside the model.

Observation-action loops are much older than language models. A controller
observes a state, chooses an action, observes the new state, and repeats. Work
such as ReAct made the alternation explicit for language models.[^react] A
coding agent adds tool execution, valuable persistent artifacts, permissions,
context management, and a human interface to this old pattern.

## The long trace behind one reply

The user experiences a single turn: request in, completed application out.
Inside that turn, a plausible trace might look like this:

```text
human: build the Gandalf to-do application

model step 1: list the workspace
tool: return file names

model step 2: read package.json and project instructions
tools: return both files

model step 3: propose a short implementation plan
session: record the plan

model step 4: create the application files
tools: apply edits and return changed-file summaries

model step 5: run the unit tests and production build
tool: tests pass; build fails with a missing image import

model step 6: inspect the failing source and available assets
tools: return the source and asset names

model step 7: replace the import and run the build again
tools: apply the edit; build passes

model step 8: start the application and inspect it in a browser
tools: return a screenshot and browser-console output

model step 9: fix an unreadable label and rerun the relevant checks
tools: apply the edit; return passing checks and a new screenshot

model step 10: summarize the files changed, behavior built, and checks run
human: receives control again
```

Three units are easy to confuse:

- A **session** is a stored conversation that may be resumed tomorrow.
- A **human turn** begins with a user request and ends when the application
  returns control to the user.
- A **model step** is one request to the language model and its response.

One human turn may contain dozens of model steps. Between them, deterministic
software changes the world and reports what happened. The distinction explains
many failures attributed too quickly to the model. A good model can act on a
truncated compiler error. It can request the correct test in the wrong working
directory. It can resume a session with a misleading compaction summary. These
are failures of the agent system even when the model behaved reasonably on the
input it was given.

Tool calls also need not run one at a time. Independent reads may run in
parallel. A long command may continue in the background while another model
step proceeds. A subagent may conduct a search in a separate context. The
transcript converts these concurrent activities into observations that later
model steps can consume. Concurrency makes the implementation more involved;
it does not alter the basic cycle.

## Returning control to the user

The simple rule is to stop when the model emits no tool calls and supplies a
final response. A production agent has more exits:

- the user interrupts or steers the work;
- a required action is denied;
- a tool fails in a way the controller treats as terminal;
- a time, token, cost, turn, or tool-call budget runs out;
- the model service refuses, rate-limits, or produces a malformed response;
- a loop detector notices repeated actions;
- a hook or external controller requires another iteration;
- context can no longer be compacted enough to continue.

The final response is just another model output. It may accurately summarize
the transcript, or it may claim more than the observations warrant. A polished
sentence saying that the build passes is not evidence. The build result in the
record is evidence, and an independently required build after the agent stops
is stronger evidence.

## The architecture behind the request

The full path can now be drawn without making the language model look like the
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

The LLM call in the middle is not intrinsically agentic. Given an input, the
model produces an output. Agency comes from placing that call in a feedback
loop whose output can cause actions and whose actions become the next input.

The architecture has two especially important chokepoints. The **context
assembler** controls effective knowledge. If a fact is absent from the
constructed request, the model cannot use it. The **tool gateway** controls
effective action. If an effect cannot pass the gateway, the model cannot cause
it. Most of the engineering opportunities in this book lie at or beyond these
boundaries: expose a better fact, narrow an action, record an input, or make a
claim mechanically checkable.

## Context is a budget, not a notebook

Every instruction, message, source excerpt, command result, image, and tool
schema occupies a finite context window. An agent doing real work fills that
window quickly. Build logs can be enormous. A repository search can return
thousands of matches. Ten rounds of unsuccessful debugging preserve ten
theories that are no longer useful.

Agents therefore curate history. They truncate tool output, clear obsolete
results, preserve recent messages, summarize older work, or begin a new model
context from a compact state. Claude Code automatically clears older tool
output and compacts a long conversation; Codex, Gemini CLI, and OpenCode have
their own versions of the same machinery.[^agent-guides]

Compaction is lossy. A summary may retain a decision and lose the observation
that justified it. A correction spoken early in the session can vanish from
active context even while remaining in the stored transcript. The next model
step then behaves consistently with the summary and inconsistently with the
forgotten requirement.

A conversation is a poor home for a fact that must remain true. Put durable
instructions in a versioned project file. Put important decisions in ordinary
design artifacts. Put invariants in checks. The model may forget all three;
the harness can present the files again, and the build can enforce the checks
without asking the model to remember.

## How agents manufacture familiar effects

Products such as Claude Code and Codex can feel mysterious because their user
interfaces name high-level effects: memory, plan mode, checkpoint, goal mode,
subagent. Underneath, these effects are made from files, transcripts,
permissions, tools, and control loops.

### A workspace is an authority boundary, not model memory

A terminal agent normally attaches a session to the directory in which it was
started. The directory establishes a default place for file tools and shell
commands. Trust decisions, permission rules, and sandbox policy determine how
far outside it tools may reach. The model still sees only the files that are
read into context.

Parallel agents should not edit the same checkout. Git worktrees provide a
simple isolation mechanism: each session receives its own directory and branch
while sharing repository history. Claude Code's current `--worktree name`
option creates a checkout under `.claude/worktrees/name` by default; its
desktop application creates a worktree for each new session. Codex likewise
uses worktrees to isolate concurrent chats.[^worktrees] A worktree prevents two
agents from overwriting the same working files. It does not prevent both from
making logically incompatible changes that later conflict at integration.

### “Remember my old work” names three different operations

Claude Code records each message, tool call, and result in a local JSONL
transcript under `~/.claude/projects/`. That record permits a user to resume,
fork, and rewind a conversation. Resuming reconstructs model input from stored
data; it does not reactivate a model that was waiting in memory.[^sessions]

Before its file-editing tools change a file, Claude Code also saves a
checkpoint. The rewind interface can restore conversation state, edited files,
or both. Checkpoints are local undo, with important limits: changes made by
shell commands, external programs, or remote APIs are not necessarily
captured.[^checkpoints]

Git supplies the third history. Commits and branches are explicit,
collaborative, long-lived records of repository states. Agent checkpoints do
not replace them. For an ambitious task, these three histories answer three
different questions:

- **Transcript:** What did the human, model, and tools say happened?
- **Checkpoint:** Can I quickly undo edits made during this session?
- **Version control:** Which artifact did the project deliberately preserve,
  review, share, and integrate?

Confusing them is dangerous. A transcript can claim that a file was restored
when a shell command left it changed. A checkpoint can recover files without
recovering a database migration. A Git commit can faithfully preserve a bad
artifact.

### Memory is text retrieved into a later request

Every new Claude Code session begins with a fresh model context. Persistent
instructions live in ordinary Markdown files. Organization policy may supply a
managed `CLAUDE.md`; a user can keep personal instructions in
`~/.claude/CLAUDE.md`; a repository can version `CLAUDE.md` or
`.claude/CLAUDE.md`; and `CLAUDE.local.md` can hold unshared project-specific
preferences. The harness discovers applicable files and injects their contents
into the conversation.[^claude-memory]

Codex builds a similar instruction chain from `AGENTS.md` and
`AGENTS.override.md` files, starting with personal guidance and walking from
the project root toward the current directory.[^agents-md] The filenames and
precedence rules differ; the mechanism is still discovery followed by context
injection.

Claude Code also has *auto memory*: notes that the agent writes for later
sessions. As of August 2026, those files live under
`~/.claude/projects/<project>/memory/`. A short `MEMORY.md` index is loaded at
startup, while topic files can be read on demand. They are plain Markdown that
the user can inspect, edit, or delete.

The implementation removes some romance from the word *memory*. It is a
retrieval policy over external text. Its contents may be stale, mistaken,
conflicting, or crowded out of context. `CLAUDE.md` influences model behavior;
it does not enforce a security policy. A rule that must hold belongs in the
permission system, a hook, a type checker, or another deterministic gate.

### Permission is separate from ability

The model may know how to request `rm`, `git push`, or a production deployment.
That does not give it authority to do so. A mature tool gateway distinguishes
three questions:

1. Is this a valid request for a known tool?
2. Is this user or project willing to authorize it?
3. In what sandbox can it execute even if the model or the authorization is
   mistaken?

Claude Code currently offers modes including `default`, `acceptEdits`,
`plan`, `auto`, `dontAsk`, and `bypassPermissions`. The modes set different
baselines for reading, editing, executing, asking, and denying. More specific
allow, ask, and deny rules can govern individual tools and arguments. Hooks can
inspect calls at lifecycle boundaries. A sandbox separately restricts
filesystem and network access.[^permissions]

The deliberately alarming Claude Code flag
`--dangerously-skip-permissions` selects `bypassPermissions`. Codex's
corresponding full-access flag is
`--dangerously-bypass-approvals-and-sandbox`, with `--yolo` as an actual
alias in its current CLI.[^codex-permissions] These modes do not make the agent
smarter or more autonomous in any interesting sense. They remove enforcement.
They are appropriate only when some stronger external boundary—an expendable
container or virtual machine, for example—already limits the damage.

Clicking “always allow” deserves the same engineering attention as adding a
capability to any other program. The permission is part of the system's attack
surface. Source files, websites, issue text, and tool output can all contain
instructions the model mistakes for authority. A prompt saying “do not leak
credentials” cannot substitute for a process that cannot read the credentials.

### Plan, goal, and loop control different boundaries

The words are often used interchangeably, but the mechanisms differ.

| Mechanism | Persistent object | Controller behavior | How it ends |
|---|---|---|---|
| Ordinary turn | User request and transcript | Repeat model and tool steps | Model returns control or a stop condition fires |
| Plan mode | Proposed approach in the session | Permit investigation but withhold source edits | Human rejects, revises, or approves the plan |
| Goal mode | Outcome and completion criteria attached to the chat | Continue work across normal turn boundaries while tracking the objective | Goal is completed, blocked, paused, edited, or cleared |
| Ralph-style loop | Repeated prompt, iteration count, optional completion string | Intercept stopping and present the task again | Completion string, iteration limit, or external interruption |

In Claude Code, plan mode is both a conversational convention and a permission
mode. The agent may read and investigate, but it does not edit the source. It
presents a plan for review; approval switches the session into a mode that can
act. A plan is not the model's private chain of thought. It is a human-visible
artifact plus a controller state. It can be edited, criticized, and rejected.

Codex's current `/goal` mode addresses longer work. The goal text becomes both
the first prompt and the completion criterion for the task. The application
keeps that goal attached to the chat, displays progress, and permits the user
to pause, resume, edit, or clear it. A goal may run for hours or days, but it
retains the chat's existing sandbox and approval policy and still pauses when
it needs a decision.[^goal-mode]

Goal mode belongs to the harness. The model does not acquire patience. The
harness keeps arranging further opportunities to act, preserves task state,
accounts for resources, and decides when to continue. A useful goal names an
outcome, constraints, and evidence of completion. “Work on the Gandalf app” is
an activity. “Implement the specified behavior, pass the test and production
build, and provide browser evidence at mobile and desktop sizes” gives the
controller and the model something to finish.

The Ralph Wiggum technique is a more primitive persistence mechanism. The
official Claude Code plugin implements it with a stop hook. When Claude tries
to exit, the hook presents the same task again, leaving the changed workspace
and conversation as evidence of prior attempts. The command accepts a maximum
iteration count and an optional exact completion string.[^ralph]

Ralph works best when the environment can state progress unambiguously: a
finite migration, a passing conformance suite, or a list of mechanically
checkable tasks. On an underspecified design problem, repetition can multiply
code without improving the result. An iteration limit prevents infinite
execution; it does not make the loop converge. Goal mode provides a richer
lifecycle, but it cannot repair a goal whose definition of done is empty.

### MCP is a tool protocol, not another model

The Model Context Protocol, or MCP, gives an agent a standard way to connect to
external programs. An MCP server can advertise three especially important
kinds of object:

- **tools**, which the model may ask the harness to call;
- **resources**, which the user or agent can retrieve into context;
- **prompts**, which provide reusable parameterized instructions.

The server may be a local process connected over standard input and output or
a remote service reached over HTTP. During connection, the harness discovers
the server's capabilities. Tool names, descriptions, and argument schemas then
join the model-visible tool surface, sometimes only when a tool-search
mechanism decides they are relevant. Calls still pass through the agent's
permission and result-handling machinery.[^mcp]

An MCP server can make GitHub issues, database schemas, browser actions,
observability systems, or an internal deployment service available through a
common interface. It does not load those systems into the model. It creates a
new observation and action boundary. The quality of the descriptions, the
specificity of the schemas, the permission rules, the size of returned data,
and the trustworthiness of the server all affect the resulting agent.

The word *extension* can conceal two different things. An MCP server extends
the live tool and data surface through a protocol. A Claude Code *plugin* is a
distributable package that may bundle skills, subagents, hooks, MCP server
configurations, language servers, and other components.[^plugins] A skill is
mostly a reusable set of instructions and supporting artifacts. A hook is
ordinary code invoked at a defined lifecycle event. A subagent is another
bounded model-and-tool loop. A plugin packages these mechanisms; it is not one
mechanism itself.

The MCP specification also gives *extension* a formal meaning: an optional,
negotiated capability beyond the core protocol. Current examples cover
interactive applications, additional authorization methods, and asynchronous
tasks. Clients and servers advertise which extensions they support, and an
implementation that lacks one must fall back or reject an operation whose
semantics require it.[^mcp-extensions] This is different from the colloquial
practice of calling every installed MCP server an “extension.”

### A subagent is another bounded loop

A parent agent can delegate repository exploration, review, planning, or
implementation to a subagent. In most systems this means another instance of
the same loop with a narrower task, a separate context, selected tools, a
permission boundary, and sometimes a separate worktree. Its result returns to
the parent as another observation.

Isolation is the point. A search subagent can consume fifty file reads and
return a one-page finding instead of filling the parent's context with raw
source. A review subagent can receive the diff without inheriting every
rationalization produced while writing it. An implementation subagent can
work on another branch without racing the parent for the same files.

Delegation does not manufacture independence automatically. Five subagents
given the same incomplete specification and the same misleading tests can
produce five correlated mistakes. The parent must decide which context,
authority, workspace, and acceptance evidence cross each boundary.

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
at its own screenshot and decide that old obligations evoke Mordor. An
acceptance test can verify that tasks older than the threshold receive the
specified asset and accessible label. A human art director can decide whether
the result communicates the intended mood. These are three different claims
and three different judges. The model's final paragraph proves none of them.

## Where the engineer has leverage

The architecture identifies the controls available to an engineer.

**Choose an observable goal.** State the behavior that should change, the
constraints that must not change, and the evidence that will count as
completion. A prompt is the first input to a longer system, not the system's
specification.

**Improve observations.** Give the agent commands that reveal useful facts.
Improve error messages. Record seeds. Expose hidden state. Stop a comparison at
the first divergence. A precise observation can replace pages of exhortation.

**Shape the action space.** Use types, schemas, narrow tools, sandboxed
worktrees, and explicit permissions. Make dangerous and irrelevant actions
unavailable instead of asking a stochastic component to refrain from them.

**Put durable facts in durable substrates.** Move recurring corrections from
chat into versioned instructions. Move consequential decisions into schemas,
state machines, and interfaces. Move invariants from prose into executable
checks.

**Control step size with feedback.** Ask for changes small enough that the
available observations can localize a mistake. The largest safe step is the
largest change the system can check cheaply and unambiguously, not the largest
change the model can produce.

**Keep acceptance independent.** Let the agent run tests as it works. Then run
the required gate outside its discretion. Keep some evaluations out of the
optimization loop when overfitting is a risk.

**Start fresh when context decays.** A session full of abandoned theories and
compensating edits is a bad input to the next model step. Preserve the facts
that survived testing, put them in the repository, and begin a clean session.

Tool names, permission modes, context limits, and command-line flags will
change. The underlying sequence is more durable:

```text
assemble context
    → ask a model
        → interpret its response
            → mediate requested actions
                → record observations
                    → repeat under explicit limits
```

Around that sequence sit persistence, compaction, authority, observability,
and acceptance. Engineering machine-written code does not require the model to
become predictable. It requires a predictable system around what the model
produces.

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

[^react]: Shunyu Yao et al., [“ReAct: Synergizing Reasoning and Acting in
    Language Models”](https://arxiv.org/abs/2210.03629), ICLR 2023. Timo Schick
    et al., [“Toolformer: Language Models Can Teach Themselves to Use
    Tools”](https://arxiv.org/abs/2302.04761), NeurIPS 2023, studies model
    selection and use of external APIs. These papers concern the model/tool
    alternation; a production coding agent adds persistence, permissions,
    execution, context management, and acceptance.

[^agent-guides]: Anthropic, [“How Claude Code
    works”](https://code.claude.com/docs/en/how-claude-code-works), [“Best
    practices for Claude
    Code”](https://code.claude.com/docs/en/best-practices), and [“Common
    workflows”](https://code.claude.com/docs/en/common-workflows). OpenAI,
    [“Prompting”](https://learn.chatgpt.com/docs/prompting) and [“Long-running
    work”](https://learn.chatgpt.com/docs/long-running-work).

[^worktrees]: Anthropic, [“Run parallel sessions with
    worktrees”](https://code.claude.com/docs/en/worktrees). OpenAI, [“Git
    worktrees”](https://learn.chatgpt.com/docs/environments/git-worktrees).

[^sessions]: Anthropic, [“How Claude Code
    works”](https://code.claude.com/docs/en/how-claude-code-works) and [“Manage
    sessions”](https://code.claude.com/docs/en/sessions).

[^checkpoints]: Anthropic,
    [“Checkpointing”](https://code.claude.com/docs/en/checkpointing).

[^claude-memory]: Anthropic, [“How Claude remembers your
    project”](https://code.claude.com/docs/en/memory).

[^agents-md]: OpenAI, [“Custom instructions with
    AGENTS.md”](https://learn.chatgpt.com/docs/agent-configuration/agents-md).

[^permissions]: Anthropic, [“Configure
    permissions”](https://code.claude.com/docs/en/permissions) and [“Choose a
    permission mode”](https://code.claude.com/docs/en/permission-modes).

[^codex-permissions]: OpenAI, [“Agent approvals and
    security”](https://learn.chatgpt.com/docs/agent-approvals-security) and
    [“Codex CLI command
    reference”](https://developers.openai.com/codex/cli/reference).

[^goal-mode]: OpenAI, [“Long-running
    work”](https://learn.chatgpt.com/docs/long-running-work) and [“Slash
    commands in Codex
    CLI”](https://learn.chatgpt.com/docs/reference/slash-commands).

[^ralph]: Anthropic, [Ralph Wiggum plugin
    documentation](https://github.com/anthropics/claude-code/blob/main/plugins/ralph-wiggum/README.md).

[^mcp]: Anthropic, [“Connect Claude Code to tools via
    MCP”](https://code.claude.com/docs/en/mcp). Model Context Protocol,
    [specification](https://modelcontextprotocol.io/specification).

[^mcp-extensions]: Model Context Protocol, [“Extensions
    Overview”](https://modelcontextprotocol.io/extensions/overview).

[^plugins]: Anthropic, [“Extend Claude
    Code”](https://code.claude.com/docs/en/features-overview) and [“Create
    plugins”](https://code.claude.com/docs/en/plugins).
