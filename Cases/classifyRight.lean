import Workbench
open Workbench

def transaction : Report :=
  classifyRight
    (some true)  -- control · 控制权已转移
    (some false)  -- settled · 已全额收款
    (some false)  -- unconditional · 收款权已无条件
    (some true)  -- planReceivable · 拟列应收款项（否为合同资产）

#eval transaction
example : transaction = ⟨.conflict, (some 0)⟩ := by decide
