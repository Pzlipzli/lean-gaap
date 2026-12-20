import Workbench
open Workbench

def transaction : Report :=
  commission
    (some true)  -- incremental · 仅签约成功才支付
    (some true)  -- recover · 预计可收回
    (some true)  -- policy · 同类合同采用简化
    (some 13)  -- months · 受益期
    (some true)  -- expense · 拟立即费用化

#eval transaction
example : transaction = ⟨.conflict, (some 0)⟩ := by decide
