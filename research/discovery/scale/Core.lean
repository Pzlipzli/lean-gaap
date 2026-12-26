import Std

/-! At fixed admissible facts, Y is the space of feasible treatments before applying
the selected rules. A rule rejects a treatment. No assumption about pairwise conflicts. -/
namespace Discovery.Cores

variable {I Y : Type}
def feasible (rejects : I → Y → Prop) (active : I → Prop) (y : Y) : Prop :=
  ∀ i, active i → ¬ rejects i y

def conflict (rejects : I → Y → Prop) (active : I → Prop) : Prop :=
  ¬ ∃ y, feasible rejects active y

def covers (rejects : I → Y → Prop) (active : I → Prop) : Prop :=
  ∀ y, ∃ i, active i ∧ rejects i y

def without (active : I → Prop) (i : I) : I → Prop :=
  fun j => active j ∧ j ≠ i

def minimal (rejects : I → Y → Prop) (active : I → Prop) : Prop :=
  conflict rejects active ∧ ∀ i, active i → ∃ y, feasible rejects (without active i) y

theorem conflictIffCovered (r : I → Y → Prop) (s : I → Prop) :
    conflict r s ↔ covers r s := by
  constructor
  · intro h y
    apply Classical.byContradiction
    intro hn
    exact h ⟨y, fun i hi hy => hn ⟨i, hi, hy⟩⟩
  · intro h hex
    obtain ⟨y, ok⟩ := hex
    obtain ⟨i, hi, bad⟩ := h y
    exact ok i hi bad

-- Every conflicting rule set must reject any witness left by our current set.
theorem mustBlockWitness (r : I → Y → Prop) (s t : I → Prop) (y : Y)
    (ok : feasible r s y) (h : conflict r t) : ∃ i, t i ∧ ¬ s i ∧ r i y := by
  obtain ⟨i, hi, hy⟩ := (conflictIffCovered r t).mp h y
  exact ⟨i, hi, fun hs => ok i hs hy, hy⟩

-- If all active rules admit one treatment, every smaller set admits the same treatment.
theorem relax (r : I → Y → Prop) (s t : I → Prop) (inc : ∀ i, s i → t i)
    (y : Y) (ok : feasible r t y) : feasible r s y :=
  fun i hi => ok i (inc i hi)

-- The first-core pass tests each rule once. An earlier deletion witness remains
-- valid after any later deletions. The final set must still be inconsistent.
theorem shrinkCertificate (r : I → Y → Prop) (s : I → Prop) (bad : conflict r s)
    (tested : ∀ i, s i → ∃ t y, (∀ j, s j → t j) ∧ feasible r (without t i) y) :
    minimal r s := by
  refine ⟨bad, ?_⟩
  intro i hi
  obtain ⟨t, y, inc, ok⟩ := tested i hi
  exact ⟨y, relax r _ _ (fun j hj => ⟨inc j hj.1, hj.2⟩) y ok⟩

-- Every member of a minimal core must be the unique rule rejecting some action.
theorem minimalIffPrivate (r : I → Y → Prop) (s : I → Prop) :
    minimal r s ↔ covers r s ∧
      ∀ i, s i → ∃ y, r i y ∧ feasible r (without s i) y := by
  constructor
  · rintro ⟨bad, h⟩
    refine ⟨(conflictIffCovered r s).mp bad, ?_⟩
    intro i hi
    obtain ⟨y, ok⟩ := h i hi
    refine ⟨y, ?_, ok⟩
    apply Classical.byContradiction
    intro good
    apply bad
    refine ⟨y, ?_⟩
    intro j hj
    by_cases eq : j = i
    · exact eq.symm ▸ good
    · exact ok j ⟨hj,eq⟩
  · rintro ⟨h, priv⟩
    refine ⟨(conflictIffCovered r s).mpr h, ?_⟩
    intro i hi
    obtain ⟨y, _, ok⟩ := priv i hi
    exact ⟨y, ok⟩

-- Once a selected rule lacks a private action, no extension can be a minimal core.
theorem pruneRedundant (r : I → Y → Prop) (s t : I → Prop) (inc : ∀ j, s j → t j)
    (i : I) (hi : s i) (lost : ¬ ∃ y, r i y ∧ feasible r (without s i) y) :
    ¬ minimal r t := by
  intro h
  obtain ⟨y, bad, ok⟩ := ((minimalIffPrivate r t).mp h).2 i (inc i hi)
  exact lost ⟨y, bad, fun j hj => ok j ⟨inc j hj.1, hj.2⟩⟩

-- Synthetic family. Each of n rules forbids just the corresponding treatment.
-- Includes n = 3, 4 and arbitrarily large n. No financial interpretation.
theorem arbitraryOrder (n : Nat) (_nonempty : 0 < n) :
    minimal (fun i y : Fin n => i = y) (fun _ => True) := by
  apply (minimalIffPrivate _ _).mpr
  constructor
  · exact fun y => ⟨y, trivial, rfl⟩
  · exact fun i _ => ⟨i, rfl, fun _ h => h.2⟩

-- If a treatment is feasible in every disconnected group, their independent
-- choices can be combined. This requires the displayed factorization.
theorem productFeasible {A B : Type} (p : A → Prop) (q : B → Prop) :
    (∃ x : A × B, p x.1 ∧ q x.2) ↔ (∃ a, p a) ∧ (∃ b, q b) := by
  constructor
  · rintro ⟨⟨a,b⟩, ha, hb⟩
    exact ⟨⟨a,ha⟩, ⟨b,hb⟩⟩
  · rintro ⟨⟨a,ha⟩,⟨b,hb⟩⟩
    exact ⟨(a,b), ha,hb⟩

#print axioms conflictIffCovered
#print axioms mustBlockWitness
#print axioms relax
#print axioms shrinkCertificate
#print axioms minimalIffPrivate
#print axioms pruneRedundant
#print axioms arbitraryOrder
#print axioms productFeasible
end Discovery.Cores
