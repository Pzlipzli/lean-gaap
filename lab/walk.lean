/- The builder prepends the source definitions and appends one #eval per rule.
   Arguments vary in declaration order. The last axis changes fastest. -/
namespace Walk
class Table (F : Type) where
  rows : Nat → F → List Int

instance : Table Bool where
  rows _ b := [if b then 1 else 0]

instance : Table Int where
  rows _ x := [x]

instance [Table F] : Table (Bool → F) where
  rows top f := [false,true].flatMap (fun b => Table.rows top (f b))

instance [Table F] : Table (Int → F) where
  rows top f := (List.range top).flatMap (fun i => Table.rows top (f (Int.ofNat (i+1))))

def emit [Table F] (top : Nat) (f : F) : IO Unit := do
  IO.println (Lean.toJson (Table.rows top f)).compress
end Walk
