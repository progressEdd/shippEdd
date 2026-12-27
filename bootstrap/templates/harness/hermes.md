# shippEdd harness instructions — hermes

Read-and-render source for the bootstrap wizard (todo 30, HAR-01..03): when the chosen harness is `hermes`, the wizard reads this file and follows it — the note below is relayed verbatim. The generic wizard flow in `bootstrap/SKILL.md` (personas wiring via `scripts/wire-agents.sh`) runs first; the note originates in `wire-agents.sh`'s output (it prints the same line). It is never scaffolded into a state dir — read-on-demand family, like the phase templates and `todos/PENDING-TODO.md` (HAR-05).

## Skip note — relay verbatim

- **hermes** needs no follow-up: the script reports and skips — no writes, no further questions. Relay its note verbatim (it also lands in the gate): `skip    personas — hermes has no agents dir; subagents run as profiles in ~/.hermes/config.yaml`.

## Gate line — render into the confirmation gate, in place of the PERSONAS wire line

```text
    skip     personas — hermes has no agents dir; subagents run as profiles in ~/.hermes/config.yaml   (hermes only — instead of the wire line)
```
