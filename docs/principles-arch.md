# Design Principles — Layers (aut / cfg / int / GLL / Boolean_Grammars)

Standing design guardrails for the **layer structure** of the development —
how the five language layers relate and what may depend on what. Part of the
design-principles family; usage and the alignment rule:
[`principles-project.md`](principles-project.md).
Sibling: [`principles-math.md`](principles-math.md).

The layer map and the per-module layout live in
[`design.md`](design.md); this file states the rules the map must satisfy.

---

**L1. Foundations are leaves.** `aut`, `cfg`, and `Boolean_Grammars` are
foundation layers: they MUST NOT depend on `int` or `GLL`. A foundation layer
may depend only on Stdlib, MathComp (where adopted), and other foundation
layers that are strictly more basic.
*Why:* the foundations are the vocabulary the upper layers are stated in; if
they reach upward, every upper-layer result silently inherits the dependency
and the layering stops being a proof-organization tool.
*Smell:* an import of `fl.int.*` or `fl.GLL.*` inside `aut/`, `cfg/`, or
`Boolean_Grammars/`.

**L2. Upper layers build downward only, and the edges are explicit.** `int`
builds on `cfg`; `GLL` builds on `cfg` and `int`. Every cross-layer import is
a declared edge of the dependency graph (acyclic, pointing downward).
*Why:* the CFL∩regular theorem and the GLL construction are *about* the
grammar machinery; stating them in the grammar layer's vocabulary keeps the
upper layers thin and the foundations reusable.
*Smell:* a cycle in the import graph; an upper layer re-defining a concept
that a lower layer already exports (duplication across the layer boundary).

**L3. A layer's auxiliary machinery stays in the layer.** Supporting
definitions that exist only to serve one layer (e.g. the DFA used by the
product construction in `int`) live in that layer, not in a foundation.
Promoting them to a foundation is a design decision — record it in
`docs/design.md` first.
*Why:* premature promotion pollutes the foundation's API with concepts no
other consumer needs; the DFA in `int` is a *construction ingredient*, not
part of the automata theory in `aut`.
*Smell:* a foundation module that grew a definition used by exactly one upper
layer; or an upper layer that imports a foundation module only for a
definition it could have kept local.

**L4. One proof technique per layer boundary.** Crossing a layer boundary
(e.g. `cfg` → `int`) happens through a small number of named, proved
interfaces (the normal-form lemmas, the decidability lemmas), not through
ad-hoc re-proving of lower-layer facts at every use site.
*Why:* the boundary lemmas are the amortized cost of the layering; re-proving
them per use site is duplication in disguise and hides the real interface.
*Smell:* the same lower-layer fact re-proved (or re-stated with a different
name) in two upper-layer modules.

---

## Source

Distilled from the current layer structure of the development (see
[`design.md`](design.md)); grow this file as the layers mature (in
particular, when the CCFPQ layer is added on top).
