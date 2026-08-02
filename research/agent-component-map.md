# Coding-agent component map

This is the architectural analysis behind
[`text/chapters/00-what-is-an-llm-agent.md`](../text/chapters/00-what-is-an-llm-agent.md).
It compares three implementations to identify stable component boundaries,
not to rank products.

| Responsibility | Codex | Gemini CLI | OpenCode | Stable abstraction |
|---|---|---|---|---|
| Accept a human request and own its lifecycle | `session/handlers.rs`, `tasks/regular.rs` | CLI/UI stream owners and `AgentSession` | `session/prompt.ts` | Session controller |
| Repeat model calls until completion | `session/turn.rs::run_turn` | `agent/legacy-agent-session.ts` plus `GeminiClient` | `SessionPrompt.run` | Agent loop |
| Freeze the facts used by one model step | `StepContext` captures context, tools, MCP bindings, environment, and policy together | `processTurn` selects managed history, model, tools, IDE context, and request | Each loop iteration resolves history, agent, model, tools, system context, and model messages | Step snapshot / context assembler |
| Call and stream a model | `ModelClientSession` and response events | `GeminiChat.sendMessageStream`, translated by `Turn` | `LLM.stream`, normalized to provider-independent events | Model adapter and stream processor |
| Describe and locate tools | `spec_plan` and `ToolRouter` | tool registry and generated function declarations | `ToolRegistry` and `SessionTools.resolve` | Tool catalog |
| Turn a proposed call into an effect | `ToolCallRuntime`, `ToolRouter`, registered runtimes | `Scheduler` and `ToolExecutor` | wrapped AI-SDK tools in `session/tools.ts` | Tool gateway |
| Limit authority | approval modules, permission profile, sandbox policy, network policy | policy engine, hooks, confirmation bus, approval modes, sandbox manager | merged permission rules, `ask`, hooks, per-tool implementations | Policy, approval, sandbox |
| Record what happened | conversation history plus rollout recorder/JSONL/state database | chat history plus `ChatRecordingService` | session messages and parts in the database | Durable transcript |
| Fit a long session into a finite context | pre-turn and mid-turn compaction, token-budget reminders | context manager, masking, history provider, chat compression | tool-output pruning, turn-tail preservation, compaction agent | Context-budget manager |
| Recover from imperfect infrastructure | stream retry, cancellation, pending-input queue, rollover | retry, fallback, invalid-stream handling, loop detection, cancellation | retry policy, cleanup, overflow handling, doom-loop detection | Recovery and stop policy |
| Extend behavior | tools, MCP, apps, plugins, skills, hooks | tools, MCP, extensions, skills, hooks, agents | tools, MCP, plugins, skills, hooks | Extension surface |
| Delegate work | agent registry/control and collaboration tools | local/remote subagent protocols and agent scheduler | task tool and child sessions | Bounded nested agent loop |

## The two chokepoints

The most useful abstraction is not “model plus tools.” It is two mediated
boundaries around the model.

### Knowledge boundary

The context assembler determines what the model can know during one step. It
selects and serializes instructions, transcript fragments, workspace facts,
tool descriptions, and observations. The repository is not ambient model
memory. Neither is the terminal, the current time, a prior session, or a hidden
test result. Each becomes visible only through this boundary.

Codex makes consistency at this boundary unusually explicit: it captures one
`StepContext` so the context, advertised tools, and subsequent tool dispatch
refer to the same request state. Gemini CLI late-binds managed history and IDE
context before a request. OpenCode constructs its system array and model
messages inside each loop iteration. The implementations differ; the need for
a coherent step snapshot does not.

### Action boundary

The tool gateway determines what the model can change. The model emits a name
and arguments. Deterministic software validates the shape, resolves the tool,
applies policy and hooks, obtains approval if required, chooses an execution
environment, runs the operation, captures the observation, and records it.

Gemini CLI exposes this most visibly as a scheduler state machine. Codex
separates model-visible tool specifications from registered runtimes in its
router. OpenCode creates tool wrappers that close over the session processor,
permissions, hooks, and durable tool-call record. Again, the implementation
choice varies while the boundary remains.

## Where the systems differ

### Who owns the outer loop

Codex and OpenCode keep the loop in their core session logic. Gemini CLI has
historically split responsibility: `GeminiClient` streams a model turn, while a
session or UI/headless driver collects pending calls, asks `Scheduler` to run
them, and reinjects the results. This difference is useful evidence that an
agent is an interaction protocol, not a particular class or process.

### How tools run concurrently

All three can execute independent calls concurrently, but they encode safety
differently. Codex asks its tool registry whether a call supports parallel
execution. Gemini CLI schedules parallelizable waves and lets a call request
sequential behavior. OpenCode delegates much of tool dispatch to its LLM
runtime adapter while recording lifecycle events in its own processor. A book
diagram should show possible fan-out without teaching one concurrency policy as
universal.

### How context is reduced

Context management is not one algorithm. The sources contain pruning, output
truncation, masking, selected-history rendering, summaries, local and remote
compaction, token estimation, and full-window rollover. These mechanisms make
different tradeoffs between fidelity, cost, prompt-cache behavior, and latency.
The stable lesson is that context is a managed, lossy resource.

### Where safety is enforced

All three combine prompt-level behavioral guidance with deterministic checks,
but their policy languages and sandbox boundaries differ. This supports a
clean conceptual separation:

- instructions influence what action the model proposes;
- policy decides whether the harness authorizes the proposal;
- sandboxing limits what an authorized execution can actually affect.

Collapsing those three layers into “the agent is safe” hides the property a
user needs to inspect.

## What is not inside the universal loop

No internal “please verify your work” instruction creates an independent
acceptance gate. The model chooses actions inside the same context in which it
produced the change. It can select an inadequate test, misunderstand output,
or optimize the visible check.

An engineering system therefore needs a second loop outside the agent:

```text
agent produces candidate artifact
    → fixed evaluator checks candidate
        → accept, reject, or return evidence for another attempt
```

The evaluator may invoke tools that also exist inside the agent, but its
required checks, configuration, and pass condition are not under the producing
agent's discretion. This is the bridge from agent architecture to the book's
main thesis about reproducibility.
