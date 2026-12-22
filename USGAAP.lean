import Std

/- 美国企业会计准则局部模型。输入为已查明的事实，未知不能填 false。
   R01–R06 假定存在 ASC 606 范围内的有效客户合同。R07–R09 只处理取得合同的成本。
   R10 为已触发测试的持有并使用的长期资产。详见同目录逐条说明。 -/
namespace USGAAP

-- R01  ASC 606-10-25-9：给定两份合同，是否必须按该段合并？
def combine (near sameOrRelated packageDeal linkedPrice singlePO : Bool) : Bool :=
  near && sameOrRelated && (packageDeal || linkedPrice || singlePO)

-- R02  ASC 606-10-25-19：所承诺的商品或服务是否可明确区分？
def distinct (alone withAvailable separatePromise : Bool) : Bool :=
  (alone || withAvailable) && separatePromise

-- R03  ASC 606-10-25-27：一项履约义务是否在一段时间内履行？
def overTime (simultaneous controlsWIP noAlt rightToDate : Bool) : Bool :=
  simultaneous || controlsWIP || (noAlt && rightToDate)

-- R04  ASC 606-10-25-23,24,30：截至报告日，时点法商品的确认条件。
-- 第一个参数来自 R03。false 结果不否定时段法收入。
def pointOK (isOverTime controlPassed : Bool) : Bool :=
  !isOverTime && controlPassed

-- R05  ASC 606-10-55-83：售后代管的四项额外必要条件，不能单独推出控制权。
def holdChecks (substantive identified ready canUse canRedirect : Bool) : Bool :=
  substantive && identified && ready && !canUse && !canRedirect

-- R06  ASC 606-10-45-2：单一、全额、无部分履约的合同，测试报告日状态。
def liability (transferred paid unconditional due : Bool) : Bool :=
  !transferred && (paid || (unconditional && due))

-- R07  ASC 340-40-25-1,2：简化前的资产确认门槛，仅限为取得该合同而发生的成本。
def baseAsset (incurredWithoutWin expectRecovery : Bool) : Bool :=
  !incurredWithoutWin && expectRecovery

-- R08  ASC 340-40-25-4：对已符合 R07 的成本，固定政策下是否发生时费用化？
-- n 为原本应摊销的正整月数。非正数不属于本模型的输入域。
def expenseNow (elected : Bool) (n : Int) : Bool :=
  elected && decide (n ≤ 12)

-- R09  ASC 340-40-35-1：限定一项均匀转移的服务。累计摊销额 × n。
-- n ≥ 1，m ≥ 0，c 为已资本化的成本，无估计变更、减值或其他受益合同。
def amortNum (c n m : Int) : Int :=
  min m n * c

-- R10  ASC 360-10-35-17：输入为测试日账面额、使用及最终处置的未折现
-- 预计净现金流量之和、公允价值。资产组划分、测试触发、估计合规均为前提。
def loss (book flows fair : Int) : Int :=
  if book > flows ∧ book > fair then book - fair else 0

-- R11  ASC 606-10-45-3：一项商品、同一笔全额对价。转移后有对价权，
-- 未收到的款项若仍附有时间以外的条件，列为合同资产。排除部分结算。
def contractAsset (transferred paid unconditional : Bool) : Bool :=
  transferred && !paid && !unconditional

-- R12  ASC 606-10-45-4：只判别该笔未结清款项的列报，不计算减值。
def openReceivable (paid unconditional : Bool) : Bool :=
  !paid && unconditional

-- R13  ASC 340-40-25-3：是否由这一款要求发生时费用化。
-- 例外只排除该要求，不能据此推导资本化。
def expenseRegardless (incurredWithoutWin chargeRegardless : Bool) : Bool :=
  incurredWithoutWin && !chargeRegardless

-- 每条至少一组正反或边界检验。
example : contractAsset true false false = true ∧ contractAsset true false true = false := by decide
example : openReceivable false true = true ∧ openReceivable true true = false := by decide
example : expenseRegardless true false = true ∧ expenseRegardless true true = false := by decide
example : combine true true false true false = true ∧
    combine false true false true false = false := by decide
example : distinct false true true = true ∧ distinct true true false = false := by decide
example : overTime false false true true = true ∧
    overTime false false true false = false := by decide
example : pointOK false true = true ∧ pointOK true true = false := by decide
example : holdChecks true true true false false = true ∧
    holdChecks true true true false true = false := by decide
example : liability false false true true = true ∧
    liability false false true false = false ∧ liability true true true true = false := by decide
example : baseAsset false true = true ∧ baseAsset true true = false := by decide
example : expenseNow true 12 = true ∧ expenseNow true 13 = false ∧
    expenseNow false 12 = false := by decide
example : amortNum 120 12 3 = 12 * 30 ∧ amortNum 120 12 15 = 12 * 120 := by decide
example : loss 1000 999 700 = 300 ∧ loss 1000 1000 700 = 0 ∧
    loss 1000 999 1001 = 0 := by decide

-- A. 假定企业已全额收款，声称在本期转出全部合同负债确认商品收入。
-- 非时段法、单一商品、无单独保管服务。其余条件取最有利值，独立改变转售能力。
-- generalOK 仅表示一般控制权分析未发现其他障碍。
def heldSale (generalOK canRedirect : Bool) : Bool :=
  pointOK (overTime false false false false)
    (generalOK && holdChecks true true true false canRedirect)

def holdScan : List Bool :=
  [false, true].filter fun redirect =>
    let ok := heldSale true redirect
    !ok && liability ok true true true

#eval ("A: incompatible release, canRedirect =", holdScan)
theorem holdResult : holdScan = [true] := by decide

theorem redirectBlocks (g : Bool) :
    heldSale g true = false ∧ liability (heldSale g true) true true true = true := by
  cases g <;> decide

-- B. 合成试验：固定政策、总价、佣金，均匀服务恰与佣金受益期一致。
-- 对不符合 R07 的输入不作会计推断。下式以类型参数要求先提供合格证明。
def contribution (wouldPay recover elected : Bool) (_q : baseAsset wouldPay recover = true)
    (t c n m : Int) : Int :=
  min m n * t - (if expenseNow elected n then n * c else amortNum c n m)

-- 已证实只在签约时付佣金且预计能收回。返回累计贡献 × n。
def profitNum (e : Bool) (t c n m : Int) : Int :=
  contribution false true e (by decide) t c n m

-- 正分母交叉相乘，不舍入。扫描 1→2 到 59→60 月，未指定断点。
def rises (e : Bool) (t c n : Int) : Prop :=
  profitNum e t c n 1 * (n + 1) < profitNum e t c (n + 1) 1 * n
instance (e : Bool) (t c n : Int) : Decidable (rises e t c n) := by
  unfold rises
  infer_instance
def termScan (e : Bool) (t c : Int) : List Nat :=
  (List.range 60).filter fun n => 0 < n && decide (rises e t c n)
#eval ("B: with election / without", termScan true 1560 156, termScan false 1560 156)
theorem termResult : termScan true 1560 156 = [12] ∧ termScan false 1560 156 = [] := by
  decide

theorem monthOne (e : Bool) (t c n : Int) (hn : 1 ≤ n) :
    profitNum e t c n 1 = if e = true ∧ n ≤ 12 then t - n*c else t - c := by
  have h : min 1 n = 1 := by omega
  simp [profitNum, contribution, expenseNow, amortNum, h]
  split <;> rfl

-- 正整月全域证明，非仅 59 对。t 为总收入，c 为佣金。
theorem exactBoundary (e : Bool) (t c n : Int) (hn : 1 ≤ n) (_ht : 0 < t)
    (_hc : 0 ≤ c) (hct : c ≤ t) :
    rises e t c n ↔ e = true ∧ n = 12 ∧ t < 144 * c := by
  unfold rises
  rw [monthOne e t c n hn, monthOne e t c (n+1) (by omega)]
  cases e
  · simp [Int.mul_add] <;> omega
  by_cases a : n = 12
  · subst n
    simp <;> omega
  by_cases b : n < 12
  · have d : n + 1 ≤ 12 := by omega
    have f : n ≤ 12 := by omega
    have k := Int.mul_comm c n
    simp [d, f, a, Int.mul_add, Int.add_mul, Int.sub_mul] <;> omega
  · have d : ¬ n + 1 ≤ 12 := by omega
    have f : ¬ n ≤ 12 := by omega
    simp [d, f, a, Int.mul_add] <;> omega

theorem illustration :
    profitNum true 1560 156 12 1 = 12 * (-26) ∧ profitNum true 1560 156 13 1 = 13 * 108 ∧
    profitNum false 1560 156 12 1 = 12 * 117 ∧ profitNum false 1560 156 13 1 = 13 * 108 := by
  decide
theorem lifetime (e : Bool) (t c n : Int) :
    profitNum e t c n n = n * (t - c) := by
  simp [profitNum, contribution, amortNum, Int.mul_sub]

-- C. 全部 0→1 到 1499→1500，搜索预测每增加 1 而减值损失减少超过 1 的点。
def flowScan (book fair : Int) : List Nat :=
  (List.range 1500).filter fun u =>
    decide (loss book u fair - loss book (Int.ofNat u + 1) fair > 1)
#eval ("C: loss drop > 1, from flows =", flowScan 1000 700)
#eval ("C: control fair = book", flowScan 1000 1000)
set_option maxRecDepth 10000 in
set_option maxHeartbeats 2000000 in
theorem flowResult : flowScan 1000 700 = [999] ∧ flowScan 1000 1000 = [] := by
  decide

theorem exactJump (b u f : Int) :
    loss b u f - loss b (u + 1) f =
      if u + 1 = b ∧ f < b then b - f else 0 := by
  unfold loss
  split <;> split <;> split <;> omega

theorem flipsProfit (b u f p : Int) :
    (p - loss b u f < 0 ∧ 0 < p - loss b (u + 1) f) ↔
    u + 1 = b ∧ 0 < p ∧ p < b - f := by
  unfold loss
  split <;> split <;> omega

#eval ("C: profit before tax at flows 999 / 1000", 120 - loss 1000 999 700, 120 - loss 1000 1000 700)
#print axioms redirectBlocks
#print axioms exactBoundary
#print axioms lifetime
#print axioms exactJump
#print axioms flipsProfit
end USGAAP
