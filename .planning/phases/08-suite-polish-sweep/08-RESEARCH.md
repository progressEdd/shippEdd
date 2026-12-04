# Phase 08-suite-polish-sweep Research

**Researched:** 2026-12-03 — background run (dispatch prompt named no run id; phase 08's research step)

## Question

The four open factual questions from grilling (todos 20 + 21):

1. Per-harness headless invocation contracts: exact headless shapes for `claude -p`, `codex exec`, and omp — which read the prompt from stdin, which take it as an argument, what flags matter (output format, non-interactive guarantees), and what remains unverified
2. pi `--print` log shape: what a finished `pi --print < prompt-file > log 2>&1` run's output actually contains — tool-call lines, final message, footer stats (turns, tokens, cache, cost, ctx, model) — from real logs if any exist, else pi's own docs
3. Readout parsing per harness: what a subagent-style live readout (task line, rolling tool-call log, turns/tokens/ctx/$/model footer) can extract from each harness's headless output, mapping each onto pi's display shape
4. Config plumbing: how `.planning/config.json` is read today by the suite's scripts, where a new `harness` key would be resolved, and what the fail-loud conventions require

## Findings

### Q1 — Per-harness headless invocation contracts

**pi — fully verified (installed: `@earendil-works/pi-coding-agent` 1.8.0, bun global; docs at `~/.local/share/bun/install/global/node_modules/@earendil-works/pi-coding-agent/docs/`)**

- `-p` / `--print`: "Run the supplied prompts, write the final assistant text to stdout, then exit" (`docs/cli.md`, Invocation and output table).
- Prompt delivery is three-way: positional messages, `@path` file includes, and **piped stdin** — "Piped stdin | Prepend its contents to the first prompt" (`docs/cli.md`). `dispatch.sh`'s `< "$prompt"` redirect (`.agents/skills/shippEdd/scripts/dispatch.sh:79,81`) feeds the whole prompt file as the first prompt. `--` stops option parsing when a prompt begins with `-`.
- Non-interactive guarantee: `--print` selects the one-shot interface explicitly; print mode is also selected automatically when either stdin or stdout is redirected and no mode flag is given (`docs/cli-integration.md`, "Print to stdout"). The detached `nohup` run is therefore non-interactive by construction.
- Output-format flags that matter: `--mode text|json|rpc`. `--mode json` = "Run the supplied prompts, write JSONL events to stdout, then exit" — the structured alternative to text-only print. In JSON mode stdout is reserved for JSONL; diagnostics go to stderr (`docs/cli.md`, `docs/cli-integration.md`, `docs/json.md`).
- Exit status: error or `aborted` stop reason → nonzero exit; a `length`-truncated response still prints partial text to stdout plus a warning to stderr and exits nonzero (`docs/cli-integration.md`).
- Model selection: `--model <pattern>` (with optional `--provider`, `--thinking`) — the flag `dispatch.sh` already threads (`dispatch.sh:60`).

**claude — CLI not installed on this machine; only banked facts + hypotheses**

- No `claude` binary exists here: checked `~/.local/share/bun/install/global/node_modules/.bin/` (has `pi`, no claude), `~/.npm-global/lib/node_modules/` (only `@mariozechner/pi-coding-agent`), `~/.local/bin/`, and `$HOME` (no `~/.claude`). The `@anthropic-ai/claude-agent-sdk`, `sdk`, `vertex-sdk` packages present in the bun global node_modules are the programmatic Agent SDK, not the Claude Code CLI — their README contains no CLI invocation facts (checked).
- Banked (provenance: `.planning/todos/pending/21-harness-headless-dispatch.md`, Research bullet, captured 2026-12-02): `claude -p` **reads the prompt on stdin**.
- Training-data hypotheses — UNVERIFIED, to check with `claude --help` on a machine that has the CLI: `-p`/`--print` takes the prompt as an argument or reads piped stdin; `--output-format text|json|stream-json` selects output shape (stream-json = JSONL events); `--verbose` may be required for stream-json; `--dangerously-skip-permissions` for unattended tool execution; `--model`; `--max-turns`.

**codex — CLI not installed; only banked facts + hypotheses**

- No `~/.codex` and no codex binary anywhere checked (same paths as above).
- Banked (todo 21): `codex exec` is the headless subcommand; "prompt-as-arg in some versions — unverified".
- Training-data hypotheses — UNVERIFIED, check with `codex exec --help`: prompt as positional argument; some versions accept `-` to read the prompt from stdin; `--json` emits JSONL events; `-m`/`--model` for model selection; sandbox/full-auto flags for unattended execution.

**omp — not found on this machine at all**

- Not in any bin dir checked, not a pi package (`~/.pi/agent/npm/package.json` holds only the empty `pi-extensions` private stub; its node_modules has no omp). No mention anywhere in the repo beyond todo 21 itself.
- Banked (todo 21): "omp = Oh My Pi, pi-lineage, most likely to align"; headless mode unverified. Nothing on-disk advances this — the omp row stays fully open.

**What remains unverified** (explicit list): every claude/codex/omp detail beyond the two banked notes above — exact flag names, whether stdin vs argument is authoritative, output-format options, permission modes for unattended runs, exit-code contracts, and their event-stream schemas. None of it can be verified on this machine (CLIs absent); verification needs the CLIs installed plus `--help` and one live headless run each.

### Q2 — pi `--print` log shape

**No real logs exist to inspect.** The runs home `${TMPDIR:-/tmp}/shippEdd` holds only empty phase directories (a full `find` over `/tmp/shippEdd` returns zero files — every `03-…` through `07-…` dir and per-plan subdir is empty, tmp having been cleaned; same finding as todo 20's capture). No `*.log` exists anywhere in the repo either (`find **/*.log` → no matches).

From pi 1.8.0's docs (`docs/cli-integration.md`, "Print to stdout"), the authoritative answer for a finished `pi --print < prompt-file > log 2>&1`:

- **The log contains the final assistant text only.** "Print mode runs the supplied prompts, writes the final assistant text to stdout, and exits… Intermediate events are not exposed."
- **No tool-call lines and no footer stats.** Turns/tokens/cache/$/ctx/model are terminal-UI renderings; print mode emits none of them. There is no "log tail shape" beyond the final message.
- **stderr lands in the log too** (the `2>&1` redirect): print mode "writes errors to stderr"; a `length`-truncated response adds a warning there as well.
- **Exit-status semantics** ride on the run's return code, not the log: error/`aborted` → nonzero; `length` → partial text + stderr warning + nonzero (`docs/cli-integration.md`).
- The final message ends with the persona sentinel line by contract — e.g. `## RESEARCH COMPLETE` (researcher persona, `.pi/agents/researcher.md:54-58`), `## EXECUTION COMPLETE` (executor, `.pi/agents/executor.md:51-55`) — so a print log's last line is a parseable completion signal.
- Side fact: every dispatched print run is also persisted as a session JSONL at `~/.pi/agent/sessions/--<cwd-path>--/<timestamp>_<session-id>.jsonl` (`docs/sessions.md`, `docs/session-format.md`; shippEdd's session dir exists and is populated — dispatched runs `cd "$root"` first, `dispatch.sh:79`, so they group under the repo's path). Session files record the full event tree (assistant messages with `usage`/`model`/`stopReason`, tool results) — but nothing keys a runs-dir run id to its session file, so a readout cannot reliably locate the right one today.

**Consequence for todo 20:** the current `<id>.log` cannot support the subagent-style readout — the log has no tool calls and no stats. The readout needs a different collection mode (Q3) or a different log format.

### Q3 — Readout parsing per harness

The target shape is settled (CONTEXT decision 8): task line, rolling tool-call log, footer `turns/tokens/ctx/$/model` — pi's display. The concrete reference implementation exists on this machine: pi's own subagent extension, `~/.pi/agent/extensions/subagent/` (the very display todo 20's note captured). Verified from `~/.pi/agent/extensions/subagent/index.ts`:

- **Spawn shape**: `pi --mode json -p --no-session`, plus `--model`, `--thinking`, `--tools`, `--append-system-prompt <file>` as needed; the task text is passed as a trailing prompt **argument**, stdio `["ignore","pipe","pipe"]` (stdin ignored). The display's entire data source is the JSONL event stream on stdout, parsed line-by-line as it arrives.
- **Footer recipe (exact, from `formatUsageStats`/`runSingleAgent`)**: on each assistant `message_end` event — `turns++`; sum `usage.input`, `usage.output`, `usage.cacheRead`, `usage.cacheWrite`; `cost += usage.cost.total`; **`ctx` = the latest assistant message's `usage.totalTokens` (assigned, not summed)**; `model` = the first assistant message's `model` field. Rendered shape: `N turns ↑<in> ↓<out> R<cacheRead> [W<cacheWrite>] $<cost.toFixed(4)> ctx:<ctx> <model>` — matching todo 20's reference footer `80 turns ↑273k ↓162k R9.5M $3.5577 ctx:264k zai/glm-5.3`. The `Usage`/`AssistantMessage` field definitions it relies on are documented in pi's `docs/message-types.md` (`input`/`output`/`cacheRead`/`cacheWrite`/`totalTokens`/`cost{…total}`; `model`, `usage`, `stopReason`, `errorMessage`).
- **Tool-call log recipe**: assistant `message_end` messages' content `toolCall` blocks (name + arguments) rendered as `→ bash $ <cmd>`, `→ read <path>:<off>-<lim>`, `→ grep /<pat>/ in <path>`, `→ write <path> (N lines)`, etc. (`formatToolCall`). The extension reads completed messages, not deltas — so a readout that polls a JSONL log per completed line gets the same rolling effect without delta assembly.
- **Wrinkle**: `docs/json.md` names the tool events `tool_execution_start/update/end`, while the installed extension also listens for `tool_result_end` — event names are version-sensitive; verify against the installed pi (1.8.0) at implementation time before hard-coding either.

Mapping each harness onto that shape:

- **pi — fully achievable, with one spawn change**: dispatch would spawn `pi --mode json` (one-shot semantics identical to `--print` when prompts are supplied; piped-stdin prompt delivery works the same, `docs/cli.md`) instead of `pi --print`, making `<id>.log` a parseable JSONL event stream. Task line: available harness-neutrally already — the prompt file persists next to the log (`define/SKILL.md` composes `$home/<NN>-<slug>/<id>.prompt.md`; `implement/scripts/dispatch-plan.sh` composes `$run_dir/$id.prompt.md`), so the readout can lift the task text from it regardless of harness. Tool-call log and all footer stats: per the recipes above. The `ctx` stat is pi-specific semantics (last message's totalTokens as a context approximation).
- **claude — split by output format (unverified)**: with text `-p` output, the log yields only the final message + sentinel — task line (prompt file) and completion are parseable, but no rolling tool log and no footer stats. A stream-json output format (flag name unverified) would make the log event-based; mapping its events onto the pi footer needs claude's schema (model/session in init events, usage in assistant events) — all unverified (Q1).
- **codex — same split (unverified)**: plain `codex exec` output gives the final message only; a `--json` event mode (unverified) would be the parseable path, with the same schema-mapping unknown.
- **omp — unknown entirely**; pi-lineage alignment is a hypothesis only.
- **Universal floor** (what every harness guarantees today, no flag knowledge needed): the task line (from the persisted `<id>.prompt.md`), the final message with its sentinel line (all three CLIs print the final message in text mode), and marker/PID liveness (what `dispatch.sh --status` reports now, `dispatch.sh:29-47`). The rolling tool-call log and the footer stats are guaranteed only for pi (via JSON mode) and conditional on each other harness's event-stream flags actually existing.

### Q4 — Config plumbing

- **dispatch.sh reads no config directly today.** It resolves the runs home and the display law by shelling out to runs-dir.sh: `default_dir="$("$here/runs-dir.sh" home)"` (`dispatch.sh:25`) and `disp_path` querying `runs-dir.sh display` (`dispatch.sh:17-20`). `watch-run.sh` likewise touches config only through `runs-dir.sh home`.
- **The flat-key readers live in two places:**
  - `runs-dir.sh` — the suite's config resolver. `runs_cfg()` greps `"<key>": "<value>"` anywhere in `<state>/config.json` and takes the first match (`runs-dir.sh:27-31`); `runs_flag()` greps `"<key>": true` (`:32-34`); `disposition_cfg()` (`:35-39`) and `archive_cadence_cfg()` (`:40-43`) are the same grep for top-level keys. Its header declares the contract: "One config source — <state>/config.json's 'runs' section + the sibling 'disposition' and 'archive_cadence' keys", one line printed per query (`home|mode|worktree-base|display|disposition|archive-cadence`, `:87-96`).
  - `gh-mirror.sh` — `jstr()` (`gh-mirror.sh:72-76`) and `mirror_on()` (`:77`), explicitly "Flat-key bash reader (runs-dir.sh precedent)". The documented, accepted limitation (both scripts' comments): keys match anywhere in the file, so a same-named key in a second object could shadow it.
- **Live config shape** (`.planning/config.json`): top-level `disposition`; nested `workflow` and `github` sections; no `runs` section, no `harness` key. A new top-level flat `"harness": "<value>"` is greppable by exactly the reader shape `disposition` already uses.
- **Where a `harness` key would resolve** — two repo-pattern-conformant options for the planner: (a) a new one-line query in `runs-dir.sh` (e.g. `runs-dir.sh harness`), which `dispatch.sh`, `dispatch-plan.sh`, and the future readout can all call — this is how `disposition` and `archive-cadence` already flow, and `dispatch-plan.sh` already calls runs-dir.sh for home/mode/worktree-base; or (b) a local `jstr`-style reader inside `dispatch.sh` (the gh-mirror.sh precedent). Note the natural funnel: `implement/scripts/dispatch-plan.sh` delegates the actual spawn to the shared `dispatch.sh` (`"$shared/dispatch.sh" "$id" "$prompt" …`), so harness resolution in dispatch.sh alone covers define/review/research AND implement's executors — one spawn point, as DISP-01 intended.
- **Harness-name spellings to align**: wire-agents.sh tokens are `pi | opencode | hermes | cursor | codex | claude | gemini | github-copilot` (alias `copilot`) plus `custom` (`bootstrap/scripts/wire-agents.sh` usage block and case statement, `:64-88`; unknown value → `error: unknown harness '$HARNESS'`, exit 2, `:82`). Bootstrap step 3b asks the same list every run (REQ-01 order: pi, opencode, hermes, cursor, codex, claude, gemini, github copilot, custom — `.planning/REQUIREMENTS.md:9`). A config `harness` key should carry these same tokens; note that `custom` and `hermes` have no headless verb dispatch could map (`custom` is a directory, hermes has no agents dir) — a coverage decision for the planner, not settled here.
- **Fail-loud conventions the key must obey:**
  - Absent key = documented default — "One law covers every key: absent = its documented default" (`bootstrap/README.md:40`); runs-dir.sh's "absent-means-default law" (header comment). Absent `harness` ⇒ `pi`, today's behavior.
  - Present-but-unparseable config = LOUD, never silent: `gh-mirror.sh`'s `cfg_sane`/`cfg_guard` law (`gh-mirror.sh:62-70`) — an unreadable/non-JSON config gets a named receipt, never a silent default ("a silent mirror=off is banned"). Wrinkle to know: `runs-dir.sh` has NO such guard — on a malformed config.json its greps silently yield all defaults today. A harness key read via a new runs-dir query inherits that silence unless the planner adds a guard there.
  - Unknown value = visible error + nonzero exit, per the wire-agents.sh precedent (`:82`, exit 2) and dispatch.sh's own style (`set -euo pipefail`; unknown option → exit 1; marker present → `refused:`; missing prompt → named error) — an unknown harness must never silently fall back to pi.
  - The `SHIPPEDD_EXECUTOR_CMD` env hook stays for auto-selftest (CONTEXT decision 7; injected by `scripts/auto-selftest.sh:107-108,239-240,298-299`). Today the env hook wholly replaces the executor command and `--model` is ignored in that branch (`dispatch.sh:72-81`); env-vs-config precedence when both are set is a plan-time decision.
  - Per-harness model flags: `dispatch.sh` currently threads `--model` to pi only; claude/codex model-flag spellings are part of Q1's unverified set.

## Recommendation

Treat pi as the only fully verified harness and build the readout's collection mode on pi's JSON event stream rather than the print log: spawn pi with `--mode json` (one-shot semantics and stdin-prompt delivery unchanged), then render the universal readout exactly per the subagent extension's recipe — assistant `message_end` events for turns/tokens/cache/$/model/ctx, their `toolCall` blocks for the rolling log, the persisted `<id>.prompt.md` for the task line — so todo 20 and todo 21 land as one mechanism. For claude/codex/omp, gate the plan on a live verification step (install or point at a machine with each CLI; capture `--help` and one headless run) and design the readout with the universal floor (task line + final message/sentinel + liveness) as the guaranteed contract, upgrading per harness only where its event-stream mode is proven; and resolve the `harness` key through a new runs-dir.sh query with the absent=pi default, an unknown-value hard error in wire-agents' style, and gh-mirror's loud-on-broken-config law.

## Risks / unknowns

- **claude/codex/omp headless contracts remain unverified** — none of the three CLIs exists on this machine (checked bin dirs, config dirs, npm/bun globals, pi packages). Everything beyond todo 21's two banked notes (claude `-p` reads stdin; `codex exec` is the subcommand) is training-data hypothesis. Any plan asserting their flag names, output formats, or event schemas needs a live verification leg or must degrade to the universal floor.
- **Event-name drift in pi**: the docs' `tool_execution_end` vs the installed subagent extension's `tool_result_end` — confirm the installed pi 1.8.0's actual event names before the readout parses them; also confirm `message_end` remains the authoritative per-message source (`docs/json.md`).
- **`ctx` stat semantics**: pi's footer ctx = the latest assistant message's `usage.totalTokens` — an approximation, not a true context window measure; other harnesses may expose nothing comparable (unverified), so the universal footer may need a documented degradation for ctx.
- **Switching pi's spawn to `--mode json` changes the log's content** (JSONL instead of final-text): harmless to the marker/PID contract (markers flip from inside the run via bash, per the personas' completion contracts) and to watch-run.sh (it reads markers/artifacts, never parses logs — `watch-run.sh` oracle logic), but any human tailing `<id>.log` or selftest asserting on log text sees a different format; auto-selftest's scripted executors via `SHIPPEDD_EXECUTOR_CMD` are unaffected (they bypass pi entirely).
- **runs-dir.sh has no malformed-config guard** — a corrupted config.json silently behaves as all-defaults in every runs-dir query today; if the harness key lands there, a broken config would silently redispatch as pi. The gh-mirror law (loud on unparseable) exists only in gh-mirror.sh; reconciling the two is a plan decision.
- **Session-file route exists but is unkeyed** — dispatched runs persist full session JSONL under `~/.pi/agent/sessions/--<cwd>--/`, but nothing links run id → session file, so it is not a reliable readout source without new machinery (out of scope per the marker/log contract staying unchanged).
- **`custom`/`hermes` harness values have no headless verb** to map in dispatch — the config key's domain and its fallback behavior for those two tokens is an open design point for the planner.
- **env-hook precedence**: with both `harness` config and `SHIPPEDD_EXECUTOR_CMD` set, which wins is undecided today (env wholly replaces the executor branch as of `dispatch.sh:72-81`); selftest determinism argues env-wins, but that is the planner's/user's call.
