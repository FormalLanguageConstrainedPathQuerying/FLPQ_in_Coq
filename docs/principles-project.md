# Design Principles — Project-Wide

Standing design guardrails that apply to the **whole project** — every layer,
every task. This file is the anchor of the design-principles family:

- [`principles-project.md`](principles-project.md) — this file (project-wide)
- [`principles-arch.md`](principles-arch.md) — the layering of the language
  layers (`aut`, `cfg`, `int`, `GLL`, `Boolean_Grammars`)
- [`principles-math.md`](principles-math.md) — the mathematical core
  (encodings and equivalences)

## Family & alignment

The three files are one family of standing design guardrails and MUST be
mutually consistent. A principle stated generally lives in the most general
file it applies to; a layer file may *sharpen* a general principle for its
layer but must never weaken or contradict it. A detected conflict is recorded
(task issue / comment) and resolved before either file is changed.

## Usage

These are **guardrails, not suggestions.** Each principle is a prescriptive
rule (MUST / NEVER), the rationale (the *why*), and a **smell** — a concrete
red flag that a design is violating it. When designing, coding, proving, or
reviewing, check the work against the applicable family files; a hit on a
smell is a blocking finding.

The load-bearing principles are **P1–P6** here, alongside **L1–L4** in
[`principles-arch.md`](principles-arch.md) and **M1–M2** in
[`principles-math.md`](principles-math.md).

---

**P1. A concrete construction refines an abstract definition, and the
refinement is proved.** When you have an abstract definition (a language, a
relation) and a concrete construction that realizes it (a normal form, a
product automaton, a parse forest), relate them by a *proved* equivalence
theorem: the construction computes exactly the abstract object.
*Why:* this is how you get both tractable concrete constructions *and*
faithfulness to the abstract definition without duplicating the argument —
the central lesson of this project's normal-form and intersection programs.
*Smell:* a construction and an abstract definition that are both "true" but
with no lemma connecting them; or the connection asserted in a comment.

**P2. Every design decision is recorded before implementation.** A decision —
especially a descoping or a choice between alternatives — MUST be written down
(task issue / design doc) *before* code is written.
*Why:* undocumented decisions are how a spec drifts from its intent; a silent
descoping is the worst case.
*Smell:* an issue that asks for X, a plan that builds Y, and no comment
explaining X→Y.
*Operational home:* the `workflow-management` skill (Core Rules).

**P3. A model's claims must match its structure.** If a model is named
"decidable" or "a parser," its structure MUST actually carry the decision
procedure or the parsing construction. Naming a partial function "a parser"
is a defect, not a shorthand.
*Why:* the name is a claim; the structure must substantiate it, or the name
misleads every future reader.
*Smell:* a module header calling something "decidable" where the decision
procedure is missing or partial.

**P4. Locality — a module owns its state; state is explicit, never ambient.**
A module MAY keep *inner* (encapsulated) state — that is what makes it a
self-contained unit. It MUST NOT read or write *shared global* (ambient)
state. Everything that crosses a module boundary is passed explicitly through
the module's declared interface.
*Why:* Encapsulated inner state is what makes a module independently
understandable, testable, and provable; shared ambient state is what destroys
compositionality — it creates hidden coupling, so a module can no longer be
reasoned about in isolation.
*Smell:* a module whose behavior depends on state not in its declared
interface (an implicit global); two modules that coordinate through an
ambient variable rather than an explicit interface.

**P5. Single responsibility — one module, one function.**
Each module has exactly one responsibility. If a module grows past a single
responsibility, split it.
*Why:* A module with one responsibility has a clear, stable interface and
composes and reuses freely; a module with several couples them, so a change
to one forces changes to the others and breaks reuse.
*Smell:* a module that does two things (e.g. a normal-form conversion that
also owns the decidability procedure); a catch-all "utils"/"helpers" module;
a module that grew by accretion.

**P6. Compositionality — pure composition is how complexity is built.**
Complex results are built by *composing* smaller constructions; pure
composition is the primary mechanism for creating complex results.
**Locality (P4) and single responsibility (P5) are what preserve it.**
*Why:* Composition is the only way to build complex developments that stay
understandable and provable — each piece is reasoned about locally, and the
whole is their explicit composition. Anything that bypasses composition (a
monolith, a shared global) defeats it.
*Smell:* a monolithic module that does the whole construction; a development
whose "glue" is implicit rather than an explicit composition; a piece that
cannot be used in isolation.

---

## Source

Distilled from project practice, framed as guardrails per the family
convention.
