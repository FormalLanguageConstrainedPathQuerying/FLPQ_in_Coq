(* Author: Christian Doczkal *)
From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq fintype bigop path. 

(** A slightly extended version of [done] using eassumption and rewriting
logical connectives.

Note: the original (MathComp 1.6-era) version had a
[case not_locked_false_eq_true; assumption] branch; that lemma and the
[locked] constant it referred to were removed from MathComp 2.x, and in
Rocq 9 [case H] on [H : P -> False] is a no-op, so the branch is dropped —
[eassumption] in the loop above already covers the assumption case. *)
Ltac done := trivial; hnf in |- *; intros; 
(
  solve [ 
    (do !
      [ solve [ trivial | apply : sym_equal; trivial ]
        | discriminate
        | contradiction 
        | eassumption
        | split 
        | rewrite ?andbT ?andbF ?orbT ?orbF
      ]
    )
    | match goal with
        | H:~ _ |- _ => solve [ case H; trivial ]
      end 
  ]
).


Ltac bcase := 
  match goal with 
    | [ |- context[ ?b || _ ] ] => case b ; simpl ; try done ; bcase
    | [ |- context[ ?b && _ ] ] => case b ; simpl ; try done ; bcase
    | [ |- context[ ?b ==> _ ] ] => case b ; simpl ; try done ; bcase
  end.

Ltac bcaseHyps := 
  (repeat match goal with 
            | [ H : is_true ?b |- _ ] => move : H ; apply/implyP
          end).

Ltac bcaseH := bcaseHyps ; bcase.

Ltac rightb := apply/orP ; right.
Ltac leftb := apply/orP ; left.
Ltac splitb := apply/andP; split. 

Hint Rewrite orTb orbT andTb andbT : bool.
Ltac simplb := repeat first [progress simpl; progress autorewrite with bool].

Ltac exists_ H := exists H => //=.

Ltac tsubst :=  move/eqP => ?; subst.
