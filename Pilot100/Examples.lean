import Pilot100.Rules

/-! 组合试验只对下列简化情形成立。运行命令见 README。 -/
namespace Pilot100

-- 单一商品、预付全款、时点法、无其他履约义务。
-- 代管的其他条件均满足。generalOK 是独立核验的一般控制条件。
-- 返回累计可确认收入和是否仍列合同负债。
def heldAdvance (price : Nat) (generalOK redirect : Bool) : Nat × Bool :=
  let transferred := pointTransfer false
    (generalOK && holdGate true true true false redirect)
  (transferredRevenue transferred price, advanceLiability transferred true true true)

#eval heldAdvance 1200000 true false
#eval heldAdvance 1200000 true true

theorem redirectKeepsLiability (price : Nat) (generalOK : Bool) :
    heldAdvance price generalOK true = (0, true) := by
  cases generalOK <;> rfl

theorem noDoubleCounting (price : Nat) (g r : Bool) :
    (heldAdvance price g r).2 = true → (heldAdvance price g r).1 = 0 := by
  cases g <;> cases r <;> simp [heldAdvance, pointTransfer, USGAAP.pointOK,
    holdGate, USGAAP.holdChecks, advanceLiability, USGAAP.liability, transferredRevenue]

-- 原 R07 在“为取得合同而发生”的适用域内，应等于新拆分的两段。
theorem acquisitionBridge (withoutWin recoverable : Bool) :
    costAsset (incrementalCost true withoutWin) recoverable =
    USGAAP.baseAsset withoutWin recoverable := by
  cases withoutWin <;> cases recoverable <;> rfl

-- 取得成本只在赢得合同时发生，预计可收回，已选择一年简化。
def commissionChoice (months : Nat) : Option Bool :=
  expenseElection (costAsset (incrementalCost true false) true) true months

#eval [commissionChoice 12, commissionChoice 13]

theorem commissionBoundary :
    commissionChoice 12 = some true ∧ commissionChoice 13 = some false := by decide

-- 退货权销售。按 55-27 计量收回商品权资产，再按 55-23 分拆。
def returnsExample (entitled : Nat) : Option (Nat × Nat × Nat) := do
  let asset ← recoveryAsset 15 2 1
  returnSale 100 entitled asset

#eval returnsExample 80

theorem returnsSplit :
    returnsExample 80 = some (80, 20, 12) ∧ returnsExample 101 = none := by decide

-- 现金流以 1 为步长，临界点正好落在账面金额。
theorem flowBoundary (b u f : Int) :
    longLivedLoss b u f - longLivedLoss b (u + 1) f =
      if u + 1 = b ∧ f < b then b - f else 0 :=
  USGAAP.exactJump b u f

#eval [longLivedLoss 1000 999 700, longLivedLoss 1000 1000 700]

#print axioms redirectKeepsLiability
#print axioms noDoubleCounting
#print axioms acquisitionBridge
#print axioms commissionBoundary
#print axioms returnsSplit
#print axioms flowBoundary
end Pilot100
