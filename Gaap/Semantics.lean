import USGAAP

/- ASC 606 局部模型。基于 ASU 2014-09 A 的 Example 63，增加教学假设。
   合同有效、全额收款、无退回、无融资影响或其他变动。每份合同独立。
   在机器与备件均已转移的场景中，三项分摊金额由外部提供，均为非负整数。
   控制权判断、分摊依据、履约进度的真实性不由 Lean 决定。 -/
namespace Gaap

-- 25-30 的综合判断与 55-83 的四项附加条件分开。未知改供权不能当成 false。
structure Evidence where
  general : Bool
  reason : Bool
  marked : Bool
  ready : Bool
  canUse : Bool
  canRedirect : Option Bool
  deriving Repr

def partsPass (e : Evidence) (redirect : Bool) : Bool :=
  USGAAP.pointOK false (e.general &&
    USGAAP.holdChecks e.reason e.marked e.ready e.canUse redirect)

-- 只在两种可能的补全得出同一结论时才输出确定值。
def verdict (e : Evidence) : Option Bool :=
  match e.canRedirect with
  | some b => some (partsPass e b)
  | none => if partsPass e false = partsPass e true then some (partsPass e false) else none

def case63 (redirect : Option Bool) : Evidence :=
  ⟨true, true, true, true, false, redirect⟩

-- ASC 606-10-55-411 至 413。三个金额均指分摊后金额，不是合同报价或单独售价。
structure Split where
  machine : Nat
  parts : Nat
  custody : Nat
  deriving DecidableEq, Repr

def Split.total (x : Split) := x.machine + x.parts + x.custody
structure Record where
  earned : Split
  liability : Nat
  deriving DecidableEq, Repr

-- 本函数仅在两项商品已转移且保管义务独立时使用。
-- earnedService 是根据已履行服务计算的累计收入，由调用方限制在分摊金额以内。
def required (x : Split) (earnedService : Nat) : Record :=
  ⟨⟨x.machine, x.parts, earnedService⟩, x.custody - earnedService⟩

-- 对照一。把两项商品的转移误用为整份合同的结束，属于刻意构造的错误实现。
def allReleased (x : Split) : Record := ⟨x, 0⟩

-- 对照二。甚至知道了正确的合计收入和负债，仍然只看总数。
def totalsMatch (a b : Record) : Bool :=
  a.earned.total == b.earned.total && a.liability == b.liability

-- 修订检查。先按履约义务对齐再比金额，假定原始证据和分摊已独立核实。
def linesMatch (a b : Record) : Bool :=
  a.earned.machine == b.earned.machine && a.earned.parts == b.earned.parts &&
  a.earned.custody == b.earned.custody && a.liability == b.liability

-- 反例族。备件少记 d，保管多记 d。用于制造测试样本，不是可选政策。
def offsetEntry (x : Split) (d : Nat) : Record :=
  ⟨⟨x.machine, x.parts - d, d⟩, x.custody⟩

-- 32-28 至 33。固定对价，适用相对单独售价法，无折扣或可变对价特殊分摊。
-- 商品已转移、服务尚未开始。使用自然数分子分母，不对个别金额取整。
structure Amount where
  num : Nat
  den : Nat
  deriving Repr

def goodsNow (price goodsSSP serviceSSP : Nat) : Amount :=
  ⟨price * goodsSSP, goodsSSP + serviceSSP⟩
def serviceLater (price goodsSSP serviceSSP : Nat) : Amount :=
  ⟨price * serviceSSP, goodsSSP + serviceSSP⟩
def larger (a b : Amount) : Prop := a.num * b.den > b.num * a.den

def exampleSplit : Split := ⟨80, 20, 20⟩
end Gaap
