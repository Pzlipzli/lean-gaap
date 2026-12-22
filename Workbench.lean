import USGAAP

/- 有范围限制的交易检查器。输入金额是整元，none 代表资料未提供。
   返回的 amount 为收入、减值金额或分类编码（1/0）。
   判断只在界面列明的口径成立时适用，控制权及政策等输入由使用者核实。 -/
namespace Workbench
open USGAAP

inductive Status where
  | consistent | conflict | missing | outside
  deriving DecidableEq, Repr

structure Report where
  status : Status
  amount : Option Int
  deriving DecidableEq, Repr

def unknown : Report := ⟨.missing, none⟩
def outside : Report := ⟨.outside, none⟩

def comparePlan (expected : Int) (plan : Option Int) : Report :=
  match plan with
  | none => ⟨.missing, some expected⟩
  | some p => ⟨if p = expected then .consistent else .conflict, some expected⟩

-- 单项、已全额收款、无其他余额或保管服务，控制权是收入和负债的共享事实。
def advance (paid : Option Int) (control : Option Bool) (plan : Option Int) : Report :=
  match paid, control with
  | some p, some b =>
    if p ≤ 0 then outside
    else if pointOK false b && !(liability b true true true)
      then comparePlan p plan else comparePlan 0 plan
  | _, _ => unknown

-- 补全未知的必要条件。两种极端都给出相同结论时，其他补全也相同。
def possible (other reason marked ready useGoods redirect : Option Bool) (best : Bool) :=
  (other.getD best) && holdChecks (reason.getD best) (marked.getD best)
    (ready.getD best) (useGoods.getD (!best)) (redirect.getD (!best))

def hold (paid : Option Int) (other reason marked ready useGoods redirect : Option Bool)
    (plan : Option Int) : Report :=
  let test := possible other reason marked ready useGoods redirect
  if test true = test false then advance paid (some (test true)) plan else unknown

-- 已独立确定三项分摊。两个商品控制权都已转移，保管金额按履约进度取得。
def splitSale (machine parts service earned plan : Option Int) : Report :=
  match machine, parts, service, earned with
  | some m, some p, some s, some e =>
    if m < 0 ∨ p < 0 ∨ s < 0 ∨ e < 0 ∨ e > s then outside
    else comparePlan (m+p+e) plan
  | _, _, _, _ => unknown

-- 只有通过取得合同的增量成本及收回门槛后才能适用简化选择。
def commission (incremental recover policy : Option Bool) (months : Option Int)
    (expense : Option Bool) : Report :=
  if incremental == some false || recover == some false then outside
  else match incremental, recover, months with
  | some i, some r, some n =>
    if n < 1 ∨ baseAsset (!i) r = false then outside
    else if n ≤ 12 ∧ policy = none then unknown
    else comparePlan (if expenseNow (policy.getD false) n then 1 else 0)
      (expense.map fun b => if b then 1 else 0)
  | _, _, _ => unknown

-- 仅持有并使用且已触发可收回性测试的资产组。
def impairment (book flows fair plan : Option Int) : Report :=
  match book, flows, fair with
  | some b, some u, some f =>
    if b < 0 ∨ f < 0 then outside else comparePlan (loss b u f) plan
  | _, _, _ => unknown

-- 已转移的一项商品，已产生对价权，整笔尚未结清。
-- 1 表示应收款项，0 表示合同资产。未知不等于有条件。
def classifyRight (control settled unconditional planReceivable : Option Bool) : Report :=
  match control, settled, unconditional with
  | some true, some false, some u =>
    let a := contractAsset true false u
    let r := openReceivable false u
    if a == r then outside
    else comparePlan (if r then 1 else 0) (planReceivable.map fun b => if b then 1 else 0)
  | some false, _, _ | _, some true, _ => outside
  | _, _, _ => unknown

end Workbench
