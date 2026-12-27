# shippEdd research dispatch prompt — the define step-4 template

`/skill:define` composes the research run's prompt from this file: read it, substitute the placeholders (`<state>`, `<NN>`, `<slug>`, the run id, the open questions from CONTEXT.md, the runs home), compose the completion-contract section from `.agents/skills/shippEdd/prompts/completion-contract.md` (this run kind's parameters are listed at the end), and write the composed prompt to `$home/<NN>-<slug>/<NN>-research.prompt.md`. The content lands inline in the written prompt — a detached run reads only that file, so a bare reference surfaces nothing. The persona line below points at the canonical persona — the single source of truth, never a copy — and resolves on every harness.

Read .agents/skills/shippEdd/bootstrap/personas/researcher.md and operate as that agent for the task below.

## Task
You are researching phase <NN>-<slug> for the shippEdd workflow in this repo (the repo root is this run's working directory).

Answer these questions, gathered during grilling:
<each open factual question from CONTEXT.md, numbered>

Inputs:
- Phase context: <state>/phases/<NN>-<slug>/<NN>-CONTEXT.md — decisions already made; don't revisit them
- Codebase map, if present: <state>/codebase/*.md — read it before grepping the repo
- Roadmap: <state>/ROADMAP.md — this phase's goal and requirements

Artifact: write your findings to <state>/phases/<NN>-<slug>/<NN>-RESEARCH.md, creating it from the skill's template `.agents/skills/shippEdd/bootstrap/templates/NN-RESEARCH.md` (nothing scaffolds a copy in the phase dir), per your persona's MODE A contract.

## Completion contract

This section of the written prompt is composed, not copied: render the block from `.agents/skills/shippEdd/prompts/completion-contract.md` with these parameters —
- artifact line: Write the artifact named above, fully, per its template.
- marker-flip: Then run: mv <run dir>/<id>.running <run dir>/<id>.done   (the phase run dir: <runs home>/<NN>-<slug>/)
- sentinel line: ## RESEARCH COMPLETE (or ## RESEARCH BLOCKED)
