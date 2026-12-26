import Pilot100.Rules

namespace Discovery

-- 606-10-25-1 / approved
theorem partition_contractGate_approved :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate false x0 x1 x2 x3 x4) && (Pilot100.contractGate true x0 x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate false x0 x1 x2 x3 x4) && !(Pilot100.contractGate true x0 x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-1 / committed
theorem partition_contractGate_committed :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate x0 false x1 x2 x3 x4) && (Pilot100.contractGate x0 true x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate x0 false x1 x2 x3 x4) && !(Pilot100.contractGate x0 true x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-1 / rights
theorem partition_contractGate_rights :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate x0 x1 false x2 x3 x4) && (Pilot100.contractGate x0 x1 true x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate x0 x1 false x2 x3 x4) && !(Pilot100.contractGate x0 x1 true x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-1 / terms
theorem partition_contractGate_terms :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate x0 x1 x2 false x3 x4) && (Pilot100.contractGate x0 x1 x2 true x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate x0 x1 x2 false x3 x4) && !(Pilot100.contractGate x0 x1 x2 true x3 x4) then 1 else 0)) := by decide

-- 606-10-25-1 / substance
theorem partition_contractGate_substance :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate x0 x1 x2 x3 false x4) && (Pilot100.contractGate x0 x1 x2 x3 true x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate x0 x1 x2 x3 false x4) && !(Pilot100.contractGate x0 x1 x2 x3 true x4) then 1 else 0)) := by decide

-- 606-10-25-1 / probable
theorem partition_contractGate_probable :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.contractGate x0 x1 x2 x3 x4 false) && (Pilot100.contractGate x0 x1 x2 x3 x4 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contractGate x0 x1 x2 x3 x4 false) && !(Pilot100.contractGate x0 x1 x2 x3 x4 true) then 1 else 0)) := by decide

-- 606-10-25-2
theorem intervals_enforceableAgreement_00 (n : Nat) :
    Pilot100.enforceableAgreement n false false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.enforceableAgreement, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-2
theorem intervals_enforceableAgreement_01 (n : Nat) :
    Pilot100.enforceableAgreement n false true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.enforceableAgreement, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-2
theorem intervals_enforceableAgreement_10 (n : Nat) :
    Pilot100.enforceableAgreement n true false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.enforceableAgreement, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-2
theorem intervals_enforceableAgreement_11 (n : Nat) :
    Pilot100.enforceableAgreement n true true = (if n < (2) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.enforceableAgreement, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-4 / allMayExit
theorem partition_excludedUnperformed_allMayExit :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.excludedUnperformed false x0 x1 x2) && (Pilot100.excludedUnperformed true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.excludedUnperformed false x0 x1 x2) && !(Pilot100.excludedUnperformed true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-25-4 / transferred
theorem partition_excludedUnperformed_transferred :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.excludedUnperformed x0 false x1 x2) && (Pilot100.excludedUnperformed x0 true x1 x2) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.excludedUnperformed x0 false x1 x2) && !(Pilot100.excludedUnperformed x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-25-4 / received
theorem partition_excludedUnperformed_received :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.excludedUnperformed x0 x1 false x2) && (Pilot100.excludedUnperformed x0 x1 true x2) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.excludedUnperformed x0 x1 false x2) && !(Pilot100.excludedUnperformed x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-25-4 / entitled
theorem partition_excludedUnperformed_entitled :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.excludedUnperformed x0 x1 x2 false) && (Pilot100.excludedUnperformed x0 x1 x2 true) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.excludedUnperformed x0 x1 x2 false) && !(Pilot100.excludedUnperformed x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-25-5 / passedInitially
theorem partition_noReassessment_passedInitially :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.noReassessment false x0) && (Pilot100.noReassessment true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.noReassessment false x0) && !(Pilot100.noReassessment true x0) then 1 else 0)) := by decide

-- 606-10-25-5 / significantSignal
theorem partition_noReassessment_significantSignal :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.noReassessment x0 false) && (Pilot100.noReassessment x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.noReassessment x0 false) && !(Pilot100.noReassessment x0 true) then 1 else 0)) := by decide

-- 606-10-25-6 / failedPreviously
theorem partition_keepAssessing_failedPreviously :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.keepAssessing false x0) && (Pilot100.keepAssessing true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.keepAssessing false x0) && !(Pilot100.keepAssessing true x0) then 1 else 0)) := by decide

-- 606-10-25-6 / qualifiesNow
theorem partition_keepAssessing_qualifiesNow :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.keepAssessing x0 false) && (Pilot100.keepAssessing x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.keepAssessing x0 false) && !(Pilot100.keepAssessing x0 true) then 1 else 0)) := by decide

-- 606-10-25-7 / nonrefundable
theorem partition_failedContractRevenue_nonrefundable :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if !x0 && x2 then (1 : Nat) else 0) + (if x0 && !x1 && !x2 && x3 && x4 then (1 : Nat) else 0) + (if x0 && !x1 && x2 then (1 : Nat) else 0) + (if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue false x0 x1 x2 x3 x4) && (Pilot100.failedContractRevenue true x0 x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue false x0 x1 x2 x3 x4) && !(Pilot100.failedContractRevenue true x0 x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-7 / noMore
theorem partition_failedContractRevenue_noMore :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && !x1 && !x2 && x3 && x4 then (1 : Nat) else 0) + (if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue x0 false x1 x2 x3 x4) && (Pilot100.failedContractRevenue x0 true x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue x0 false x1 x2 x3 x4) && !(Pilot100.failedContractRevenue x0 true x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-7 / nearlyAll
theorem partition_failedContractRevenue_nearlyAll :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue x0 x1 false x2 x3 x4) && (Pilot100.failedContractRevenue x0 x1 true x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue x0 x1 false x2 x3 x4) && !(Pilot100.failedContractRevenue x0 x1 true x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-25-7 / terminated
theorem partition_failedContractRevenue_terminated :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue x0 x1 x2 false x3 x4) && (Pilot100.failedContractRevenue x0 x1 x2 true x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue x0 x1 x2 false x3 x4) && !(Pilot100.failedContractRevenue x0 x1 x2 true x3 x4) then 1 else 0)) := by decide

-- 606-10-25-7 / control
theorem partition_failedContractRevenue_control :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && !x2 && !x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue x0 x1 x2 x3 false x4) && (Pilot100.failedContractRevenue x0 x1 x2 x3 true x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue x0 x1 x2 x3 false x4) && !(Pilot100.failedContractRevenue x0 x1 x2 x3 true x4) then 1 else 0)) := by decide

-- 606-10-25-7 / stopped
theorem partition_failedContractRevenue_stopped :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && !x2 && !x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.failedContractRevenue x0 x1 x2 x3 x4 false) && (Pilot100.failedContractRevenue x0 x1 x2 x3 x4 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.failedContractRevenue x0 x1 x2 x3 x4 false) && !(Pilot100.failedContractRevenue x0 x1 x2 x3 x4 true) then 1 else 0)) := by decide

-- 606-10-25-9 / near
theorem partition_combineContracts_near :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) + (if x0 && !x1 && x2 then (1 : Nat) else 0) + (if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.combineContracts false x0 x1 x2 x3) && (Pilot100.combineContracts true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.combineContracts false x0 x1 x2 x3) && !(Pilot100.combineContracts true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-25-9 / related
theorem partition_combineContracts_related :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) + (if x0 && !x1 && x2 then (1 : Nat) else 0) + (if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.combineContracts x0 false x1 x2 x3) && (Pilot100.combineContracts x0 true x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.combineContracts x0 false x1 x2 x3) && !(Pilot100.combineContracts x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-25-9 / package
theorem partition_combineContracts_package :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.combineContracts x0 x1 false x2 x3) && (Pilot100.combineContracts x0 x1 true x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.combineContracts x0 x1 false x2 x3) && !(Pilot100.combineContracts x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 606-10-25-9 / linked
theorem partition_combineContracts_linked :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.combineContracts x0 x1 x2 false x3) && (Pilot100.combineContracts x0 x1 x2 true x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.combineContracts x0 x1 x2 false x3) && !(Pilot100.combineContracts x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 606-10-25-9 / single
theorem partition_combineContracts_single :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.combineContracts x0 x1 x2 x3 false) && (Pilot100.combineContracts x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.combineContracts x0 x1 x2 x3 false) && !(Pilot100.combineContracts x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 606-10-25-10 / approved
theorem partition_modification_approved :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && !x1 && x2 then (1 : Nat) else 0) + (if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.modification false x0 x1 x2) && (Pilot100.modification true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.modification false x0 x1 x2) && !(Pilot100.modification true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-25-10 / changesRights
theorem partition_modification_changesRights :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && !x1 && x2 then (1 : Nat) else 0) + (if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.modification x0 false x1 x2) && (Pilot100.modification x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.modification x0 false x1 x2) && !(Pilot100.modification x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-25-10 / scope
theorem partition_modification_scope :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.modification x0 x1 false x2) && (Pilot100.modification x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.modification x0 x1 false x2) && !(Pilot100.modification x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-25-10 / price
theorem partition_modification_price :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.modification x0 x1 x2 false) && (Pilot100.modification x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.modification x0 x1 x2 false) && !(Pilot100.modification x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-25-11 / scopeApproved
theorem partition_estimateChange_scopeApproved :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.estimateChange false x0) && (Pilot100.estimateChange true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.estimateChange false x0) && !(Pilot100.estimateChange true x0) then 1 else 0)) := by decide

-- 606-10-25-11 / priceAgreed
theorem partition_estimateChange_priceAgreed :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.estimateChange x0 false) && (Pilot100.estimateChange x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.estimateChange x0 false) && !(Pilot100.estimateChange x0 true) then 1 else 0)) := by decide

-- 606-10-25-12 / added
theorem partition_separateChange_added :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.separateChange false x0 x1) && (Pilot100.separateChange true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.separateChange false x0 x1) && !(Pilot100.separateChange true x0 x1) then 1 else 0)) := by decide

-- 606-10-25-12 / distinctGoods
theorem partition_separateChange_distinctGoods :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.separateChange x0 false x1) && (Pilot100.separateChange x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.separateChange x0 false x1) && !(Pilot100.separateChange x0 true x1) then 1 else 0)) := by decide

-- 606-10-25-12 / priceReflectsSSP
theorem partition_separateChange_priceReflectsSSP :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.separateChange x0 x1 false) && (Pilot100.separateChange x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.separateChange x0 x1 false) && !(Pilot100.separateChange x0 x1 true) then 1 else 0)) := by decide

-- 606-10-25-14 / distinctUnit
theorem partition_obligationUnit_distinctUnit :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) + (if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.obligationUnit false x0 x1 x2) && (Pilot100.obligationUnit true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.obligationUnit false x0 x1 x2) && !(Pilot100.obligationUnit true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-25-14 / seriesDistinct
theorem partition_obligationUnit_seriesDistinct :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.obligationUnit x0 false x1 x2) && (Pilot100.obligationUnit x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.obligationUnit x0 false x1 x2) && !(Pilot100.obligationUnit x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-25-14 / similar
theorem partition_obligationUnit_similar :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.obligationUnit x0 x1 false x2) && (Pilot100.obligationUnit x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.obligationUnit x0 x1 false x2) && !(Pilot100.obligationUnit x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-25-14 / samePattern
theorem partition_obligationUnit_samePattern :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.obligationUnit x0 x1 x2 false) && (Pilot100.obligationUnit x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.obligationUnit x0 x1 x2 false) && !(Pilot100.obligationUnit x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-25-15 / eachOverTime
theorem partition_seriesPattern_eachOverTime :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.seriesPattern false x0) && (Pilot100.seriesPattern true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.seriesPattern false x0) && !(Pilot100.seriesPattern true x0) then 1 else 0)) := by decide

-- 606-10-25-15 / sameMethod
theorem partition_seriesPattern_sameMethod :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.seriesPattern x0 false) && (Pilot100.seriesPattern x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.seriesPattern x0 false) && !(Pilot100.seriesPattern x0 true) then 1 else 0)) := by decide

-- 606-10-25-16 / express
theorem partition_promised_express :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 then (1 : Nat) else 0) + (if !x0 && !x1 && x2 && !x3 then (1 : Nat) else 0) + (if !x0 && x1 && !x3 then (1 : Nat) else 0) + (if x0 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.promised false x0 x1 x2 x3) && (Pilot100.promised true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.promised false x0 x1 x2 x3) && !(Pilot100.promised true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-25-16 / practice
theorem partition_promised_practice :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) = (if !(Pilot100.promised x0 false x1 x2 x3) && (Pilot100.promised x0 true x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.promised x0 false x1 x2 x3) && !(Pilot100.promised x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-25-16 / policy
theorem partition_promised_policy :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) = (if !(Pilot100.promised x0 x1 false x2 x3) && (Pilot100.promised x0 x1 true x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.promised x0 x1 false x2 x3) && !(Pilot100.promised x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 606-10-25-16 / statement
theorem partition_promised_statement :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) = (if !(Pilot100.promised x0 x1 x2 false x3) && (Pilot100.promised x0 x1 x2 true x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.promised x0 x1 x2 false x3) && !(Pilot100.promised x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 606-10-25-16 / expectation
theorem partition_promised_expectation :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && x3 then (1 : Nat) else 0) + (if !x0 && !x1 && x2 then (1 : Nat) else 0) + (if !x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.promised x0 x1 x2 x3 false) && (Pilot100.promised x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.promised x0 x1 x2 x3 false) && !(Pilot100.promised x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 606-10-25-16B / purchaseOption
theorem partition_blockedRelief_purchaseOption :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.blockedRelief false x0) && (Pilot100.blockedRelief true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.blockedRelief false x0) && !(Pilot100.blockedRelief true x0) then 1 else 0)) := by decide

-- 606-10-25-16B / materialRight
theorem partition_blockedRelief_materialRight :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.blockedRelief x0 false) && (Pilot100.blockedRelief x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.blockedRelief x0 false) && !(Pilot100.blockedRelief x0 true) then 1 else 0)) := by decide

-- 606-10-25-17 / required
theorem partition_excludeSetup_required :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.excludeSetup false x0) && (Pilot100.excludeSetup true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.excludeSetup false x0) && !(Pilot100.excludeSetup true x0) then 1 else 0)) := by decide

-- 606-10-25-17 / transfers
theorem partition_excludeSetup_transfers :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.excludeSetup x0 false) && (Pilot100.excludeSetup x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.excludeSetup x0 false) && !(Pilot100.excludeSetup x0 true) then 1 else 0)) := by decide

-- 606-10-25-18 / standby
theorem partition_listedPromise_standby :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) + (if !x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.listedPromise false x0 x1 x2) && (Pilot100.listedPromise true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.listedPromise false x0 x1 x2) && !(Pilot100.listedPromise true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-25-18 / arranging
theorem partition_listedPromise_arranging :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) + (if !x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.listedPromise x0 false x1 x2) && (Pilot100.listedPromise x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.listedPromise x0 false x1 x2) && !(Pilot100.listedPromise x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-25-18 / optionOffered
theorem partition_listedPromise_optionOffered :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.listedPromise x0 x1 false x2) && (Pilot100.listedPromise x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.listedPromise x0 x1 false x2) && !(Pilot100.listedPromise x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-25-18 / materialRight
theorem partition_listedPromise_materialRight :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.listedPromise x0 x1 x2 false) && (Pilot100.listedPromise x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.listedPromise x0 x1 x2 false) && !(Pilot100.listedPromise x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-25-18A / shipping
theorem partition_preControlFulfillment_shipping :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.preControlFulfillment false x0) && (Pilot100.preControlFulfillment true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.preControlFulfillment false x0) && !(Pilot100.preControlFulfillment true x0) then 1 else 0)) := by decide

-- 606-10-25-18A / beforeControl
theorem partition_preControlFulfillment_beforeControl :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.preControlFulfillment x0 false) && (Pilot100.preControlFulfillment x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.preControlFulfillment x0 false) && !(Pilot100.preControlFulfillment x0 true) then 1 else 0)) := by decide

-- 606-10-25-19 / alone
theorem partition_distinctItem_alone :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.distinctItem false x0 x1) && (Pilot100.distinctItem true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.distinctItem false x0 x1) && !(Pilot100.distinctItem true x0 x1) then 1 else 0)) := by decide

-- 606-10-25-19 / withResources
theorem partition_distinctItem_withResources :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.distinctItem x0 false x1) && (Pilot100.distinctItem x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.distinctItem x0 false x1) && !(Pilot100.distinctItem x0 true x1) then 1 else 0)) := by decide

-- 606-10-25-19 / separate
theorem partition_distinctItem_separate :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) + (if x0 then (1 : Nat) else 0) = (if !(Pilot100.distinctItem x0 x1 false) && (Pilot100.distinctItem x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.distinctItem x0 x1 false) && !(Pilot100.distinctItem x0 x1 true) then 1 else 0)) := by decide

-- 606-10-25-20 / soldHere
theorem partition_availableResource_soldHere :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.availableResource false x0 x1) && (Pilot100.availableResource true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.availableResource false x0 x1) && !(Pilot100.availableResource true x0 x1) then 1 else 0)) := by decide

-- 606-10-25-20 / soldElsewhere
theorem partition_availableResource_soldElsewhere :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.availableResource x0 false x1) && (Pilot100.availableResource x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.availableResource x0 false x1) && !(Pilot100.availableResource x0 true x1) then 1 else 0)) := by decide

-- 606-10-25-20 / alreadyHeld
theorem partition_availableResource_alreadyHeld :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.availableResource x0 x1 false) && (Pilot100.availableResource x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.availableResource x0 x1 false) && !(Pilot100.availableResource x0 x1 true) then 1 else 0)) := by decide

-- 606-10-25-21 / integrated
theorem partition_integrationSignal_integrated :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.integrationSignal false x0 x1) && (Pilot100.integrationSignal true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.integrationSignal false x0 x1) && !(Pilot100.integrationSignal true x0 x1) then 1 else 0)) := by decide

-- 606-10-25-21 / customized
theorem partition_integrationSignal_customized :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.integrationSignal x0 false x1) && (Pilot100.integrationSignal x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.integrationSignal x0 false x1) && !(Pilot100.integrationSignal x0 true x1) then 1 else 0)) := by decide

-- 606-10-25-21 / interdependent
theorem partition_integrationSignal_interdependent :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.integrationSignal x0 x1 false) && (Pilot100.integrationSignal x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.integrationSignal x0 x1 false) && !(Pilot100.integrationSignal x0 x1 true) then 1 else 0)) := by decide

theorem optional_pointBasis_0 : Pilot100.pointBasis none = none := by decide

theorem optional_pointBasis_1 : Pilot100.pointBasis (some false) = some true := by decide

theorem optional_pointBasis_2 : Pilot100.pointBasis (some true) = some false := by decide

-- 606-10-25-25 / directUse
theorem partition_controlAbilities_directUse :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.controlAbilities false x0) && (Pilot100.controlAbilities true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.controlAbilities false x0) && !(Pilot100.controlAbilities true x0) then 1 else 0)) := by decide

-- 606-10-25-25 / getBenefits
theorem partition_controlAbilities_getBenefits :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.controlAbilities x0 false) && (Pilot100.controlAbilities x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.controlAbilities x0 false) && !(Pilot100.controlAbilities x0 true) then 1 else 0)) := by decide

-- 606-10-25-26 / agreement
theorem partition_missingBuybackReview_agreement :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.missingBuybackReview false x0) && (Pilot100.missingBuybackReview true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.missingBuybackReview false x0) && !(Pilot100.missingBuybackReview true x0) then 1 else 0)) := by decide

-- 606-10-25-26 / reviewed
theorem partition_missingBuybackReview_reviewed :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.missingBuybackReview x0 false) && (Pilot100.missingBuybackReview x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.missingBuybackReview x0 false) && !(Pilot100.missingBuybackReview x0 true) then 1 else 0)) := by decide

-- 606-10-25-27 / consumes
theorem partition_overTimeGate_consumes :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) + (if !x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.overTimeGate false x0 x1 x2) && (Pilot100.overTimeGate true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.overTimeGate false x0 x1 x2) && !(Pilot100.overTimeGate true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-25-27 / controlsWIP
theorem partition_overTimeGate_controlsWIP :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) + (if !x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.overTimeGate x0 false x1 x2) && (Pilot100.overTimeGate x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.overTimeGate x0 false x1 x2) && !(Pilot100.overTimeGate x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-25-27 / noAlternative
theorem partition_overTimeGate_noAlternative :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.overTimeGate x0 x1 false x2) && (Pilot100.overTimeGate x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.overTimeGate x0 x1 false x2) && !(Pilot100.overTimeGate x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-25-27 / rightToDate
theorem partition_overTimeGate_rightToDate :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.overTimeGate x0 x1 x2 false) && (Pilot100.overTimeGate x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.overTimeGate x0 x1 x2 false) && !(Pilot100.overTimeGate x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-25-28 / contractRestriction
theorem partition_noAlternativeUse_contractRestriction :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.noAlternativeUse false x0) && (Pilot100.noAlternativeUse true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.noAlternativeUse false x0) && !(Pilot100.noAlternativeUse true x0) then 1 else 0)) := by decide

-- 606-10-25-28 / practicalLimit
theorem partition_noAlternativeUse_practicalLimit :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.noAlternativeUse x0 false) && (Pilot100.noAlternativeUse x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.noAlternativeUse x0 false) && !(Pilot100.noAlternativeUse x0 true) then 1 else 0)) := by decide

-- 606-10-25-29 / enforceable
theorem partition_paymentRight_enforceable :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.paymentRight false x0) && (Pilot100.paymentRight true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.paymentRight false x0) && !(Pilot100.paymentRight true x0) then 1 else 0)) := by decide

-- 606-10-25-29 / adequateThroughout
theorem partition_paymentRight_adequateThroughout :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.paymentRight x0 false) && (Pilot100.paymentRight x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.paymentRight x0 false) && !(Pilot100.paymentRight x0 true) then 1 else 0)) := by decide

-- 606-10-25-30 / overTime
theorem partition_pointTransfer_overTime :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.pointTransfer false x0) && (Pilot100.pointTransfer true x0) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.pointTransfer false x0) && !(Pilot100.pointTransfer true x0) then 1 else 0)) := by decide

-- 606-10-25-30 / controlPassed
theorem partition_pointTransfer_controlPassed :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.pointTransfer x0 false) && (Pilot100.pointTransfer x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.pointTransfer x0 false) && !(Pilot100.pointTransfer x0 true) then 1 else 0)) := by decide

-- 606-10-25-32
theorem intervals_progressPolicy_00 (n : Nat) :
    Pilot100.progressPolicy n false false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.progressPolicy, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-32
theorem intervals_progressPolicy_01 (n : Nat) :
    Pilot100.progressPolicy n false true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.progressPolicy, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-32
theorem intervals_progressPolicy_10 (n : Nat) :
    Pilot100.progressPolicy n true false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.progressPolicy, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-32
theorem intervals_progressPolicy_11 (n : Nat) :
    Pilot100.progressPolicy n true true = (if n < (1) then false else if n < (2) then true else false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.progressPolicy, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-25-33 / inputOrOutput
theorem partition_methodReviewGap_inputOrOutput :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.methodReviewGap false x0) && (Pilot100.methodReviewGap true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.methodReviewGap false x0) && !(Pilot100.methodReviewGap true x0) then 1 else 0)) := by decide

-- 606-10-25-33 / natureConsidered
theorem partition_methodReviewGap_natureConsidered :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.methodReviewGap x0 false) && (Pilot100.methodReviewGap x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.methodReviewGap x0 false) && !(Pilot100.methodReviewGap x0 true) then 1 else 0)) := by decide

-- 606-10-25-35 / outcomeChanged
theorem partition_estimateGap_outcomeChanged :
    ∀ x0 x1 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.estimateGap false x0 x1) && (Pilot100.estimateGap true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.estimateGap false x0 x1) && !(Pilot100.estimateGap true x0 x1) then 1 else 0)) := by decide

-- 606-10-25-35 / updated
theorem partition_estimateGap_updated :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.estimateGap x0 false x1) && (Pilot100.estimateGap x0 true x1) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.estimateGap x0 false x1) && !(Pilot100.estimateGap x0 true x1) then 1 else 0)) := by decide

-- 606-10-25-35 / asEstimate
theorem partition_estimateGap_asEstimate :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.estimateGap x0 x1 false) && (Pilot100.estimateGap x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.estimateGap x0 x1 false) && !(Pilot100.estimateGap x0 x1 true) then 1 else 0)) := by decide

-- 606-10-25-36 / reliable
theorem partition_blockProgressMethod_reliable :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.blockProgressMethod false x0) && (Pilot100.blockProgressMethod true x0) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.blockProgressMethod false x0) && !(Pilot100.blockProgressMethod true x0) then 1 else 0)) := by decide

-- 606-10-25-36 / reasonable
theorem partition_blockProgressMethod_reasonable :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.blockProgressMethod x0 false) && (Pilot100.blockProgressMethod x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.blockProgressMethod x0 false) && !(Pilot100.blockProgressMethod x0 true) then 1 else 0)) := by decide

-- 606-10-32-2A / elected
theorem partition_taxElection_elected :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && !x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.taxElection false x0 x1 x2 x3 x4) && (Pilot100.taxElection true x0 x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.taxElection false x0 x1 x2 x3 x4) && !(Pilot100.taxElection true x0 x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-2A / government
theorem partition_taxElection_government :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && !x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.taxElection x0 false x1 x2 x3 x4) && (Pilot100.taxElection x0 true x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.taxElection x0 false x1 x2 x3 x4) && !(Pilot100.taxElection x0 true x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-2A / concurrentSpecific
theorem partition_taxElection_concurrentSpecific :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && !x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.taxElection x0 x1 false x2 x3 x4) && (Pilot100.taxElection x0 x1 true x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.taxElection x0 x1 false x2 x3 x4) && !(Pilot100.taxElection x0 x1 true x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-2A / collected
theorem partition_taxElection_collected :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && x1 && x2 && !x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.taxElection x0 x1 x2 false x3 x4) && (Pilot100.taxElection x0 x1 x2 true x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.taxElection x0 x1 x2 false x3 x4) && !(Pilot100.taxElection x0 x1 x2 true x3 x4) then 1 else 0)) := by decide

-- 606-10-32-2A / grossReceipts
theorem partition_taxElection_grossReceipts :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((0 : Nat) = (if !(Pilot100.taxElection x0 x1 x2 x3 false x4) && (Pilot100.taxElection x0 x1 x2 x3 true x4) then 1 else 0)) ∧
    ((if x0 && x1 && x2 && x3 && !x4 then (1 : Nat) else 0) = (if (Pilot100.taxElection x0 x1 x2 x3 false x4) && !(Pilot100.taxElection x0 x1 x2 x3 true x4) then 1 else 0)) := by decide

-- 606-10-32-2A / procurement
theorem partition_taxElection_procurement :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((0 : Nat) = (if !(Pilot100.taxElection x0 x1 x2 x3 x4 false) && (Pilot100.taxElection x0 x1 x2 x3 x4 true) then 1 else 0)) ∧
    ((if x0 && x1 && x2 && x3 && !x4 then (1 : Nat) else 0) = (if (Pilot100.taxElection x0 x1 x2 x3 x4 false) && !(Pilot100.taxElection x0 x1 x2 x3 x4 true) then 1 else 0)) := by decide

-- 606-10-32-4 / performs
theorem partition_pricePremise_performs :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.pricePremise false x0 x1 x2) && (Pilot100.pricePremise true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.pricePremise false x0 x1 x2) && !(Pilot100.pricePremise true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-32-4 / cancelled
theorem partition_pricePremise_cancelled :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.pricePremise x0 false x1 x2) && (Pilot100.pricePremise x0 true x1 x2) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.pricePremise x0 false x1 x2) && !(Pilot100.pricePremise x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-32-4 / renewed
theorem partition_pricePremise_renewed :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.pricePremise x0 x1 false x2) && (Pilot100.pricePremise x0 x1 true x2) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.pricePremise x0 x1 false x2) && !(Pilot100.pricePremise x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-32-4 / modified
theorem partition_pricePremise_modified :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.pricePremise x0 x1 x2 false) && (Pilot100.pricePremise x0 x1 x2 true) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.pricePremise x0 x1 x2 false) && !(Pilot100.pricePremise x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-32-7 / explicitTerm
theorem partition_variableSignal_explicitTerm :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.variableSignal false x0 x1) && (Pilot100.variableSignal true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.variableSignal false x0 x1) && !(Pilot100.variableSignal true x0 x1) then 1 else 0)) := by decide

-- 606-10-32-7 / expectation
theorem partition_variableSignal_expectation :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.variableSignal x0 false x1) && (Pilot100.variableSignal x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.variableSignal x0 false x1) && !(Pilot100.variableSignal x0 true x1) then 1 else 0)) := by decide

-- 606-10-32-7 / intent
theorem partition_variableSignal_intent :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.variableSignal x0 x1 false) && (Pilot100.variableSignal x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.variableSignal x0 x1 false) && !(Pilot100.variableSignal x0 x1 true) then 1 else 0)) := by decide

-- 606-10-32-14 / periodEnd
theorem partition_priceUpdateGap_periodEnd :
    ∀ x0 x1 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.priceUpdateGap false x0 x1) && (Pilot100.priceUpdateGap true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.priceUpdateGap false x0 x1) && !(Pilot100.priceUpdateGap true x0 x1) then 1 else 0)) := by decide

-- 606-10-32-14 / priceUpdated
theorem partition_priceUpdateGap_priceUpdated :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.priceUpdateGap x0 false x1) && (Pilot100.priceUpdateGap x0 true x1) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.priceUpdateGap x0 false x1) && !(Pilot100.priceUpdateGap x0 true x1) then 1 else 0)) := by decide

-- 606-10-32-14 / constraintUpdated
theorem partition_priceUpdateGap_constraintUpdated :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.priceUpdateGap x0 x1 false) && (Pilot100.priceUpdateGap x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.priceUpdateGap x0 x1 false) && !(Pilot100.priceUpdateGap x0 x1 true) then 1 else 0)) := by decide

-- 606-10-32-17 / prepaid
theorem partition_financingExcluded_prepaid :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && !x1 && !x3 then (1 : Nat) else 0) + (if x0 && !x1 && x3 && !x4 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded false x0 x1 x2 x3 x4) && (Pilot100.financingExcluded true x0 x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded false x0 x1 x2 x3 x4) && !(Pilot100.financingExcluded true x0 x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-17 / buyerTiming
theorem partition_financingExcluded_buyerTiming :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if x0 && !x1 && !x3 then (1 : Nat) else 0) + (if x0 && !x1 && x3 && !x4 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded x0 false x1 x2 x3 x4) && (Pilot100.financingExcluded x0 true x1 x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded x0 false x1 x2 x3 x4) && !(Pilot100.financingExcluded x0 true x1 x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-17 / majorVariable
theorem partition_financingExcluded_majorVariable :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if !x0 && x2 && !x3 then (1 : Nat) else 0) + (if !x0 && x2 && x3 && !x4 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && !x3 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded x0 x1 false x2 x3 x4) && (Pilot100.financingExcluded x0 x1 true x2 x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded x0 x1 false x2 x3 x4) && !(Pilot100.financingExcluded x0 x1 true x2 x3 x4) then 1 else 0)) := by decide

-- 606-10-32-17 / outsideControl
theorem partition_financingExcluded_outsideControl :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if !x0 && x2 && !x3 then (1 : Nat) else 0) + (if !x0 && x2 && x3 && !x4 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && !x3 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && x3 && !x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded x0 x1 x2 false x3 x4) && (Pilot100.financingExcluded x0 x1 x2 true x3 x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded x0 x1 x2 false x3 x4) && !(Pilot100.financingExcluded x0 x1 x2 true x3 x4) then 1 else 0)) := by decide

-- 606-10-32-17 / nonfinance
theorem partition_financingExcluded_nonfinance :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if !x0 && !x2 && x4 then (1 : Nat) else 0) + (if !x0 && x2 && !x3 && x4 then (1 : Nat) else 0) + (if x0 && !x1 && !x2 && x4 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && !x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded x0 x1 x2 x3 false x4) && (Pilot100.financingExcluded x0 x1 x2 x3 true x4) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded x0 x1 x2 x3 false x4) && !(Pilot100.financingExcluded x0 x1 x2 x3 true x4) then 1 else 0)) := by decide

-- 606-10-32-17 / proportionate
theorem partition_financingExcluded_proportionate :
    ∀ x0 x1 x2 x3 x4 : Bool,
    ((if !x0 && !x2 && x4 then (1 : Nat) else 0) + (if !x0 && x2 && !x3 && x4 then (1 : Nat) else 0) + (if x0 && !x1 && !x2 && x4 then (1 : Nat) else 0) + (if x0 && !x1 && x2 && !x3 && x4 then (1 : Nat) else 0) = (if !(Pilot100.financingExcluded x0 x1 x2 x3 x4 false) && (Pilot100.financingExcluded x0 x1 x2 x3 x4 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.financingExcluded x0 x1 x2 x3 x4 false) && !(Pilot100.financingExcluded x0 x1 x2 x3 x4 true) then 1 else 0)) := by decide

-- 606-10-32-18
theorem intervals_skipFinancing_0 (n : Nat) :
    Pilot100.skipFinancing false n = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.skipFinancing, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-18
theorem intervals_skipFinancing_1 (n : Nat) :
    Pilot100.skipFinancing true n = (if n < (13) then true else false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.skipFinancing, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0000 (n : Int) :
    Pilot100.interestGap n false false false false = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0001 (n : Int) :
    Pilot100.interestGap n false false false true = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0010 (n : Int) :
    Pilot100.interestGap n false false true false = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0011 (n : Int) :
    Pilot100.interestGap n false false true true = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0100 (n : Int) :
    Pilot100.interestGap n false true false false = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0101 (n : Int) :
    Pilot100.interestGap n false true false true = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0110 (n : Int) :
    Pilot100.interestGap n false true true false = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_0111 (n : Int) :
    Pilot100.interestGap n false true true true = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1000 (n : Int) :
    Pilot100.interestGap n true false false false = (if n < (0) then true else if n < (1) then false else true) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1001 (n : Int) :
    Pilot100.interestGap n true false false true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1010 (n : Int) :
    Pilot100.interestGap n true false true false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1011 (n : Int) :
    Pilot100.interestGap n true false true true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1100 (n : Int) :
    Pilot100.interestGap n true true false false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1101 (n : Int) :
    Pilot100.interestGap n true true false true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1110 (n : Int) :
    Pilot100.interestGap n true true true false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-20
theorem intervals_interestGap_1111 (n : Int) :
    Pilot100.interestGap n true true true true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.interestGap, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-24 / facilitates
theorem partition_contributedInput_facilitates :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.contributedInput false x0) && (Pilot100.contributedInput true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contributedInput false x0) && !(Pilot100.contributedInput true x0) then 1 else 0)) := by decide

-- 606-10-32-24 / controlled
theorem partition_contributedInput_controlled :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.contributedInput x0 false) && (Pilot100.contributedInput x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.contributedInput x0 false) && !(Pilot100.contributedInput x0 true) then 1 else 0)) := by decide

-- 606-10-32-30
theorem intervals_seriesReview_00 (n : Nat) :
    Pilot100.seriesReview n false false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.seriesReview, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-30
theorem intervals_seriesReview_01 (n : Nat) :
    Pilot100.seriesReview n false true = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.seriesReview, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-30
theorem intervals_seriesReview_10 (n : Nat) :
    Pilot100.seriesReview n true false = (false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.seriesReview, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-30
theorem intervals_seriesReview_11 (n : Nat) :
    Pilot100.seriesReview n true true = (if n < (1) then false else if n < (2) then true else false) := by
  rw [Bool.eq_iff_iff]
  simp [Pilot100.seriesReview, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 606-10-32-33 / observable
theorem partition_sspGap_observable :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.sspGap false x0 x1 x2 x3) && (Pilot100.sspGap true x0 x1 x2 x3) then 1 else 0)) ∧
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) + (if x0 && x1 && !x2 then (1 : Nat) else 0) + (if x0 && x1 && x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.sspGap false x0 x1 x2 x3) && !(Pilot100.sspGap true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-32-33 / considered
theorem partition_sspGap_considered :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.sspGap x0 false x1 x2 x3) && (Pilot100.sspGap x0 true x1 x2 x3) then 1 else 0)) ∧
    ((if !x0 && x1 && x2 && x3 then (1 : Nat) else 0) = (if (Pilot100.sspGap x0 false x1 x2 x3) && !(Pilot100.sspGap x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-32-33 / maximized
theorem partition_sspGap_maximized :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.sspGap x0 x1 false x2 x3) && (Pilot100.sspGap x0 x1 true x2 x3) then 1 else 0)) ∧
    ((if !x0 && x1 && x2 && x3 then (1 : Nat) else 0) = (if (Pilot100.sspGap x0 x1 false x2 x3) && !(Pilot100.sspGap x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 606-10-32-33 / consistent
theorem partition_sspGap_consistent :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.sspGap x0 x1 x2 false x3) && (Pilot100.sspGap x0 x1 x2 true x3) then 1 else 0)) ∧
    ((if !x0 && x1 && x2 && x3 then (1 : Nat) else 0) = (if (Pilot100.sspGap x0 x1 x2 false x3) && !(Pilot100.sspGap x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 606-10-32-33 / objective
theorem partition_sspGap_objective :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.sspGap x0 x1 x2 x3 false) && (Pilot100.sspGap x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((if !x0 && x1 && x2 && x3 then (1 : Nat) else 0) = (if (Pilot100.sspGap x0 x1 x2 x3 false) && !(Pilot100.sspGap x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 606-10-32-34 / highlyVariable
theorem partition_residualEligible_highlyVariable :
    ∀ x0 x1 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.residualEligible false x0 x1) && (Pilot100.residualEligible true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.residualEligible false x0 x1) && !(Pilot100.residualEligible true x0 x1) then 1 else 0)) := by decide

-- 606-10-32-34 / noPrice
theorem partition_residualEligible_noPrice :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.residualEligible x0 false x1) && (Pilot100.residualEligible x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.residualEligible x0 false x1) && !(Pilot100.residualEligible x0 true x1) then 1 else 0)) := by decide

-- 606-10-32-34 / neverSoldAlone
theorem partition_residualEligible_neverSoldAlone :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.residualEligible x0 x1 false) && (Pilot100.residualEligible x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.residualEligible x0 x1 false) && !(Pilot100.residualEligible x0 x1 true) then 1 else 0)) := by decide

-- 606-10-32-37 / regularSingle
theorem partition_targetDiscount_regularSingle :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.targetDiscount false x0 x1 x2) && (Pilot100.targetDiscount true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetDiscount false x0 x1 x2) && !(Pilot100.targetDiscount true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-32-37 / regularBundle
theorem partition_targetDiscount_regularBundle :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.targetDiscount x0 false x1 x2) && (Pilot100.targetDiscount x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetDiscount x0 false x1 x2) && !(Pilot100.targetDiscount x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-32-37 / sameDiscount
theorem partition_targetDiscount_sameDiscount :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.targetDiscount x0 x1 false x2) && (Pilot100.targetDiscount x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetDiscount x0 x1 false x2) && !(Pilot100.targetDiscount x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-32-37 / attributable
theorem partition_targetDiscount_attributable :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.targetDiscount x0 x1 x2 false) && (Pilot100.targetDiscount x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetDiscount x0 x1 x2 false) && !(Pilot100.targetDiscount x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-32-40 / specific
theorem partition_targetVariable_specific :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.targetVariable false x0) && (Pilot100.targetVariable true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetVariable false x0) && !(Pilot100.targetVariable true x0) then 1 else 0)) := by decide

-- 606-10-32-40 / consistentWithObjective
theorem partition_targetVariable_consistentWithObjective :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.targetVariable x0 false) && (Pilot100.targetVariable x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetVariable x0 false) && !(Pilot100.targetVariable x0 true) then 1 else 0)) := by decide

-- 606-10-32-44 / subsetOnly
theorem partition_targetingViolation_subsetOnly :
    ∀ x0 x1 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.targetingViolation false x0 x1) && (Pilot100.targetingViolation true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.targetingViolation false x0 x1) && !(Pilot100.targetingViolation true x0 x1) then 1 else 0)) := by decide

-- 606-10-32-44 / specific
theorem partition_targetingViolation_specific :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.targetingViolation x0 false x1) && (Pilot100.targetingViolation x0 true x1) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.targetingViolation x0 false x1) && !(Pilot100.targetingViolation x0 true x1) then 1 else 0)) := by decide

-- 606-10-32-44 / consistent
theorem partition_targetingViolation_consistent :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.targetingViolation x0 x1 false) && (Pilot100.targetingViolation x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.targetingViolation x0 x1 false) && !(Pilot100.targetingViolation x0 x1 true) then 1 else 0)) := by decide

-- 606-10-45-1 / eitherPerformed
theorem partition_presentationGap_eitherPerformed :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.presentationGap false x0 x1) && (Pilot100.presentationGap true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.presentationGap false x0 x1) && !(Pilot100.presentationGap true x0 x1) then 1 else 0)) := by decide

-- 606-10-45-1 / unconditionalOpen
theorem partition_presentationGap_unconditionalOpen :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.presentationGap x0 false x1) && (Pilot100.presentationGap x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.presentationGap x0 false x1) && !(Pilot100.presentationGap x0 true x1) then 1 else 0)) := by decide

-- 606-10-45-1 / separate
theorem partition_presentationGap_separate :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.presentationGap x0 x1 false) && (Pilot100.presentationGap x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.presentationGap x0 x1 false) && !(Pilot100.presentationGap x0 x1 true) then 1 else 0)) := by decide

-- 606-10-45-2 / transferred
theorem partition_advanceLiability_transferred :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.advanceLiability false x0 x1 x2) && (Pilot100.advanceLiability true x0 x1 x2) then 1 else 0)) ∧
    ((if !x0 && x1 && x2 then (1 : Nat) else 0) + (if x0 then (1 : Nat) else 0) = (if (Pilot100.advanceLiability false x0 x1 x2) && !(Pilot100.advanceLiability true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-45-2 / paid
theorem partition_advanceLiability_paid :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) + (if !x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.advanceLiability x0 false x1 x2) && (Pilot100.advanceLiability x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.advanceLiability x0 false x1 x2) && !(Pilot100.advanceLiability x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-45-2 / unconditional
theorem partition_advanceLiability_unconditional :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.advanceLiability x0 x1 false x2) && (Pilot100.advanceLiability x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.advanceLiability x0 x1 false x2) && !(Pilot100.advanceLiability x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-45-2 / due
theorem partition_advanceLiability_due :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 && !x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.advanceLiability x0 x1 x2 false) && (Pilot100.advanceLiability x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.advanceLiability x0 x1 x2 false) && !(Pilot100.advanceLiability x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-45-3 / transferred
theorem partition_conditionalAsset_transferred :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.conditionalAsset false x0 x1 x2 x3) && (Pilot100.conditionalAsset true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.conditionalAsset false x0 x1 x2 x3) && !(Pilot100.conditionalAsset true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-45-3 / hasRight
theorem partition_conditionalAsset_hasRight :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.conditionalAsset x0 false x1 x2 x3) && (Pilot100.conditionalAsset x0 true x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.conditionalAsset x0 false x1 x2 x3) && !(Pilot100.conditionalAsset x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-45-3 / paid
theorem partition_conditionalAsset_paid :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.conditionalAsset x0 x1 false x2 x3) && (Pilot100.conditionalAsset x0 x1 true x2 x3) then 1 else 0)) ∧
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.conditionalAsset x0 x1 false x2 x3) && !(Pilot100.conditionalAsset x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 606-10-45-3 / due
theorem partition_conditionalAsset_due :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.conditionalAsset x0 x1 x2 false x3) && (Pilot100.conditionalAsset x0 x1 x2 true x3) then 1 else 0)) ∧
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.conditionalAsset x0 x1 x2 false x3) && !(Pilot100.conditionalAsset x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 606-10-45-3 / receivable
theorem partition_conditionalAsset_receivable :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.conditionalAsset x0 x1 x2 x3 false) && (Pilot100.conditionalAsset x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.conditionalAsset x0 x1 x2 x3 false) && !(Pilot100.conditionalAsset x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 606-10-45-4 / presentRight
theorem partition_receivableRight_presentRight :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.receivableRight false x0 x1) && (Pilot100.receivableRight true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.receivableRight false x0 x1) && !(Pilot100.receivableRight true x0 x1) then 1 else 0)) := by decide

-- 606-10-45-4 / onlyTimeOrDue
theorem partition_receivableRight_onlyTimeOrDue :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.receivableRight x0 false x1) && (Pilot100.receivableRight x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.receivableRight x0 false x1) && !(Pilot100.receivableRight x0 true x1) then 1 else 0)) := by decide

-- 606-10-45-4 / settled
theorem partition_receivableRight_settled :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.receivableRight x0 x1 false) && (Pilot100.receivableRight x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.receivableRight x0 x1 false) && !(Pilot100.receivableRight x0 x1 true) then 1 else 0)) := by decide

-- 606-10-45-5 / alternative
theorem partition_labelGap_alternative :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.labelGap false x0) && (Pilot100.labelGap true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.labelGap false x0) && !(Pilot100.labelGap true x0) then 1 else 0)) := by decide

-- 606-10-45-5 / distinguishable
theorem partition_labelGap_distinguishable :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.labelGap x0 false) && (Pilot100.labelGap x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.labelGap x0 false) && !(Pilot100.labelGap x0 true) then 1 else 0)) := by decide

-- 606-10-55-28 / sameType
theorem partition_exchangeExclusion_sameType :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.exchangeExclusion false x0 x1 x2) && (Pilot100.exchangeExclusion true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.exchangeExclusion false x0 x1 x2) && !(Pilot100.exchangeExclusion true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-55-28 / quality
theorem partition_exchangeExclusion_quality :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.exchangeExclusion x0 false x1 x2) && (Pilot100.exchangeExclusion x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.exchangeExclusion x0 false x1 x2) && !(Pilot100.exchangeExclusion x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-55-28 / condition
theorem partition_exchangeExclusion_condition :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.exchangeExclusion x0 x1 false x2) && (Pilot100.exchangeExclusion x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.exchangeExclusion x0 x1 false x2) && !(Pilot100.exchangeExclusion x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-55-28 / price
theorem partition_exchangeExclusion_price :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if !(Pilot100.exchangeExclusion x0 x1 x2 false) && (Pilot100.exchangeExclusion x0 x1 x2 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.exchangeExclusion x0 x1 x2 false) && !(Pilot100.exchangeExclusion x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-55-31 / promisedWarranty
theorem partition_separateWarranty_promisedWarranty :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.separateWarranty false x0) && (Pilot100.separateWarranty true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.separateWarranty false x0) && !(Pilot100.separateWarranty true x0) then 1 else 0)) := by decide

-- 606-10-55-31 / soldSeparately
theorem partition_separateWarranty_soldSeparately :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.separateWarranty x0 false) && (Pilot100.separateWarranty x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.separateWarranty x0 false) && !(Pilot100.separateWarranty x0 true) then 1 else 0)) := by decide

-- 606-10-55-79 / deliveredForResale
theorem partition_consignmentBlock_deliveredForResale :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.consignmentBlock false x0) && (Pilot100.consignmentBlock true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.consignmentBlock false x0) && !(Pilot100.consignmentBlock true x0) then 1 else 0)) := by decide

-- 606-10-55-79 / consigned
theorem partition_consignmentBlock_consigned :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.consignmentBlock x0 false) && (Pilot100.consignmentBlock x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.consignmentBlock x0 false) && !(Pilot100.consignmentBlock x0 true) then 1 else 0)) := by decide

-- 606-10-55-83 / substantive
theorem partition_holdGate_substantive :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.holdGate false x0 x1 x2 x3) && (Pilot100.holdGate true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.holdGate false x0 x1 x2 x3) && !(Pilot100.holdGate true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-55-83 / identified
theorem partition_holdGate_identified :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.holdGate x0 false x1 x2 x3) && (Pilot100.holdGate x0 true x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.holdGate x0 false x1 x2 x3) && !(Pilot100.holdGate x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 606-10-55-83 / ready
theorem partition_holdGate_ready :
    ∀ x0 x1 x2 x3 : Bool,
    ((if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.holdGate x0 x1 false x2 x3) && (Pilot100.holdGate x0 x1 true x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.holdGate x0 x1 false x2 x3) && !(Pilot100.holdGate x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 606-10-55-83 / canUse
theorem partition_holdGate_canUse :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.holdGate x0 x1 x2 false x3) && (Pilot100.holdGate x0 x1 x2 true x3) then 1 else 0)) ∧
    ((if x0 && x1 && x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.holdGate x0 x1 x2 false x3) && !(Pilot100.holdGate x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 606-10-55-83 / redirect
theorem partition_holdGate_redirect :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.holdGate x0 x1 x2 x3 false) && (Pilot100.holdGate x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((if x0 && x1 && x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.holdGate x0 x1 x2 x3 false) && !(Pilot100.holdGate x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 606-10-55-84 / recognized
theorem partition_custodyGap_recognized :
    ∀ x0 x1 x2 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.custodyGap false x0 x1 x2) && (Pilot100.custodyGap true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.custodyGap false x0 x1 x2) && !(Pilot100.custodyGap true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-55-84 / assessed
theorem partition_custodyGap_assessed :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.custodyGap x0 false x1 x2) && (Pilot100.custodyGap x0 true x1 x2) then 1 else 0)) ∧
    ((if x0 && !x1 then (1 : Nat) else 0) + (if x0 && x1 && x2 then (1 : Nat) else 0) = (if (Pilot100.custodyGap x0 false x1 x2) && !(Pilot100.custodyGap x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-55-84 / remaining
theorem partition_custodyGap_remaining :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.custodyGap x0 x1 false x2) && (Pilot100.custodyGap x0 x1 true x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.custodyGap x0 x1 false x2) && !(Pilot100.custodyGap x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-55-84 / allocated
theorem partition_custodyGap_allocated :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.custodyGap x0 x1 x2 false) && (Pilot100.custodyGap x0 x1 x2 true) then 1 else 0)) ∧
    ((if x0 && x1 && x2 then (1 : Nat) else 0) = (if (Pilot100.custodyGap x0 x1 x2 false) && !(Pilot100.custodyGap x0 x1 x2 true) then 1 else 0)) := by decide

-- 606-10-55-87 / clause
theorem partition_acceptanceBlock_clause :
    ∀ x0 x1 : Bool,
    ((if !x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.acceptanceBlock false x0 x1) && (Pilot100.acceptanceBlock true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.acceptanceBlock false x0 x1) && !(Pilot100.acceptanceBlock true x0 x1) then 1 else 0)) := by decide

-- 606-10-55-87 / objective
theorem partition_acceptanceBlock_objective :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.acceptanceBlock x0 false x1) && (Pilot100.acceptanceBlock x0 true x1) then 1 else 0)) ∧
    ((if x0 && !x1 then (1 : Nat) else 0) = (if (Pilot100.acceptanceBlock x0 false x1) && !(Pilot100.acceptanceBlock x0 true x1) then 1 else 0)) := by decide

-- 606-10-55-87 / accepted
theorem partition_acceptanceBlock_accepted :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.acceptanceBlock x0 x1 false) && (Pilot100.acceptanceBlock x0 x1 true) then 1 else 0)) ∧
    ((if x0 && !x1 then (1 : Nat) else 0) = (if (Pilot100.acceptanceBlock x0 x1 false) && !(Pilot100.acceptanceBlock x0 x1 true) then 1 else 0)) := by decide

-- 606-10-55-88 / trial
theorem partition_trialBlock_trial :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.trialBlock false x0 x1 x2) && (Pilot100.trialBlock true x0 x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.trialBlock false x0 x1 x2) && !(Pilot100.trialBlock true x0 x1 x2) then 1 else 0)) := by decide

-- 606-10-55-88 / uncommitted
theorem partition_trialBlock_uncommitted :
    ∀ x0 x1 x2 : Bool,
    ((if x0 && !x1 && !x2 then (1 : Nat) else 0) = (if !(Pilot100.trialBlock x0 false x1 x2) && (Pilot100.trialBlock x0 true x1 x2) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.trialBlock x0 false x1 x2) && !(Pilot100.trialBlock x0 true x1 x2) then 1 else 0)) := by decide

-- 606-10-55-88 / accepted
theorem partition_trialBlock_accepted :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.trialBlock x0 x1 false x2) && (Pilot100.trialBlock x0 x1 true x2) then 1 else 0)) ∧
    ((if x0 && x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.trialBlock x0 x1 false x2) && !(Pilot100.trialBlock x0 x1 true x2) then 1 else 0)) := by decide

-- 606-10-55-88 / expired
theorem partition_trialBlock_expired :
    ∀ x0 x1 x2 : Bool,
    ((0 : Nat) = (if !(Pilot100.trialBlock x0 x1 x2 false) && (Pilot100.trialBlock x0 x1 x2 true) then 1 else 0)) ∧
    ((if x0 && x1 && !x2 then (1 : Nat) else 0) = (if (Pilot100.trialBlock x0 x1 x2 false) && !(Pilot100.trialBlock x0 x1 x2 true) then 1 else 0)) := by decide

-- 340-40-25-1 / incremental
theorem partition_costAsset_incremental :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.costAsset false x0) && (Pilot100.costAsset true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.costAsset false x0) && !(Pilot100.costAsset true x0) then 1 else 0)) := by decide

-- 340-40-25-1 / recoverable
theorem partition_costAsset_recoverable :
    ∀ x0 : Bool,
    ((if x0 then (1 : Nat) else 0) = (if !(Pilot100.costAsset x0 false) && (Pilot100.costAsset x0 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.costAsset x0 false) && !(Pilot100.costAsset x0 true) then 1 else 0)) := by decide

-- 340-40-25-2 / toObtain
theorem partition_incrementalCost_toObtain :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.incrementalCost false x0) && (Pilot100.incrementalCost true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.incrementalCost false x0) && !(Pilot100.incrementalCost true x0) then 1 else 0)) := by decide

-- 340-40-25-2 / withoutWin
theorem partition_incrementalCost_withoutWin :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.incrementalCost x0 false) && (Pilot100.incrementalCost x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.incrementalCost x0 false) && !(Pilot100.incrementalCost x0 true) then 1 else 0)) := by decide

-- 340-40-25-3 / withoutWin
theorem partition_unavoidableExpense_withoutWin :
    ∀ x0 : Bool,
    ((if !x0 then (1 : Nat) else 0) = (if !(Pilot100.unavoidableExpense false x0) && (Pilot100.unavoidableExpense true x0) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.unavoidableExpense false x0) && !(Pilot100.unavoidableExpense true x0) then 1 else 0)) := by decide

-- 340-40-25-3 / chargeRegardless
theorem partition_unavoidableExpense_chargeRegardless :
    ∀ x0 : Bool,
    ((0 : Nat) = (if !(Pilot100.unavoidableExpense x0 false) && (Pilot100.unavoidableExpense x0 true) then 1 else 0)) ∧
    ((if x0 then (1 : Nat) else 0) = (if (Pilot100.unavoidableExpense x0 false) && !(Pilot100.unavoidableExpense x0 true) then 1 else 0)) := by decide

-- 340-40-25-4
theorem intervals_expenseElection_00 (n : Nat) :
    Pilot100.expenseElection false false n = (if n < (1) then none else some false) := by
  simp [Pilot100.expenseElection, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 340-40-25-4
theorem intervals_expenseElection_01 (n : Nat) :
    Pilot100.expenseElection false true n = (if n < (1) then none else some false) := by
  simp [Pilot100.expenseElection, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 340-40-25-4
theorem intervals_expenseElection_10 (n : Nat) :
    Pilot100.expenseElection true false n = (if n < (1) then none else some false) := by
  simp [Pilot100.expenseElection, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 340-40-25-4
theorem intervals_expenseElection_11 (n : Nat) :
    Pilot100.expenseElection true true n = (if n < (1) then none else if n < (13) then some true else some false) := by
  simp [Pilot100.expenseElection, USGAAP.expenseNow]
  all_goals repeat' split
  all_goals try simp_all
  all_goals omega

-- 340-40-25-5 / direct
theorem partition_fulfillGate_direct :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.fulfillGate false x0 x1) && (Pilot100.fulfillGate true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillGate false x0 x1) && !(Pilot100.fulfillGate true x0 x1) then 1 else 0)) := by decide

-- 340-40-25-5 / futureResource
theorem partition_fulfillGate_futureResource :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.fulfillGate x0 false x1) && (Pilot100.fulfillGate x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillGate x0 false x1) && !(Pilot100.fulfillGate x0 true x1) then 1 else 0)) := by decide

-- 340-40-25-5 / recoverable
theorem partition_fulfillGate_recoverable :
    ∀ x0 x1 : Bool,
    ((if x0 && x1 then (1 : Nat) else 0) = (if !(Pilot100.fulfillGate x0 x1 false) && (Pilot100.fulfillGate x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillGate x0 x1 false) && !(Pilot100.fulfillGate x0 x1 true) then 1 else 0)) := by decide

-- 340-40-25-6 / fulfillment
theorem partition_routeElsewhere_fulfillment :
    ∀ x0 x1 : Bool,
    ((if !x0 && x1 then (1 : Nat) else 0) + (if x0 then (1 : Nat) else 0) = (if !(Pilot100.routeElsewhere false x0 x1) && (Pilot100.routeElsewhere true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.routeElsewhere false x0 x1) && !(Pilot100.routeElsewhere true x0 x1) then 1 else 0)) := by decide

-- 340-40-25-6 / inventory
theorem partition_routeElsewhere_inventory :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.routeElsewhere x0 false x1) && (Pilot100.routeElsewhere x0 true x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.routeElsewhere x0 false x1) && !(Pilot100.routeElsewhere x0 true x1) then 1 else 0)) := by decide

-- 340-40-25-6 / otherGuidance
theorem partition_routeElsewhere_otherGuidance :
    ∀ x0 x1 : Bool,
    ((if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.routeElsewhere x0 x1 false) && (Pilot100.routeElsewhere x0 x1 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.routeElsewhere x0 x1 false) && !(Pilot100.routeElsewhere x0 x1 true) then 1 else 0)) := by decide

-- 340-40-25-7 / labor
theorem partition_directCost_labor :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.directCost false x0 x1 x2 x3) && (Pilot100.directCost true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.directCost false x0 x1 x2 x3) && !(Pilot100.directCost true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 340-40-25-7 / material
theorem partition_directCost_material :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.directCost x0 false x1 x2 x3) && (Pilot100.directCost x0 true x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.directCost x0 false x1 x2 x3) && !(Pilot100.directCost x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 340-40-25-7 / allocation
theorem partition_directCost_allocation :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.directCost x0 x1 false x2 x3) && (Pilot100.directCost x0 x1 true x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.directCost x0 x1 false x2 x3) && !(Pilot100.directCost x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 340-40-25-7 / chargeable
theorem partition_directCost_chargeable :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.directCost x0 x1 x2 false x3) && (Pilot100.directCost x0 x1 x2 true x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.directCost x0 x1 x2 false x3) && !(Pilot100.directCost x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 340-40-25-7 / onlyBecause
theorem partition_directCost_onlyBecause :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.directCost x0 x1 x2 x3 false) && (Pilot100.directCost x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.directCost x0 x1 x2 x3 false) && !(Pilot100.directCost x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 340-40-25-8 / admin
theorem partition_fulfillExpense_admin :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.fulfillExpense false x0 x1 x2 x3) && (Pilot100.fulfillExpense true x0 x1 x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillExpense false x0 x1 x2 x3) && !(Pilot100.fulfillExpense true x0 x1 x2 x3) then 1 else 0)) := by decide

-- 340-40-25-8 / chargeable
theorem partition_fulfillExpense_chargeable :
    ∀ x0 x1 x2 x3 : Bool,
    ((0 : Nat) = (if !(Pilot100.fulfillExpense x0 false x1 x2 x3) && (Pilot100.fulfillExpense x0 true x1 x2 x3) then 1 else 0)) ∧
    ((if x0 && !x1 && !x2 && !x3 then (1 : Nat) else 0) = (if (Pilot100.fulfillExpense x0 false x1 x2 x3) && !(Pilot100.fulfillExpense x0 true x1 x2 x3) then 1 else 0)) := by decide

-- 340-40-25-8 / unpricedWaste
theorem partition_fulfillExpense_unpricedWaste :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.fulfillExpense x0 x1 false x2 x3) && (Pilot100.fulfillExpense x0 x1 true x2 x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillExpense x0 x1 false x2 x3) && !(Pilot100.fulfillExpense x0 x1 true x2 x3) then 1 else 0)) := by decide

-- 340-40-25-8 / past
theorem partition_fulfillExpense_past :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.fulfillExpense x0 x1 x2 false x3) && (Pilot100.fulfillExpense x0 x1 x2 true x3) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillExpense x0 x1 x2 false x3) && !(Pilot100.fulfillExpense x0 x1 x2 true x3) then 1 else 0)) := by decide

-- 340-40-25-8 / unclear
theorem partition_fulfillExpense_unclear :
    ∀ x0 x1 x2 x3 : Bool,
    ((if !x0 && !x2 && !x3 then (1 : Nat) else 0) + (if x0 && x1 && !x2 && !x3 then (1 : Nat) else 0) = (if !(Pilot100.fulfillExpense x0 x1 x2 x3 false) && (Pilot100.fulfillExpense x0 x1 x2 x3 true) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.fulfillExpense x0 x1 x2 x3 false) && !(Pilot100.fulfillExpense x0 x1 x2 x3 true) then 1 else 0)) := by decide

-- 340-40-35-2 / timingShift
theorem partition_amortizationGap_timingShift :
    ∀ x0 x1 : Bool,
    ((if !x0 then (1 : Nat) else 0) + (if x0 && !x1 then (1 : Nat) else 0) = (if !(Pilot100.amortizationGap false x0 x1) && (Pilot100.amortizationGap true x0 x1) then 1 else 0)) ∧
    ((0 : Nat) = (if (Pilot100.amortizationGap false x0 x1) && !(Pilot100.amortizationGap true x0 x1) then 1 else 0)) := by decide

-- 340-40-35-2 / updated
theorem partition_amortizationGap_updated :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.amortizationGap x0 false x1) && (Pilot100.amortizationGap x0 true x1) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.amortizationGap x0 false x1) && !(Pilot100.amortizationGap x0 true x1) then 1 else 0)) := by decide

-- 340-40-35-2 / estimateTreatment
theorem partition_amortizationGap_estimateTreatment :
    ∀ x0 x1 : Bool,
    ((0 : Nat) = (if !(Pilot100.amortizationGap x0 x1 false) && (Pilot100.amortizationGap x0 x1 true) then 1 else 0)) ∧
    ((if x0 && x1 then (1 : Nat) else 0) = (if (Pilot100.amortizationGap x0 x1 false) && !(Pilot100.amortizationGap x0 x1 true) then 1 else 0)) := by decide


theorem bookStep (b u f : Int) :
    Pilot100.longLivedLoss (b + 1) u f - Pilot100.longLivedLoss b u f =
      (if b < u ∨ b < f then 0 else if b = u then b + 1 - f else 1) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega
theorem flowStep (b u f : Int) :
    Pilot100.longLivedLoss b (u + 1) f - Pilot100.longLivedLoss b u f =
      (if u + 1 = b ∧ f < b then f - b else 0) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega
theorem fairStep (b u f : Int) :
    Pilot100.longLivedLoss b u (f + 1) - Pilot100.longLivedLoss b u f =
      (if u < b ∧ f < b then -1 else 0) := by
  simp only [Pilot100.longLivedLoss, USGAAP.loss]
  all_goals repeat' split
  all_goals omega

theorem reach_R04_0000 :
    (USGAAP.pointOK false false = false) ∧ (USGAAP.liability false false false false = false) ∧ (USGAAP.contractAsset false false false = false) ∧ (USGAAP.openReceivable false false = false) := by decide

theorem reach_R04_0001 :
    (USGAAP.pointOK false false = false) ∧ (USGAAP.liability false false true false = false) ∧ (USGAAP.contractAsset false false true = false) ∧ (USGAAP.openReceivable false true = true) := by decide

theorem reach_R04_0100 :
    (USGAAP.pointOK false false = false) ∧ (USGAAP.liability false true false false = true) ∧ (USGAAP.contractAsset false true false = false) ∧ (USGAAP.openReceivable true false = false) := by decide

theorem reach_R04_0101 :
    (USGAAP.pointOK false false = false) ∧ (USGAAP.liability false false true true = true) ∧ (USGAAP.contractAsset false false true = false) ∧ (USGAAP.openReceivable false true = true) := by decide

theorem reach_R04_1000 :
    (USGAAP.pointOK false true = true) ∧ (USGAAP.liability true true false false = false) ∧ (USGAAP.contractAsset true true false = false) ∧ (USGAAP.openReceivable true false = false) := by decide

theorem reach_R04_1001 :
    (USGAAP.pointOK false true = true) ∧ (USGAAP.liability true false true false = false) ∧ (USGAAP.contractAsset true false true = false) ∧ (USGAAP.openReceivable false true = true) := by decide

theorem reach_R04_1010 :
    (USGAAP.pointOK false true = true) ∧ (USGAAP.liability true false false false = false) ∧ (USGAAP.contractAsset true false false = true) ∧ (USGAAP.openReceivable false false = false) := by decide

theorem exclude_R04_XX11 :
    ∀ x0 x1 x2 : Bool,  ¬ ((USGAAP.contractAsset x0 x1 x2 = true) ∧ (USGAAP.openReceivable x1 x2 = true)) := by decide

theorem exclude_R04_X11X :
    ∀ x0 x1 x2 x3 : Bool,  ¬ ((USGAAP.liability x0 x1 x2 x3 = true) ∧ (USGAAP.contractAsset x0 x1 x2 = true)) := by decide

theorem exclude_R04_0X1X :
    ∀ x0 x1 x2 : Bool,  ¬ ((USGAAP.pointOK false x0 = false) ∧ (USGAAP.contractAsset x0 x1 x2 = true)) := by decide

theorem exclude_R04_11XX :
    ∀ x0 x1 x2 x3 : Bool,  ¬ ((USGAAP.pointOK false x0 = true) ∧ (USGAAP.liability x0 x1 x2 x3 = true)) := by decide

theorem reach_R07_00 :
    (USGAAP.baseAsset false false = false) ∧ (USGAAP.expenseRegardless false false = false) := by decide

theorem reach_R07_01 :
    (USGAAP.baseAsset true false = false) ∧ (USGAAP.expenseRegardless true false = true) := by decide

theorem reach_R07_10 :
    (USGAAP.baseAsset false true = true) ∧ (USGAAP.expenseRegardless false false = false) := by decide

theorem exclude_R07_11 :
    ∀ x0 x1 x2 : Bool,  ¬ ((USGAAP.baseAsset x0 x1 = true) ∧ (USGAAP.expenseRegardless x0 x2 = true)) := by decide

end Discovery
