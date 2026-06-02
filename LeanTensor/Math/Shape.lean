-- LeanTensor/Math/Shape.lean
import Mathlib.Data.List.Basic

namespace LeanTensor

/--
A type-level representation of tensor shapes.
-/
abbrev Shape := List Nat

namespace Shape

/--
Calculates the total number of elements in a shape (product).
-/
def prod (s : Shape) : Nat :=
  List.prod s

end Shape

end LeanTensor
