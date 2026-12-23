# Detailed Plan — Task #13: Set up modern Rocq infrastructure and agent workflow

## Context

Set the repository up for stable development, modeled on
Lamagraph/formal_spec (dev branch). Three goals: (1) adopt the agent workflow
(AGENTS.md + skills + docs), keeping systematic content as-is and replacing
project-specific information; (2) set CI up (quality gate in the prebuilt
`rocq/rocq-prover:9.3` image + docs-site deployment); (3) update the project
to modern Rocq infrastructure (Rocq 9.3, dune build language, opam) w.r.t. the
local machine settings (which are not changed).

**Decisions (user-chosen, 2026-12-22):**
- Sources move into `src/` (library name `fl` unchanged).
- Branching model: `main` (release, default) + `dev` (integration); `master`
  renamed to `main` on the remote.
- MathComp installed via opam (`opam update` + the official
  `rocq-prover.org/opam/released` repo added to the switch — the local
  `default` repo is a partial mirror without MathComp).
- The documentation website (GitHub Pages) is included.
- The unmerged 2017 CCFPQ formalization (PR #2) is NOT ported in this task —
  it becomes a backlog task issue.
- Old issues #1 and #4 are labeled `task` (backlog).

**Baseline (established during planning):** the project does not build under
the local Rocq 9.3: MathComp missing (17 files), `Omega` removed from Stdlib
(`cfg/Base.v`, ~20 `omega` uses), deprecated unprefixed Stdlib imports, and
broken bare imports (`aut/` cross-imports, `cfg/` intra-imports, `GLL/`
cross-imports, nonexistent `Basics` in `cfg/Chomsky.v`) — the `cfg/` subtree
has never compiled under the current `_CoqProject`.

## Subtasks

### S1: Adopt the agent workflow (AGENTS.md, skills, docs, templates) [done d2ad8a3]

**Code:** none (no `.v` changes)
**Tests:** none — pure infrastructure
**Docs:** `AGENTS.md`, `.opencode/skills/*` (18 skills),
`.opencode/opencode.json`, `docs/design.md`, `docs/developer.md`,
`docs/principles-{project,arch,math}.md`, `docs/rocq-cheatsheet.md`,
`tasks/README.md`, `tests/README.md`, `scripts/sync_plan_comment.py`,
`CHANGELOG.md`, `.github/ISSUE_TEMPLATE/*`, `.github/PULL_REQUEST_TEMPLATE/*`

**Spec:**
- Copy the systematic content of Lamagraph/formal_spec (dev) verbatim;
  replace project-specific facts: project description (formal language
  theory), module layout (`fl.aut` / `fl.cfg` / `fl.int` / `fl.GLL` /
  `fl.Boolean_Grammars`), library name (`fl`), site URL, and remove
  architecture-specific material (RTL/cycle-accuracy principle,
  `explicit-datapath-machine.md`, `Rtl.v`/`REFAC-DISABLED` checklist items,
  issue-#33 reference).
- `docs/principles-arch.md` is replaced with FLPQ layering principles
  (L1–L4); `docs/principles-project.md` keeps P2–P6 verbatim and generalizes
  P1; `docs/principles-math.md` keeps M1–M2.
- `docs/design.md` is new: what we specify, target layout, standing design
  decisions (Rocq 9.3 + dune, MathComp adoption, proofs-are-tests,
  CFL∩regular without PDAs, CCFPQ backlog).
- This file (`tasks/detailed_plan.md`) is created here and mirrored to the
  task issue via `scripts/sync_plan_comment.py 13`.

### S2: Source compatibility fixes (Rocq 9.3) [done 8fe37f8]

**Code:** import fixes across `aut/`, `cfg/`, `GLL/`, `int/`,
`Boolean_Grammars/` (in place, pre-`src/`):
- Qualify broken bare imports: `aut/` cross-imports → `fl.aut.*`;
  `cfg/` intra-imports → `fl.cfg.*`; `GLL/` → `fl.cfg.*` / `fl.int.*`;
  resolve the nonexistent `Basics` in `cfg/Chomsky.v` (inspect; likely stale).
- `cfg/Base.v`: `Require Export Omega` → `Require Import Stdlib.micromega.Lia`;
  `omega` → `lia` (~20 occurrences).
- Stdlib modernization: `From Stdlib Require Import …` for `List`, `Fin`,
  `Relations`, `Recdef`, `Morphisms`, `Permutation`, `Mergesort`,
  `Sets.Ensembles`, `Sets.Finite_sets`, `Relations.Relation_Definitions`,
  `Relations.Relation_Operators` (all verified to resolve under Rocq 9.3).
**Tests:** none — no new proofs; existing proofs must still check
**Docs:** none (rocqdoc comments untouched)

**Spec:**
- Mechanical changes only; no statement or proof-body changes beyond
  `omega`→`lia`.
- Verify with the legacy build (`make -j4`, MathComp now installed) — every
  `.vo` in the Makefile's VFILES list must compile. If the legacy Makefile
  proves unreliable, verify per-file with `rocq c -R . fl` in dependency
  order.
- Any file that fails for a reason beyond the mechanical fixes is a BLOCKED
  condition — report, do not weaken.

**Note (done):** beyond the mechanical import/API fixes, a handful of proofs
needed body repairs caused by MathComp 2.6 / Rocq 9.3 semantic changes — none
weakened (no `admit` added, logical content preserved):
- `lfpE` now carries a `mono F` premise, so `rewrite lfpE` spawns a side goal
  (`aut/myhill_nerode.v` `equiv_suffix_equal`): `; last by …` → explicit bullets.
- `rewrite` no longer rewrites through an implication `IH : P -> eq`
  (`int/Intersection.v` `to_word_cat`): `rewrite IHw` → `rewrite (IHw _)` + bullets.
- `chomsky_derivability_induction` parameter names `w0/r0/G0` → `w/r/G`.
- `eauto`/`auto` no longer close `In x [x]` (`int/Union.v`): → `left. now left.`;
  `map_cat` → `List.map_app`.
- `EqMixin`/`EqType` → `hasDecEq.Build` (`GLL/GLL.v`).

### S3: Structural migration + dune infrastructure [done 8bd7436]

**Code:**
- `git mv aut cfg GLL int Boolean_Grammars src/`
- Delete legacy: `Makefile`, `_CoqProject`, `_config.yml`, `.directory`,
  `docs/html/`, `docs/index.md`
- Add `dune-project` (`lang dune 3.24`, `name flpq`, `using rocq 0.14`),
  `src/dune` (`rocq.theory (name fl)`, `(theories Stdlib)`,
  `(libraries mathcomp)`, `generate_project_file`), per-dir dune files
  (`fl.aut`, `fl.cfg` — no mathcomp, `fl.GLL`, `fl.int`,
  `fl.Boolean_Grammars`), `flpq.opam` (dune ≥ 3.24, rocq-core/stdlib ≥ 9.0,
  rocq-mathcomp-ssreflect, odoc), modern `.gitignore`
**Tests:** `dune build` green (zero Admitted/Admit/Abort)
**Docs:** none

**Spec:**
- Library name stays `fl`; module paths (`fl.cfg.Base`, …) unchanged, so no
  `.v` edits in this subtask.
- The dune `libraries` field name for MathComp is determined empirically
  (the opam package is `rocq-mathcomp-ssreflect`; the dune library is
  expected to be `mathcomp` — verify with a build).
- `dune build @rocqproject` must generate `_RocqProject` (git-ignored).

**Note (done):** the Make-installed MathComp 2.6 exposes no dune metadata, so
its transitive theories must be listed explicitly in each mathcomp-using
`rocq.theory`'s `theories` field (there is no `libraries` field in
`rocq.theory` — external Coq libs go in `theories`). The working set is
`(theories … mathcomp HB elpi elpi_elpi)`: `HB` and `elpi`/`elpi_elpi` are
separate installed theories under `user-contrib/`, not under `mathcomp/`.
`fl.cfg` needs none of them. `dune build` is green (31 `.vo`); 4 pre-existing
`Admitted` lemmas (`lemma1`–`lemma4` in `Boolean_Grammars/ThreeValuedLangDef.v`)
carry over from the 2017 code — open proof obligations, tracked separately.

### S4: CI + documentation website [done be520c7]

**Code:**
- `.github/workflows/ci.yml` — the reference gate adapted: `opam_file:
  flpq.opam`, `custom_image: rocq/rocq-prover:9.3`, unpin-dune hook,
  chown workaround, `dune build` + `rocqchk` (with the `fl.` prefix) +
  `dune build @doc`; triggers on `main`/`dev` push + PR.
- `.github/workflows/deploy-docs.yml` — the reference deployment adapted
  (stage `site/index.html` + `_build/default/src/fl.html/` → Pages).
- `site/index.html` — FLPQ start page.
- `.github/dependabot.yml` — GitHub Actions only, target `dev`.
**Tests:** YAML validity; the gate commands run locally (they are the S5
  gate)
**Docs:** none

**Spec:**
- CI is the source of truth for the remote gate (per `docs/developer.md`);
  keep it in sync with the `quality-gates` skill.
- The MathComp dependency is installed by docker-coq-action from the opam
  archive in CI (the image does not ship it).

**Note (done):** the top-level `fl` theory has no `.v` files of its own (all
sources live in the sub-theories), so the top-level `@doc` alias fails on the
empty theory. The CI/deploy doc step therefore builds each sub-theory's doc
target directly (`src/<dir>/fl.<dir>.html`) and the site stages the
sub-theory doc dirs under `doc/` (start page links to each layer's
`toc.html`). Full gate verified locally: `dune build` + `rocqchk` (fl.
prefix) + doc build all pass.

### S5: README entrypoint + alignment pass + final quality gate [done]

**Code:** `README.md` rewritten as the entrypoint (description, layout
table, quick start, "start every session with AGENTS.md", license)
**Tests:** full quality gate: `dune build` + `rocqchk` + per-sub-theory
rocqdoc build (the top-level `@doc` alias fails on the empty top-level
theory — see the S4 note)
**Docs:** alignment pass — verify every path/command/name referenced in
`AGENTS.md`, the skills, and `docs/` exists and works in the real repo; fix
drift (facts: the working repo/CI wins; workflow requirements: the repo is
fixed)

**Spec:**
- Alignment checklist: AGENTS.md paths + module layout vs `src/` tree; each
  skill's referenced files/commands (library name `fl`, coqtop invocations,
  layout, site URL, layering checks); every command in `docs/developer.md`
  executed for real; `ci.yml` vs `quality-gates` skill vs `docs/developer.md`;
  README layout table vs reality.
- Backlog: create the CCFPQ port task issue (refs PR #2, #1); label issues
  #1 and #4 with `task`.
- This is the last subtask: its commit carries `Closes #13`.

**Note (done):** alignment pass verified every path/command/name in
`AGENTS.md`, the skills, and `docs/` against the real repo. Fixes applied:
the per-sub-theory rocqdoc build replaced the non-working top-level
`dune build @doc` in `docs/developer.md`, the `build`/`build-docs`/
`quality-gates`/`add-theory`/`subtask-loop`/`documentation` skills, the PR
template, and `docs/design.md`; the nonexistent `libraries` field was
corrected to `theories` (`docs/developer.md`, `docs/design.md`); the removed
`omega` tactic was replaced by `lia` in the `code-review` checklist; the four
layer READMEs dropped the stale `YC_in_Coq` branding (attributions kept).
Verified working: `dune build`, `rocqchk` (fl. prefix), the per-sub-theory
doc build, `coqtop -Q _build/default/src fl`, and the site URL vs the git
remote. Backlog: CCFPQ port task created as issue #14 (refs PR #2, #1);
issues #1 and #4 labeled `task`. Full gate green (build + rocqchk + doc).
