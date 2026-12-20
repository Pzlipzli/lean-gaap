import Workbench
open Workbench

-- 所有实际补全的判断都位于最不利与最有利的补全之间。
theorem completion_sound (g r m a u d : Option Bool)
    (g' r' m' a' u' d' : Bool)
    (hg : g = none ∨ g = some g') (hr : r = none ∨ r = some r')
    (hm : m = none ∨ m = some m') (ha : a = none ∨ a = some a')
    (hu : u = none ∨ u = some u') (hd : d = none ∨ d = some d')
    (agree : possible g r m a u d true = possible g r m a u d false) :
    possible g r m a u d true = (g' && USGAAP.holdChecks r' m' a' u' d') := by
  have pos (z : Option Bool) (b : Bool) (h : z = none ∨ z = some b) :
      (z.getD false = true → b = true) ∧ (b = true → z.getD true = true) := by
    rcases h with h|h <;> simp [h]
  have neg (z : Option Bool) (b : Bool) (h : z = none ∨ z = some b) :
      (z.getD true = false → b = false) ∧ (b = false → z.getD false = false) := by
    rcases h with h|h <;> simp [h]
  have gp := pos g g' hg
  have rp := pos r r' hr
  have mp := pos m m' hm
  have ap := pos a a' ha
  have up := neg u u' hu
  have dp := neg d d' hd
  apply Bool.eq_iff_iff.mpr
  constructor
  · rw [agree]
    simp [possible, USGAAP.holdChecks]
    exact fun g1 r1 m1 a1 u1 d1 => ⟨gp.1 g1, ⟨⟨⟨rp.1 r1, mp.1 m1⟩, ap.1 a1⟩, up.1 u1⟩, dp.1 d1⟩
  · simp [possible, USGAAP.holdChecks]
    exact fun g1 r1 m1 a1 u1 d1 => ⟨gp.2 g1, ⟨⟨⟨rp.2 r1, mp.2 m1⟩, ap.2 a1⟩, up.2 u1⟩, dp.2 d1⟩

#print axioms completion_sound
example : advance (some 120) none (some 0) = unknown := by decide
example : commission (some true) (some true) none (some 13) (some true) =
    ⟨.conflict, some 0⟩ := by decide
example : splitSale (some 80) (some 20) (some 20) (some 30) none = outside := by decide
