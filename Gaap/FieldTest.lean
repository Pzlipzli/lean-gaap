import Std

/- A02 追加试验。仅处理单一合同、固定总收入和已知的独立基准。
   正确记录为 (a,b,0)，全额收款固定，所以在总收入给定后负债不再提供独立信息。
   这里定义的是可观测记账字段，不假设账面金额反映了真实履约。
   本文件独立于原模型。整数条件及结果可由 scenario.py 对照现有 CSV。
-/
namespace EvidenceTest

structure Row where
  m : Nat
  p : Nat
  s : Nat
  deriving DecidableEq, Repr

def target (a b : Nat) : Row := ⟨a,b,0⟩
def sameTotal (a b : Nat) (r : Row) := r.m + r.p + r.s = a + b
def domain (a b c k : Nat) (r : Row) :=
  sameTotal a b r ∧ r.m ≤ a+k ∧ r.p ≤ b ∧ r.s ≤ c

-- 当前已知总额时，观察单一字段，能否无误地区分基准记录与其余所有分录？
def enough (a b c k : Nat) (observe : Row → Nat) :=
  ∀ r : Row, domain a b c k r →
    observe r = observe (target a b) → r = target a b

-- A 组。机器金额已固定时，单独补备件或保管中的任一项就够。
theorem fixed_machine {a b : Nat} (x : Row) (h : sameTotal a b x) (hm : x.m = a) :
    (x.p = b ∨ x.s = 0) ↔ x = target a b := by
  rcases x with ⟨m,p,s⟩
  simp [sameTotal, target] at *
  omega

-- B/C 组。给定正的备件上限，只放开机器入账上限，保管金额何时足够？
theorem service_iff (a b c k : Nat) (hb : 0 < b) :
    enough a b c k Row.s ↔ k = 0 := by
  constructor
  · intro h
    apply Classical.byContradiction
    intro hne
    have eq := h ⟨a+1,b-1,0⟩ (by simp [domain, sameTotal]; omega) rfl
    have := congrArg Row.m eq
    simp [target] at this
  · intro hk r hr hs
    rcases r with ⟨m,p,s⟩
    simp [domain, sameTotal, target] at *
    omega

-- 当机器可少记、备件可少记且保管可多记时，另两项各自都不够。
theorem machine_not_enough (a b c k : Nat) (hb : 0 < b) (hc : 0 < c) :
    ¬ enough a b c k Row.m := by
  intro h
  have e := h ⟨a,b-1,1⟩ (by simp [domain, sameTotal]; omega) rfl
  have := congrArg Row.s e
  simp [target] at this

theorem parts_not_enough (a b c k : Nat) (ha : 0 < a) (hc : 0 < c) :
    ¬ enough a b c k Row.p := by
  intro h
  have e := h ⟨a-1,b,1⟩ (by simp [domain, sameTotal]; omega) rfl
  have := congrArg Row.s e
  simp [target] at this

-- 无上限时，已知总额再补三项中的任意两项即可。
theorem any_pair {a b : Nat} (r : Row) (h : sameTotal a b r)
    (pair : (r.m = a ∧ r.p = b) ∨ (r.m = a ∧ r.s = 0) ∨ (r.p = b ∧ r.s = 0)) :
    r = target a b := by
  rcases r with ⟨m,p,s⟩
  simp [sameTotal, target] at *
  omega

#print axioms fixed_machine
#print axioms service_iff
#print axioms machine_not_enough
#print axioms parts_not_enough
#print axioms any_pair
end EvidenceTest
