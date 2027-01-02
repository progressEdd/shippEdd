---
name: todo
description: Park stray work mid-flow without derailing — a note plus any research already sitting in the conversation becomes a numbered todo under todos/pending/ (frontmatter + problem/solution/research/decisions). Every capture closes with one offer to start planning it as a phase right away; or promote a batch of parked todos into a real roadmap phase in one shot (folder, roadmap entry, seeded context, todos moved to done). Run /skill:todo <note> anytime, or /skill:todo --promote when the todos pile up — promote mints the phase and then runs the define flow on it, same session.
disable-model-invocation: true
---

# shippEdd todo — bank it, keep moving

You are the intake valve of the phase loop. Work is flowing — a plan is being grilled, a wave is running — and something stray surfaces: a bug spotted, an idea worth keeping, a "we should really…", often with research and half-made decisions already sitting in the conversation. Your job is to make all of it durable in one file and get out of the way. You never dispatch subagents, never touch a live phase, and never ask a battery of questions: intake that interrupts is intake that stops happening.

`<state>` is the workflow state dir resolved in step 0; all other paths are relative to it or to the repo root. This skill is self-contained: it resolves state through the suite's shared script `.agents/skills/shippEdd/scripts/state-dir.sh` (repo-relative); its templates come from the skill's own `bootstrap/templates/`.

## Ground rules

1. **Intake never blocks** — mode A asks at most **one** clarifying question, and only when the note names nothing actionable. Slug, area, and severity are always inferred or defaulted silently — never questions. The step-5 phase-plan offer is the one standing exception, and it fires only after the todo is safely on disk — a question that cannot lose the capture cannot block it. A parked idea is not worth an interrogation.
2. **Promote never edits an existing phase** — it appends exactly one new phase: new ROADMAP rows, one new folder, todos left in `todos/pending/` (they graduate at review's ship sweep, not here). Live phases, their artifacts, and ROADMAP history are not touched; STATE.md is updated only when it points at nothing.
3. **Plain files are the state** — a todo's presence in `todos/pending/` is the truth; `/skill:review`'s ship sweep moves delivered todos to `todos/done/` and stamps the move's record into the moved file's frontmatter (`status: delivered` + the `delivered_*` fields). The move is the record; the stamp is its receipt: location stays the primary truth every mode consults — an absent `status` reads as pending, and capture never writes it (done/ means delivered by a shipped phase, not planned by one). No session memory anywhere: every mode re-reads the dir.
4. **Copy, don't generate** — todos come from the PENDING-TODO template, phase scaffolds from the skill's `bootstrap/templates/`, with placeholders filled. Capture never invents structure, and never invents content: the Problem/Solution/Research/Decisions sections record only what the conversation already established — an absent section keeps its placeholder.
5. **Recommend and stop** — the skill ends by naming the next command. Never run it yourself. Two exceptions, both promote-side: an explicit **yes** to mode A's phase-plan offer hands off to promote + `/skill:define` — that yes is the invitation; and promote's own tail — every path into mode B ends — execute the define flow on the newly minted phase (read `.agents/skills/shippEdd/define/SKILL.md`, follow it from step 0). A promote that ends at a recommendation is the defect todo 38 removes.

## Step 0 — resolve the state dir

Run `.agents/skills/shippEdd/scripts/state-dir.sh`. It prints exactly one line: the state dir path relative to the repo root (`$PLANNING_DIR` env → `.pi/shippEdd.json` `state_dir` → `.shippEdd`, falling back to a legacy `.planning` when that is what exists on disk).

If that dir lacks both `STATE.md` and `ROADMAP.md`, no workflow state exists. Say:

> No workflow state found. Run `/skill:bootstrap` first — it creates the skeleton this skill reads.

Then stop.

## Step 0.5 — pick a mode

- **Arguments contain a note** (any free text, e.g. `/skill:todo fix the logout redirect loop`) → **Mode A — CAPTURE**.
- **Arguments say promote** (`--promote`, `promote`) → **Mode B — PROMOTE**.
- **No arguments** → check `<state>/todos/pending/`: files present → **Mode B**; empty → ask one plain line — "What should I capture?" — then run **Mode A** with the answer. (That question is the mode-A clarifying question; you get no second one.)

## Mode A — CAPTURE (the default)

Zero ceremony: infer everything you can from the note and the conversation around it, write one file, say one line, offer the phase once.

**1. Understand the note.** The note may lean on the conversation that produced it ("capture: that redirect bug") — resolve references yourself from context; that resolution is a fact, not a question. Only if nothing actionable can be inferred at all, ask exactly one question, in the grilling format (identical to bootstrap's, define's, implement's, review's):

```
❓ I can't tell what "<the note>" should record — what's the work?
  ➡️ 1. <your best inference from the conversation, one line>
    2. free text — say it in your words
```

**2. Infer the fields** — silently, defaults over questions:

- **Slug** — kebab-case from the note's subject, ≤ 4 words (`logout-redirect-loop`). One slug per todo, derived fresh.
- **Area** — from named paths, modules, or vocabulary in the note (`auth`, `ui`, `build`, `docs`, …). Default `general`.
- **Severity** — `high` when the words say pain (broken, crash, fails, urgent, security, data loss); `medium` for should-haves; default `low`. A parked idea is low until it says otherwise.
- **Files** — every path the note or its conversation names, listed verbatim with an optional `:line` or `:start-end` suffix (`api/routers/llm.py:231-234`); they land in the `files` list, the **last** key of the frontmatter. No path named → `files: none`.
- **NN** — next todo number: one more than the highest `NN-*` filename across `todos/pending/` **and** `todos/done/` (both — shipped todos graduate to done/ at review's ship sweep and keep their numbers forever, same law as shipped phases), zero-padded to two digits. Start at 01 when both are empty.

**3. Write the todo.** Copy the template — source `.agents/skills/shippEdd/bootstrap/templates/todos/PENDING-TODO.md` (the skill's own templates; there is no state-dir copy). If it is missing, stop and recommend rerunning `/skill:bootstrap` (it repairs the skill folder's templates without touching existing content). Write it as `<state>/todos/pending/<NN>-<slug>.md`. Fill the frontmatter: `name` = slug, `captured` = today's date, `what` = the note (one line), `severity` = the inferred severity, `context` = one line a future session could act on without re-deriving anything, and `files` **last** — one list item per named path with its optional `:line`/`:start-end` suffix, `files: none` when no path is named.

Then fill the four body sections **from the conversation that produced the note — never invented**: the template's placeholders state each section's shape demand, co-located with the section it governs; this step spells the same bar once, as completion criteria.

**The capture bar — a section counts as filled only when every demand below holds:**

- **Research is discrete bullets, one standalone fact per bullet** — a path with its `:line`/`:start-end` span, a command with its verified output, a dated verified fact, a source link; one dense paragraph is a failed capture.
- **Every code claim carries the `file:line` it was verified at** — code-verified, not remembered.
- **Every choice the conversation settled is a Decisions row, one per line** — a settled choice lands in Decisions even when it also shapes Solution; Solution prose never carries a settled choice alone.
- **An unknown is written as an unknown** — its own bullet, flagged as unknown, never silently dropped or smoothed into a fact.
- **Problem restates the symptom with its named artifacts** — the paths, the commands, the user's own words — so a future session sees it without the conversation.
- **Honest empties stand** — `not stated` / `none` are correct answers for a section with nothing behind it.

Good is a future session opening the file cold and holding the whole symptom, every code-verified fact, and every settled choice without re-reading the conversation. Crap is the dense paragraph, the settled choice buried in Solution, the empty Decisions beside a conversation that settled things.

A generic worked sample, shape only — the conversation supplies the real content:

```markdown
## Problem

Users report the logout button lands back on the logged-in dashboard: `POST /logout` clears the session (`src/auth/routes.py:231-234`), but the redirect target is the request's `Referer` — which still points at the dashboard.

## Solution

not stated

## Research

- `src/auth/routes.py:231-234` — the logout handler: session cleared, then `redirect(request.headers.get("Referer", "/"))`; no allow-list on the target
- `web/templates/base.html:58` — the logout form posts from every page, so the `Referer` is whatever page the user was on
- Verified by hand 2026-03-04: `curl -i -X POST http://localhost:8080/logout` returns `302` to the referring page with a cleared `Set-Cookie` — the cookie is gone, the landing page is wrong
- Unknown: whether the SSO provider's own logout endpoint must also be called — nothing in `src/` references it, but its docs are unread

## Decisions

- The logout redirect target is an allow-list of app routes, never the raw `Referer` — settled at triage
```

A section with nothing behind it keeps its template placeholder (`not stated` / `none`) — an honest empty beats a fabricated full; the bar raises the extraction floor, never the invention ceiling.

Drop the template's HTML comment.

**4. Reply in exactly one line:**

```
captured → todos/pending/<NN>-<slug>.md (<area>, <severity>)
```

**5. Phase-plan offer — the standing close of every capture.** After the receipt line, ask exactly one question:

```
❓ Start planning this as a phase now?
  ➡️ 1. not yet — it stays banked in todos/pending/ (promote later: /skill:todo --promote)
    2. yes — promote this todo into a phase and open /skill:define
```

- **No, or anything that isn't a yes** → stop. No follow-up, no hints, nothing else — the user was mid-flow; give them their flow back.
- **Yes** → run mode B with this todo as the only selection — skip mode B's listing and its multi-select question (the user just answered it), run steps 3–5 — whose tail then executes the define flow on the new phase, exactly as every path into mode B does (rule 5's exceptions: that yes was the invitation; promote always ends in define). The todo's Research and Decisions ride along via the CONTEXT seeding (mode B step 4.4).

## Mode B — PROMOTE (the batch graduation)

Mode B is reached three ways: a `--promote` argument, a bare invocation with todos pending, or mode A's phase-plan handoff. On the handoff path the selection is already made — skip steps 1–2 and run steps 3–5 on that single todo.

**1. List the pending todos** — read every file in `<state>/todos/pending/`, one line each:

```
Todos pending (3):
  01  fix logout redirect loop        auth    medium
  02  search results drop filters     search  high
  03  typo in README install steps    docs    low
```

(id, name, area, severity — plus What, Context, or Research when they add anything.)

**If none exist:** say `nothing to promote — todos/pending/ is empty`, then recommend: `/skill:define` if the roadmap has any phase (it continues or mints the next one), or `/skill:bootstrap` if the roadmap itself is still a blank skeleton. Stop.

**2. One multi-select question** (the only question promote asks):

```
❓ Promote which todos into a new phase? (multi-select — answer with ids)
  ➡️ 1. 02 — the high-severity one(s): <ids of every high todo>
    2. all of them: 01, 02, 03
    3. other — name the ids
```

The recommendation is the high-severity subset; if no todo is high, recommend all of them (they parked together for a reason).

**3. Derive the phase** from the selected todos: one **slug** (kebab, ≤ 3 words — the shared area or the dominant subject; when the todos share no thread, the first selected todo's slug carries), a one-line **goal** ("deliver the N promoted todos: <titles>"), and — per selected todo — one success criterion (its `what` field). You show the slug in the receipt, not in a question: promote asked its one question already.

**4. Execute the promote — one breath, in order:**

1. **NN** — one more than the highest `NN-*` phase number across `phases/` (shipped phases stay flat and keep their numbers forever, so a repo that shipped 01 and is mid-02 gets 03).
2. **ROADMAP** — append, never edit history:
   - `## Phases`: `- [ ] **Phase <NN>: <slug>** — <goal>`
   - `## Phase details`: a `### Phase <NN>: <slug>` block — Goal (from step 3), Depends on: `nothing` (unless the todos say otherwise), Requirements: `none recorded — promoted from todos`, success criteria = one per selected todo, and `Plans:` left as `- [ ] (filled by /skill:define)`
   - `## Progress`: a row `| <NN> `<slug>` | 0/0 | Not started | — |`
   - `## Next up`: point it at the new phase **only if no other unchecked phase precedes it** — a live phase keeps the focus (rule 2). If the roadmap was complete, the new phase is next up by right.
3. **Scaffold** `<state>/phases/<NN>-<slug>/` — same lazy rule `define` uses: create the folder and copy only `NN-CONTEXT.md` from `.agents/skills/shippEdd/bootstrap/templates/` (the skill's own templates), renaming `NN` → the real number in name and contents; missing template → stop, recommend `/skill:bootstrap`. Nothing else is pre-copied — every other phase artifact is written on demand by its producing agent.
4. **Seed `<NN>-CONTEXT.md`** — header: goal from step 3, today's date, `via /skill:todo promote` (the todos were banked mid-work, not grilled — say so), `**Landing branch:** master` (promote never branches — define's grilling can change it), and `**Todos:** <selected ids, e.g. 14–21>` (the linkage review's ship sweep reads to graduate them). **Decisions table**: one row per selected todo, pre-settled — `| <n> | <todo title> | <todo What> | promoted todo <id> (<severity>), captured <date> |`. Constraints: `none — promoted todos`. Open questions: `none — frontier starts clear`. The phase enters planning with its history already decided. If a promoted todo carries a **Research** section beyond `none`, preserve it verbatim under a `## Banked research` heading at the bottom of its CONTEXT block — pre-decided input define reads, not new questions.
5. **Leave the todos in pending** — do NOT move them (todo-lifecycle rework, decision 17): the phase's CONTEXT carries the `**Todos:**` linkage, and `/skill:review`'s ship sweep moves each todo to `todos/done/` when the phase ships green. Presence in `todos/pending/` is the truth for the phase's whole life — through planning, execution, gap loops, and FX re-opens; `todos/done/` means delivered by a shipped phase.
6. **STATE.md — only if it points at nothing** (rule 2): i.e. its body names no live phase (`<none yet…>`, or a phase that is shipped or absent). Then set frontmatter `next_action: /skill:define`, `progress: planned`, body: the new phase and `promoted from <k> todos — awaiting planning`. If STATE.md names a live phase, leave it byte-for-byte untouched.

**5. Promote receipt:**

```
Phase <NN>-<slug> promoted
  todos     <ids> stay in todos/pending/ (graduated by review's ship sweep)
  roadmap   Phase <NN> appended (unchecked) · Next up <unchanged: <live phase> | now <NN>-<slug>>
  folder    phases/<NN>-<slug>/ scaffolded · CONTEXT seeded with <k> todo row(s)
  state     <untouched — <live phase> still holds focus | → /skill:define>
  define    executing now — the define flow runs on <NN>-<slug> in this session
```

Then — on EVERY path into mode B (`--promote`, a bare invocation with todos pending, mode A's handoff) — execute the define flow on the phase promote just minted: read `.agents/skills/shippEdd/define/SKILL.md` and follow it from step 0 (rule 5's second exception; TBS-06). The promote receipt is not a stopping point — a promote that ends at a recommendation is the defect todo 38 removes. Define picks up from the seeded CONTEXT: the todos' banked research and pre-settled rows are its input, and its grilling never re-asks what the todos settled. todo's whole contribution to flow control is that handoff.
