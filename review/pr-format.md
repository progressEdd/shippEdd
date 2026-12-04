# PR body format — Summary / Evidence / Merge Danger

The shape every shippEdd phase PR carries. Review's ship step composes the final body of the phase's single PR from these instructions; merge-back's mechanical takeaway dump (the PR's initial body) is the starting draft. Adapted from Matt Pocock's engineering `pr` skill (github.com/mattpocock/skills — skills/engineering/pr), itself adapted from HumanLayer's `show-me` skill (github.com/humanlayer/skills); the credit chain travels with the adaptation (todo 17).

Three sections, in this order. Skip preambles — the sections ARE the structure. Keep prose brief; put each visual directly next to the short text it supports; use the repo's own domain language. Keep only the calls, files, props, states, and boundaries that answer the point being made — nothing "while we're here".

## Summary

The smallest view that makes the point. One of: pseudocode of the changed flow, a call tree, a component tree, a shallow file tree of what changed, a Mermaid diagram, or a diff — matched to the topic (a wiring change wants the call tree; a data change wants the diff). For a shippEdd phase this is usually: what the phase changed, as a shallow tree or short list of the touched files with one line each — the reader should grasp the shape of the change in ten seconds.

## Evidence

Before/After, paired. The strongest evidence available:

- screenshots of the UI before and after (S-tier when the phase touches UI)
- a failing test or command before, the same passing after (A-tier — shippEdd's default: the verify command that failed or did not exist before the phase, green after; VERIFICATION.md's verdict and counts are the record)

Each pair carries one line naming what to look at.

## Merge Danger

Two lines, always:

- **Door:** one-way or two-way — can this merge be cleanly reverted, or does it change data/contracts that a revert won't undo?
- **Blast radius:** one word (e.g. `dispatch`, `bootstrap`, `docs`), plus optional one-line ramifications for adjacent surfaces.

## Composition notes for review's ship step

- Build from the phase's products: the SUMMARYs (what changed), VERIFICATION.md (the verdict and its counts — the Evidence pairing), and the takeaways body merge-back left as the starting draft.
- PRESERVE the `Closes #N` lines the current PR body carries — the GitHub mirror's plan issues close when the user merges.
- The user's merge is the final review gate; this body is the last thing they read before pressing it.
