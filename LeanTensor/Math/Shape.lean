-- LeanTensor/Math/Shape.lean
namespace LeanTensor

/--
A type-level representation of tensor shapes.
-/
inductive Shape : Type where
  | nil : Shape
  | cons : Nat → Shape → Shape

/--
Calculates the total number of elements in a shape (product).
-/
def Shape.prod : Shape → Nat
  | .nil => 1
  | .cons n s => n * s.prod

end LeanTensor
