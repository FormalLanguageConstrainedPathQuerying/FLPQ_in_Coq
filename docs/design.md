# Design

The **what** and **why** of the specification. This page holds design decisions
and the non-trivial constraints that cannot be reconstructed from the `.v`
sources. It is the north star that the `add-theory` skill and the planning
phase align to.

## What we are specifying

Formal language theory, mechanized in Rocq. The current layers:

1. **Automata** (`src/aut/`) — deterministic finite automata, regular
   expressions, the regular-language theory they define (Myhill–Nerode,
   transitive closure, equivalence), built on MathComp.
2. **Context-free grammars** (`src/cfg/`) — grammars, derivations, and the
   normal-form program: unit/epsilon elimination, separation, binarization,
   Chomsky normal form, plus emptiness and word-membership decidability.
3. **Intersection** (`src/int/`) — the theorem that CFL ∩ regular is CFL,
   proved by a product construction with a DFA **without PDAs** (the
   Chomsky-induction argument).
4. **GLL parsing** (`src/GLL/`) — the generalized LL parsing construction.
5. **Boolean grammars** (`src/Boolean_Grammars/`) — three-valued language
   definitions.

The long-term goal is **formal-language-constrained path querying (CCFPQ)**:
graph path queries whose edge constraints are context-free languages, with
boolean / relational / all-path / single-path semantics (issue #1; the
unmerged 2017 formalization in PR #2 is the starting point — see the backlog
task for porting it to Rocq 9.3).

## Target module layout

This is the intended shape of `src/`. It is a target, not a mandate — the
planning phase decides the exact decomposition per task. Keep the dependency
direction acyclic and pointing downward:

```
src/
├── aut/                # automata and regular languages (foundation; MathComp)
│   ├── base.v          #   base definitions
│   ├── regexp.v        #   regular expressions
│   ├── re_standard.v   #   standard RE constructions
│   ├── re_fa.v         #   RE → DFA compilation
│   ├── automata.v      #   DFA theory
│   ├── myhill_nerode.v #   Myhill–Nerode minimization
│   ├── transitive_closure.v
│   ├── glue.v          #   glue lemmas
│   ├── misc.v          #   miscellaneous lemmas
│   └── tactics.v       #   custom tactics (ssreflect-based)
├── cfg/                # context-free grammars (foundation; Stdlib only)
│   ├── Base.v          #   base definitions (sets, cards)
│   ├── Lists.v         #   list utilities
│   ├── Definitions.v   #   grammar definitions
│   ├── Symbols.v       #   terminal/nonterminal symbols
│   ├── Derivation.v    #   derivations
│   ├── Dec_Word.v      #   word-membership decidability
│   ├── Dec_Empty.v     #   emptiness decidability
│   ├── ElimU.v         #   unit-rule elimination
│   ├── ElimE.v         #   epsilon-rule elimination
│   ├── Separate.v      #   separation
│   ├── Binarize.v      #   binarization
│   ├── Inlining.v      #   inlining
│   └── Chomsky.v       #   Chomsky normal form
├── int/                # CFL ∩ regular (builds on cfg)
│   ├── Base2.v         #   base definitions
│   ├── DFA.v           #   the DFA used by the product construction
│   ├── ChomskyInduction.v  #   the Chomsky-induction argument
│   ├── Union.v         #   union construction
│   └── Intersection.v  #   the CFL ∩ regular theorem
├── GLL/                # GLL parsing (builds on cfg, int)
│   ├── Definitions.v
│   └── GLL.v
└── Boolean_Grammars/   # Boolean grammars (independent)
    └── ThreeValuedLangDef.v
```

Rules of thumb:

- **Foundations are leaves.** `aut`, `cfg`, and `Boolean_Grammars` must not
  depend on `int` or `GLL`.
- **`int` builds on `cfg` only** (its DFA is local to `int`; it does not reuse
  `aut` — if that changes, record it here).
- **`GLL` builds on `cfg` and `int`.**
- **One concern per module.** One module, one function — principle P5 in
  [`principles-project.md`](principles-project.md); split a module when it
  grows past a single responsibility.
- **Names are the API.** A module's exported constants/lemmas are its public
  interface; name them for reuse, not for the local proof that motivated them.

## Standing design decisions

Record decisions here as they are made, so they survive the session that made
them. Format: a short title, the decision, and the *why*. Standing design
guardrails — the rules new designs must satisfy, checked at planning, per
subtask, and at review — live in the design-principles family:
`docs/principles-project.md`, `docs/principles-arch.md`,
`docs/principles-math.md`.

- **Rocq 9.3, dune build.** The prover is Rocq (the Coq project was renamed;
  on opam `coq` is a compatibility metapackage over `rocq-core`/
  `rocq-stdlib`), and the build is dune with the Rocq build language
  (`(using rocq …)` in `dune-project`, `rocq.theory` stanzas per directory).
  dune 3.24+ removed the old Coq build language, so a Coq 8.x + dune
  combination is no longer viable; dune also provides native docs
  (`dune build @doc`), `.expected`-file testing, and IDE project files.
  Sources use `From Stdlib` (`From Coq` is deprecated since Rocq 9.0), and
  theory stanzas declare `(theories Stdlib)` because dune adds Corelib
  implicitly but not Stdlib.
- **MathComp is an adopted dependency.** `aut`, `int`, `GLL`, and
  `Boolean_Grammars` are written in the MathComp (ssreflect) style; `cfg` is
  Stdlib-only. The dependency is declared in `flpq.opam` and in the
  `libraries` field of the consuming `rocq.theory` stanzas. Do not add
  MathComp to `cfg` (or remove it from a layer) without recording the
  decision here.
- **Proofs are the tests.** We do not maintain a separate unit-test suite for
  theorems; a checked proof is the verification. QuickChick and extraction
  tests are used for *definitions* where random/empirical checking adds value
  (see `docs/developer.md`).
- **CFL ∩ regular without PDAs.** The intersection theorem (`int/`) is proved
  by the Chomsky-induction/product argument, not by constructing a PDA — the
  statement and proof live in `src/int/Intersection.v`.
- **CCFPQ is backlog.** The 2017 CCFPQ formalization (PR #2) predates Rocq 9
  and MathComp 2.x and does not compile as-is. It is ported as a dedicated
  task (see the backlog issue referencing PR #2), not mixed into other work.
