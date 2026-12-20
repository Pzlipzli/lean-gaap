import USGAAP
/- 用同一笔事实，避免同义表达分裂。只用于同一时点法商品且已全额预收的局部场景。
   键由上游录入。编译器检查使用时的索引，不会替录入者审查证据。 -/
namespace Semantic
open USGAAP
structure Context where
  entity : Nat
  contract : Nat
  item : Nat
  cutoff : Nat
  policyVersion : Nat
  deriving DecidableEq, Repr

inductive Attribute where
  | control | earnedRight | unconditionalRight

-- 两项收款权的值虽然都是 Bool，类型仍不同。none 表示事实未知。
structure Fact (key : Context) (attr : Attribute) where
  value : Option Bool

def transferred {k : Context} (f : Fact k .control) : Option Bool := f.value

def assess {k : Context} (f : Fact k .control) : Option (Bool × Bool) := do
  let c ← transferred f
  pure (pointOK false c, liability c true true true)

theorem oneFact {k : Context} (f : Fact k .control) :
    assess f ≠ some (true, true) := by
  rcases f with ⟨_ | b⟩
  · simp [assess, transferred]
  · cases b <;> simp [assess, transferred, pointOK, liability]

example (k : Context) : assess (k := k) ⟨none⟩ = none := by rfl
def dec : Context := ⟨1, 87, 1, 20251231, 1⟩
def jan : Context := { dec with cutoff := 20260131 }
def observed : Fact dec .control := ⟨some true⟩
def earned : Fact dec .earnedRight := ⟨some true⟩
def useDec (f : Fact dec .control) := assess f
def dueRight (f : Fact dec .unconditionalRight) := f.value

-- 反向测试。删掉 fail_if_success 就会看到类型不匹配。若错误替换被允许，测试反而失败。
example : True := by
  fail_if_success have _ := useDec (show Fact jan .control from ⟨some true⟩)
  fail_if_success have _ := dueRight earned
  trivial
#eval useDec observed
#eval useDec ⟨none⟩
#print axioms oneFact
end Semantic
