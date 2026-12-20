import Workbench
open Workbench

def transaction : Report :=
  impairment
    (some 10000000)  -- book · 账面金额
    (some 9990000)  -- flows · 未折现净现金流
    (some 7000000)  -- fair · 公允价值
    (some 3000000)  -- lossPlan · 拟计提减值

#eval transaction
example : transaction = ⟨.consistent, (some 3000000)⟩ := by decide
