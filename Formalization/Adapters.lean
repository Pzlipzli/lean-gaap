import Workbench
import Pilot100.Rules

/- 兼容早期本机试验中的 R11–R13。沿用 Pilot100 的段落定义，
   仅在以下前提下使用。这个独立模块不改变网站的编译入口。 -/
namespace Formalization

-- R11 · 606-10-45-3。已产生对价权，单项全额、尚无部分结算。
-- 附条件时视为尚未到期，无条件款项排除在合同资产以外。
def contractAsset (transferred paid unconditional : Bool) : Bool :=
  Pilot100.conditionalAsset transferred true paid false unconditional

-- R12 · 606-10-45-4。只区分该笔收款权的列报方式。
def openReceivable (paid unconditional : Bool) : Bool :=
  Pilot100.receivableRight true unconditional paid

-- R13 · 340-40-25-3。例外只排除该款的费用化要求。
def expenseRegardless (incurredWithoutWin chargeRegardless : Bool) : Bool :=
  Pilot100.unavoidableExpense incurredWithoutWin chargeRegardless

theorem contractAssetBridge (t p u : Bool) :
    contractAsset t p u = (t && !p && !u) := by cases t <;> cases p <;> cases u <;> rfl
theorem receivableBridge (p u : Bool) :
    openReceivable p u = (!p && u) := by cases p <;> cases u <;> rfl
theorem costBridge (w c : Bool) :
    expenseRegardless w c = (w && !c) := by cases w <;> cases c <;> rfl

-- 验证网页演示采用的三个独立定义在适用域内与段落库一致。
theorem contractAssetDemo (t p u : Bool) :
    contractAsset t p u = USGAAP.contractAsset t p u := contractAssetBridge t p u
theorem receivableDemo (p u : Bool) :
    openReceivable p u = USGAAP.openReceivable p u := receivableBridge p u
theorem costDemo (w c : Bool) :
    expenseRegardless w c = USGAAP.expenseRegardless w c := costBridge w c

-- 本机与公开下载的案例共用同一分类函数。
abbrev classifyRight := Workbench.classifyRight
open Workbench

def transaction : Report :=
  classifyRight
    (some true)  -- control · 控制权已转移
    (some false)  -- settled · 已全额收款
    (some false)  -- unconditional · 收款权已无条件
    (some true)  -- planReceivable · 拟列应收款项（否为合同资产）

#eval transaction
example : transaction = ⟨.conflict, (some 0)⟩ := by decide
example : classifyRight (some true) (some false) none none = unknown := by decide
example : classifyRight (some true) (some false) (some true) (some true)
    = ⟨.consistent, some 1⟩ := by decide
example : classifyRight (some true) (some true) none none = outside := by decide

end Formalization
