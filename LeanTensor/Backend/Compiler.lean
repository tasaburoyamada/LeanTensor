-- LeanTensor/Backend/Compiler.lean
import LeanTensor.Math.Tensor
import LeanTensor.Math.Ops
import LeanTensor.Backend.LLVM

namespace LeanTensor.Backend

/--
Calculates the LLVM stack size needed for a Tensor of shape s.
-/
def getStackSize (s : Shape) : Nat := s.prod

/--
Transpiles a basic Tensor operation into LLVM instructions.
Now uses Shape information to determine loop bounds and memory layout.
-/
def compileAdd {s : Shape} (i1 i2 out : String) : List Instr :=
  let size := getStackSize s
  [ .comment s!"AVX-512 Optimized addition of {size} elements",
    .load .ptr i1 "srcA",
    .load .ptr i2 "srcB",
    .load .ptr out "dst" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .load (.vector .double 8) (s!"srcA_{i*8}") (s!"va_{i}"),
        .load (.vector .double 8) (s!"srcB_{i*8}") (s!"vb_{i}"),
        .vaddpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store (.vector .double 8) (s!"res_{i}") (s!"dst_{i*8}") ]
    )

def compileMul {s : Shape} (i1 i2 out : String) : List Instr :=
  let size := getStackSize s
  [ .comment s!"AVX-512 Optimized multiplication of {size} elements",
    .load .ptr i1 "srcA",
    .load .ptr i2 "srcB",
    .load .ptr out "dst" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .load (.vector .double 8) (s!"srcA_{i*8}") (s!"va_{i}"),
        .load (.vector .double 8) (s!"srcB_{i*8}") (s!"vb_{i}"),
        .vmulpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store (.vector .double 8) (s!"res_{i}") (s!"dst_{i*8}") ]
    )

def compileMatMul {m k n : Shape} (iA iB out : String) : List Instr :=
  [ .comment s!"AVX-512 Optimized MatMul",
    .load .ptr iA "srcA",
    .load .ptr iB "srcB",
    .load .ptr out "dst",
    .vfmaddpd "res" "a" "b" "c" ]

end LeanTensor.Backend
