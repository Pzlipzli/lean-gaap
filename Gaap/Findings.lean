import Gaap.Semantics
namespace Gaap

-- 01 逐项履约。把例题里的控制权事实和假设金额分开检验。
theorem example63_control : verdict (case63 (some false)) = some true := by decide

theorem release_gap_iff (x : Split) (k : Nat) (_hk : k ≤ x.custody) :
    (allReleased x).earned.total > (required x k).earned.total ↔ k < x.custody := by
  simp [allReleased, required, Split.total]

theorem liability_bridge (x : Split) (k : Nat) (hk : k ≤ x.custody) :
    (required x k).earned.total + (required x k).liability = x.total := by
  simp only [required, Split.total]
  omega

theorem complete_restores (x : Split) :
    required x x.custody = allReleased x := by
  simp [required, allReleased]

-- 02 只有总数时的不可识别性。
theorem offset_invisible (x : Split) (d : Nat) (hd : 0 < d)
    (hp : d ≤ x.parts) (hs : d ≤ x.custody) :
    totalsMatch (offsetEntry x d) (required x 0) = true ∧
    linesMatch (offsetEntry x d) (required x 0) = false ∧
    (offsetEntry x d).earned.custody ≤ x.custody := by
  simp [offsetEntry, required, totalsMatch, linesMatch, Split.total]
  omega

theorem stronger_exact (a b : Record) : linesMatch a b = true ↔ a = b := by
  rcases a with ⟨⟨ma, pa, ca⟩, la⟩
  rcases b with ⟨⟨mb, pb, cb⟩, lb⟩
  simp [linesMatch, and_assoc]

def publicTotals (r : Record) := (r.earned.total, r.liability)

theorem no_totals_only_checker (accept : Nat × Nat → Bool) :
    ¬ (∀ r : Record, accept (publicTotals r) = true ↔ r = required exampleSplit 0) := by
  intro claims
  have good := (claims (required exampleSplit 0)).mpr rfl
  have same : publicTotals (offsetEntry exampleSplit 20) =
      publicTotals (required exampleSplit 0) := by decide
  have bad := (claims (offsetEntry exampleSplit 20)).mp (same.symm ▸ good)
  exact (by decide : offsetEntry exampleSplit 20 ≠ required exampleSplit 0) bad

-- 03 价格估计敏感性。并非任意估计都有证据支持。
theorem price_direction (p g low high : Nat) (hp : 0 < p) (hg : 0 < g)
    (h : low < high) : larger (goodsNow p g low) (goodsNow p g high) := by
  exact Nat.mul_lt_mul_of_pos_left (Nat.add_lt_add_left h g) (Nat.mul_pos hp hg)

theorem lifetime_base (p g s : Nat) :
    (goodsNow p g s).num + (serviceLater p g s).num = p * (g+s) := by
  exact (Nat.mul_add p g s).symm

-- 04 仅考虑备件。对一般控制的判断和其他事实都已给定。
theorem unknown_iff_disagree (e : Evidence) :
    verdict e = none ↔ e.canRedirect = none ∧ partsPass e false ≠ partsPass e true := by
  cases e with
  | mk g r m a u red =>
    cases red <;> simp [verdict]

theorem redirect_blocks (e : Evidence) : partsPass e true = false := by
  simp [partsPass, USGAAP.holdChecks, USGAAP.pointOK]

theorem unknown_not_false :
    verdict (case63 none) = none ∧ verdict (case63 (some true)) = some false ∧
    verdict (case63 (some false)) = some true := by decide

theorem known_blocker :
    verdict {case63 none with ready := false} = some false := by decide

end Gaap
