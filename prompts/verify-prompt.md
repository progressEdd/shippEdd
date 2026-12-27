# shippEdd verify dispatch prompt — the review step-2 template

`/skill:review` composes the verify run's prompt from this file: read it, substitute the placeholders (state dir, phase, REQ-IDs, run id — every path repo-relative; the detached run starts at the repo root, so relative paths resolve and nothing machine-specific lands in the run dir), compose the completion-contract section from `.agents/skills/shippEdd/prompts/completion-contract.md` (this run kind's parameters are listed at the end), and write the composed prompt to `$home/<NN>-<slug>/<NN>-verify<k>.prompt.md`. The content lands inline in the written prompt — a detached run reads only that file. The persona line below points at the canonical persona — the single source of truth, never a copy — and resolves on every harness.

Read .agents/skills/shippEdd/bootstrap/personas/verifier.md and operate as that agent for the task below.

## Task
You are verifying phase <NN>-<slug> of the shippEdd workflow in this repo (the repo root is this run's working directory).

Inputs:
- Phase goal: <one sentence, from ROADMAP's phase details>
- Phase dir: <state>/phases/<NN>-<slug>/ — <NN>-CONTEXT.md (settled decisions), every <NN>-<YY>-PLAN.md, every <NN>-<YY>-SUMMARY.md, and VERIFICATION.md if a prior round filled it (its `## Accepted gaps` section carries forward)
- Requirements: <state>/REQUIREMENTS.md — REQ-IDs mapped to this phase: <comma-separated REQ-IDs, or "none recorded">
- Roadmap: <state>/ROADMAP.md — this phase's entry (goal, requirements, success criteria)
- Commits: the task-commit hashes recorded in each plan's `NN-YY-SUMMARY.md` — cross-check read-only with `git log --grep "<NN>-YY>:"` and the `merge(<NN>-YY>):` merge commits on each plan's target branch

Artifact: write <state>/phases/<NN>-<slug>/VERIFICATION.md from the skill's template `.agents/skills/shippEdd/bootstrap/templates/VERIFICATION.md` — create the file if it is absent, replace whatever a prior round left — per your persona's report contract.

## Completion contract

This section of the written prompt is composed, not copied: render the block from `.agents/skills/shippEdd/prompts/completion-contract.md` with these parameters —
- artifact line: Write the artifact named above, fully, per its template.
- marker-flip: Then run: mv <run dir>/<id>.running <run dir>/<id>.done   (the phase run dir: <runs home>/<NN>-<slug>/)
- sentinel line: ## VERIFICATION PASSED (or ## VERIFICATION FAILED / ## VERIFICATION BLOCKED)
