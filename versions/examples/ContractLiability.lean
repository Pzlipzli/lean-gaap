import USGAAP

/-! 仅示范转写格式。此段已登记，实际扩展请复用 Pilot100.advanceLiability。 -/
namespace Formalization.ContractLiability

-- ASC 606-10-45-2 · 合同负债
-- Source: https://storage.fasb.org/ASU%202014-09_Section%20A.pdf#page=48
-- Scope: 历史样本，适用期待核。单一商品与全额对价，排除部分履约和部分结算。四项事实均已核实。
-- Terms: G023, S08, S09, S27
-- Mapping: transferred 表示已转移，paid 表示已付款。未付款时同时检查 unconditional 和 due。结果只表示本模型的列报判断。
def advanceLiability (transferred paid unconditional due : Bool) : Bool :=
  USGAAP.liability transferred paid unconditional due
example : advanceLiability false true false false = true := by decide
example : advanceLiability false false true true = true := by decide
example : advanceLiability false false true false = false := by decide
example : advanceLiability false false false true = false := by decide
example : advanceLiability true true true true = false := by decide

end Formalization.ContractLiability
