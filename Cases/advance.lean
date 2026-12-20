import Workbench
open Workbench

def transaction : Report :=
  advance
    (some 1200000)  -- paid · 全额预收
    (some false)  -- control · 控制权已转移
    (some 1200000)  -- plan · 拟确认收入

#eval transaction
example : transaction = ⟨.conflict, (some 0)⟩ := by decide
