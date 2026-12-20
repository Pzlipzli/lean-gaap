import Workbench
open Workbench

def transaction : Report :=
  hold
    (some 900000)  -- paid · 全额预收
    (some true)  -- other · 其他控制权条件满足
    (some true)  -- reason · 代管理由实质成立
    (some true)  -- marked · 货物单独标识
    (some true)  -- ready · 可立即交付
    (some false)  -- useGoods · 卖方可自用
    (some true)  -- redirect · 卖方可改供
    (some 900000)  -- plan · 拟确认收入

#eval transaction
example : transaction = ⟨.conflict, (some 0)⟩ := by decide
