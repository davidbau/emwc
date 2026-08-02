# Source snapshots for the coding-agent chapter

Retrieved 2026-08-02. The directories below are source archives pinned to exact
commits, rather than live branch checkouts. Pinning matters because all three
projects are changing rapidly.

| Local directory | Upstream | Commit | License | Use in the analysis |
|---|---|---|---|---|
| `vendor/codex/` | <https://github.com/openai/codex> | [`2b5bdcf`](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b) | Apache-2.0 | Turn loop, step snapshots, tool routing, sandboxing, approvals, rollout persistence, compaction, subagents |
| `vendor/gemini-cli/` | <https://github.com/google-gemini/gemini-cli> | [`f47d6c6`](https://github.com/google-gemini/gemini-cli/tree/f47d6c6f7a1308d81f9f57acf7d279f0928c5249) | Apache-2.0 | Model stream, explicit tool scheduler, policy/confirmation state machine, context management, recording, loop detection |
| `vendor/opencode/` | <https://github.com/anomalyco/opencode> | [`1882c33`](https://github.com/anomalyco/opencode/tree/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8) | MIT | Readable end-to-end session loop, context assembly, tool wrapping, permission checks, persistence, compaction, subagents |
| `vendor/claw-code/` | <https://github.com/ultraworkers/claw-code> (formerly `instructkr/claw-code`) | Current checkout [`4ea31c1`](https://github.com/ultraworkers/claw-code/tree/4ea31c1bc91c4e9bcbd67d51c550c01e127e6d0d); historical Python commits `507c246`, `01bf54a` | See repository | Historical clean-room work prompted by the Claude Code source-map exposure; not used as architectural authority |

## Why three implementations

A single product teardown cannot tell us which parts are essential and which
are accidents of one codebase. Codex, Gemini CLI, and OpenCode use different
languages and different internal decompositions, yet converge on the same main
components. The chapter treats that convergence as evidence for a general
coding-agent architecture.

These projects are evidence about harnesses, not evidence that one model or
product is better than another. Their feature counts and file layouts are not
compared.

## Conceptual predecessors

- Shunyu Yao et al., [“ReAct: Synergizing Reasoning and Acting in Language
  Models”](https://arxiv.org/abs/2210.03629), ICLR 2023, interleaves model
  reasoning, actions, and observations from an external environment.
- Timo Schick et al., [“Toolformer: Language Models Can Teach Themselves to Use
  Tools”](https://arxiv.org/abs/2302.04761), NeurIPS 2023, studies how a model
  can learn when to issue API calls, supply arguments, and use returned results.

Neither paper is treated as a complete coding-agent architecture. The chapter
uses them to locate the model/tool loop within the intellectual tradition,
then uses production source to analyze persistence, permissions, compaction,
execution, and acceptance.

## Current product guides

Retrieved 2026-08-02. These documents support the concrete product examples in
the chapter. They are deliberately separate from the pinned source evidence:
commands, paths, modes, and limits are current behavior and will change faster
than the model/tool architecture.

The local [Gandalf request trace](gandalf-agent-run.md) records one disposable
Codex run and a forced server-side compaction, including the resulting rollout
shape and the distinction between active replacement history and persistent
workspace state.

### Claude Code

- Anthropic API [model
  overview](https://platform.claude.com/docs/en/about-claude/models/overview),
  [context-window
  guide](https://platform.claude.com/docs/en/build-with-claude/context-windows),
  and [prompt-caching
  guide](https://platform.claude.com/docs/en/build-with-claude/prompt-caching):
  current context limits, the growing-conversation model, prompt-prefix cache
  semantics, KV representations, and cache lifetimes.
- Anthropic API [tool-use
  overview](https://platform.claude.com/docs/en/agents-and-tools/tool-use/how-tool-use-works)
  and [tool-call handling
  guide](https://platform.claude.com/docs/en/agents-and-tools/tool-use/handle-tool-calls):
  the concrete `tool_use` and `tool_result` content-block protocol shown in
  the chapter.
- Claude Code [context-window
  walkthrough](https://code.claude.com/docs/en/context-window), [memory
  guide](https://code.claude.com/docs/en/memory), and [configuration
  debugger](https://code.claude.com/docs/en/debug-your-config): startup versus
  on-demand context, exact post-compaction reload behavior, and user-visible
  inspection commands.

- [How Claude Code works](https://code.claude.com/docs/en/how-claude-code-works):
  agentic loop, tools, sessions, checkpoints, context, and compaction.
- [Best practices](https://code.claude.com/docs/en/best-practices) and [common
  workflows](https://code.claude.com/docs/en/common-workflows): explore/plan/
  implement workflow, verification, context management, resuming, parallel
  sessions, and noninteractive use.
- [Memory](https://code.claude.com/docs/en/memory): instruction-file scopes,
  load order, auto-memory location, and the distinction between behavioral
  context and enforced configuration.
- [Permissions](https://code.claude.com/docs/en/permissions), [permission
  modes](https://code.claude.com/docs/en/permission-modes), and
  [checkpointing](https://code.claude.com/docs/en/checkpointing): authority,
  sandboxing, plan and bypass modes, automatic file snapshots, and rewind
  limits.
- [Worktrees](https://code.claude.com/docs/en/worktrees), [MCP](https://code.claude.com/docs/en/mcp),
  and [extension overview](https://code.claude.com/docs/en/features-overview):
  workspace isolation and the distinct roles of skills, subagents, hooks, MCP
  servers, and plugins.
- Model Context Protocol [core
  specification](https://modelcontextprotocol.io/specification) and [extensions
  overview](https://modelcontextprotocol.io/extensions/overview): host/client/
  server roles, tools/resources/prompts, and the narrower formal meaning of a
  negotiated optional protocol extension.
- [`anthropics/claude-code` Ralph Wiggum plugin](https://github.com/anthropics/claude-code/blob/main/plugins/ralph-wiggum/README.md):
  a concrete stop-hook implementation of repeated prompting with iteration and
  completion limits.

### Codex

- [Memories](https://learn.chatgpt.com/docs/customization/memories): local
  background extraction, storage, per-chat controls, and the distinction
  between generated memory and project instructions.
- [Prompting](https://learn.chatgpt.com/docs/prompting) and [long-running
  work](https://learn.chatgpt.com/docs/long-running-work): the distinction
  among an ordinary prompt, plan mode, and a persistent goal with outcome,
  constraints, and verification.
- [Slash commands](https://learn.chatgpt.com/docs/reference/slash-commands):
  current `/plan` and `/goal` lifecycle controls.
- [Agent approvals and
  security](https://learn.chatgpt.com/docs/agent-approvals-security): approval
  policy versus sandbox mode, current `--yolo` alias, and externally isolated
  full-access use.
- [Git worktrees](https://learn.chatgpt.com/docs/environments/git-worktrees):
  isolated checkouts for parallel chats.
- [Custom instructions with
  `AGENTS.md`](https://learn.chatgpt.com/docs/agent-configuration/agents-md):
  personal and project instruction discovery, precedence, and size limits.

These are good user guides because they describe the mechanisms and their
failure boundaries, not only the command syntax. The chapter uses product
terms as examples while teaching the more durable controller concepts.

## End-to-end control-flow anchors

### Codex

- [`compact_remote_request.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact_remote_request.rs),
  [`compact_remote.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact_remote.rs),
  and [`compact.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/compact.rs)
  show the server endpoint payload and install path, the local LLM-summary
  fallback, retained user-message budget, canonical-context re-injection, and
  replacement-history construction.
- [`tools/handlers/plan.rs`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/tools/handlers/plan.rs)
  shows that `update_plan` emits a UI event and returns `Plan updated`; the
  separate [`goal` extension](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/ext/goal)
  persists an objective, accounts for use, and exposes goal tools, while the
  [goal prompt templates](https://github.com/openai/codex/tree/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/prompts/templates/goals)
  make automatic continuation explicit.
- [`run_turn`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/session/turn.rs#L135)
  states the model/tool loop directly, captures a consistent `StepContext`,
  constructs the model-visible history, samples the model, records outputs,
  and loops when tool output or pending input requires another model step.
- [`run_sampling_request`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/session/turn.rs#L1306)
  builds the prompt from history and model-visible tool specifications, then
  handles the streamed response and launches tool futures.
- [`ToolRouter`](https://github.com/openai/codex/blob/2b5bdcf67547860f2e5c5a605009a70026796b2b/codex-rs/core/src/tools/router.rs#L68)
  separates tool descriptions visible to the model from registered runtimes,
  parses calls, and dispatches them with the captured step context.
- Context, compaction, persistence, and delegation are respectively under
  `codex-rs/core/src/context*`, `compact*.rs`, `codex-rs/rollout`, and
  `codex-rs/core/src/agent`.

### Gemini CLI

- [`LegacyAgentSession`](https://github.com/google-gemini/gemini-cli/blob/f47d6c6f7a1308d81f9f57acf7d279f0928c5249/packages/core/src/agent/legacy-agent-session.ts#L180)
  shows the complete outer loop particularly clearly: stream one model step,
  collect tool requests, schedule them, convert their results into model input,
  and repeat until there are no calls or a stop condition fires.
- [`Turn`](https://github.com/google-gemini/gemini-cli/blob/f47d6c6f7a1308d81f9f57acf7d279f0928c5249/packages/core/src/core/turn.ts#L255)
  translates provider stream chunks into text, reasoning, tool-request, finish,
  and error events.
- [`Scheduler`](https://github.com/google-gemini/gemini-cli/blob/f47d6c6f7a1308d81f9f57acf7d279f0928c5249/packages/core/src/scheduler/scheduler.ts#L116)
  validates calls, applies hooks and policy, obtains confirmation, schedules
  safe parallel work, executes tools, and returns structured observations.
- Context management, recording, and loop detection live under
  `packages/core/src/context`, `services/chatRecordingService.ts`, and
  `services/loopDetectionService.ts`.

### OpenCode

- [`SessionPrompt.run`](https://github.com/anomalyco/opencode/blob/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8/packages/opencode/src/session/prompt.ts#L1080)
  is an explicit `while (true)` loop that loads visible history, handles queued
  subtask or compaction work, resolves the agent and model, constructs tool and
  system context, streams one model step, and decides whether to stop, compact,
  or continue.
- [`SessionProcessor`](https://github.com/anomalyco/opencode/blob/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8/packages/opencode/src/session/processor.ts#L627)
  turns provider-independent stream events into durable message parts and the
  loop result `stop`, `compact`, or `continue`.
- [`SessionTools.resolve`](https://github.com/anomalyco/opencode/blob/1882c33827cf0ce5c948b69ab5a87ed8f6790cf8/packages/opencode/src/session/tools.ts#L45)
  wraps registered and MCP tools with permission checks, hooks, truncation,
  progress updates, and durable completion records.
- The LLM adapter, permission service, compaction service, and subagent tool are
  in `session/llm.ts`, `permission/`, `session/compaction.ts`, and
  `tool/task.ts`.

## Stable findings

The three implementations independently support these claims:

1. A coding agent is a stateful harness around a mostly stateless model call.
2. A human turn usually contains several model steps separated by tool calls.
3. The model does not inspect a repository directly. A context assembler sends
   selected instructions, history, observations, and tool schemas.
4. The model proposes actions. A deterministic tool path validates,
   authorizes, executes, observes, truncates, records, and reports them.
5. Conversation memory is external state: transcripts, instruction files,
   summaries, and selected workspace facts.
6. Context pressure is an architectural concern, so mature agents compact,
   prune, mask, or otherwise curate history.
7. Permissions, sandboxing, cancellation, retry, loop detection, and budgets
   are part of the agent, not incidental UI features.
8. A subagent is usually another instance of the same loop with a deliberately
   restricted context, task, tools, and authority.
9. Internal instructions to inspect and test improve behavior, but they do not
   constitute independent acceptance evidence.
