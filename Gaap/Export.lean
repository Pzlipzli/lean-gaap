import Gaap.Findings
import Lean
open Gaap
namespace Gaap.Experiment

-- 全部生成行来自同一合同、同一截止日。金额为整数万美元。
def row (r : Record) : List Nat :=
  [r.earned.machine, r.earned.parts, r.earned.custody, r.earned.total, r.liability]

-- 在完整二维空间寻找合计核对漏掉的分录，不预先指定相互抵销。
def cross : List (List Nat) := (List.range 21).flatMap fun p =>
  (List.range 21).map fun s =>
    let r : Record := ⟨⟨80,p,s⟩, 120-(80+p+s)⟩
    let ideal := required exampleSplit 0
    row r ++ [(totalsMatch r ideal).toNat,(linesMatch r ideal).toNat]

def blind := cross.filter fun xs => xs[5]? == some 1 && xs[6]? == some 0
theorem blind_count : blind.length = 20 := by decide +kernel

def prices : List (List Nat) := (List.range 31).map fun i =>
  let x := goodsNow 120 100 (10+i)
  let y := serviceLater 120 100 (10+i)
  [i+10,x.num,y.num,x.den]

def unknowns : List (List Nat) := [true,false].flatMap fun ready =>
  [none, some true, some false].map fun flag =>
    let e := {case63 flag with ready := ready}
    [ready.toNat, (flag.map Bool.toNat).getD 2, (verdict e |>.map Bool.toNat).getD 2]

def payload := Lean.Json.mkObj [
  ("basis", Lean.toJson (row (allReleased exampleSplit))),
  ("progress", Lean.toJson ((List.range 21).map fun k => row (required exampleSplit k))),
  ("cross", Lean.toJson cross),
  ("prices", Lean.toJson prices),
  ("control", Lean.toJson unknowns)]
#eval IO.println payload.compress
end Gaap.Experiment
