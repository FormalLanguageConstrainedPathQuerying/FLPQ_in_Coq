# Changelog

All notable changes to the specification are documented here. The format is
loosely based on [Keep a Changelog](https://keepachangelog.com/); versions
follow the scheme in the `release` skill.

## [Unreleased]

### Added
- Agent workflow: `AGENTS.md` entrypoint, the `.opencode/skills/` workflow
  (adopted from Lamagraph/formal_spec, adapted to this project), the
  `docs/` family (design + developer guides, design-principles family,
  Rocq cheatsheet), contribution templates under `.github/`, and
  `tasks/` / `tests/` / `scripts/`.
- CI quality gate (`.github/workflows/ci.yml`): build + independent
  `rocqchk` re-check + rocqdoc docs, run in the prebuilt
  `rocq/rocq-prover:9.3` image via docker-coq-action.
- Documentation website at
  https://formallanguageconstrainedpathquerying.github.io/FLPQ_in_Coq/:
  the rocqdoc output extracted from the `.v` sources plus one start page,
  deployed from `main` at each release
  (`.github/workflows/deploy-docs.yml`).

### Changed
- Build system migrated from coq_makefile to **dune + opam**
  (`dune-project`, `src/dune`, `flpq.opam`); the prover moved from Coq 8.x to
  **Rocq 9.3** (the official successor after the Coq→Rocq rename — dune
  3.24+ removed the old Coq build language). Sources now use `From Stdlib`,
  qualified library imports (`fl.*`), and `lia` in place of the removed
  `omega`.
- Sources moved from the repository root into `src/` (library name `fl`
  unchanged); the committed coqdoc HTML and the legacy build files
  (`Makefile`, `_CoqProject`, `_config.yml`) were removed.
- MathComp (`rocq-mathcomp-ssreflect`) is now a declared opam/dune
  dependency (it was previously an undeclared, missing prerequisite).
