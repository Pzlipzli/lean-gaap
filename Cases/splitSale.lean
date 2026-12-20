import Workbench
open Workbench

def transaction : Report :=
  splitSale
    (some 800000)  -- machine · 机器分摊额
    (some 200000)  -- parts · 备件分摊额
    (some 200000)  -- service · 保管服务分摊额
    (some 0)  -- earned · 保管已履约金额
    (some 1200000)  -- plan · 拟确认收入

#eval transaction
example : transaction = ⟨.conflict, (some 1000000)⟩ := by decide
