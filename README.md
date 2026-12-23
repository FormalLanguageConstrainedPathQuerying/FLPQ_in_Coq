# FLPQ_in_Coq — Formal Language Theory in Rocq

A formalization, developed in **Rocq** (the former Coq), of **formal
language theory**: context-free grammars and their normal forms, automata and
regular languages, the intersection of context-free and regular languages
(without PDAs), GLL parsing, and Boolean grammars. The long-term goal is
**formal-language-constrained path querying (CCFPQ)**. What is being
specified — and why — is described in [`docs/design.md`](docs/design.md).

## Layout

| Path | Purpose |
|---|---|
| `src/` | The Rocq theories (`.v` files): `aut/` (automata), `cfg/` (context-free grammars), `int/` (CFL∩regular), `GLL/` (GLL parsing), `Boolean_Grammars/`. See `docs/design.md` for the layering. |
| `docs/` | The *what/why*: `design.md` (architecture), `developer.md` (build/verify), the `principles-*.md` design guardrails, and `rocq-cheatsheet.md`. |
| `tests/` | QuickChick / extraction tests for definitions. |
| `tasks/` | Working plans: `detailed_plan.md` (per task). |
| `scripts/` | Helper scripts (e.g. `sync_plan_comment.py`). |
| `site/` | The documentation-site start page (deployed to GitHub Pages). |
| `.opencode/skills/` | The *how*: procedural skills for the development workflow. |
| `dune-project`, `src/dune`, `flpq.opam` | Build configuration (dune + opam). |
| `.github/` | CI workflows (quality gate, docs deploy), issue/PR templates, dependabot. |

## Quick start

```sh
dune build        # build (compile + check all proofs)
```

The full quality gate (build + independent `rocqchk` re-check + rocqdoc) and
the prerequisites live in [`docs/developer.md`](docs/developer.md).

## Working in this repo

This repository is driven by an agent workflow. **Start every session by
reading [`AGENTS.md`](AGENTS.md)** — it is the entry point and points to the
skills that define how work is planned, executed, reviewed, and merged.

- Documentation is the *what/why*; skills are the *how*.
- There is one source of truth per fact — no duplicates.
- A proof that compiles is the unit of verification.

## License

MIT — see [`LICENSE`](LICENSE).
