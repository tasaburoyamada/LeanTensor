import Lean
theorem size_proof (n : Nat) (f : Fin n -> Nat) : (Array.ofFn f).size = n := by
  rw [Array.size_ofFn]
