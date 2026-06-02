-- LeanTensor/Backend/Compiler.lean
Math.Tensor
Math.Ops
import Lib.LLVM

namespace Lib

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
  let v8d := LLVMType.vector .double 8
  [ .comment s!"AVX-512 Optimized addition of {size} elements" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .gep .double i1 (i * 8) s!"ptrA_{i}",
        .gep .double i2 (i * 8) s!"ptrB_{i}",
        .gep .double out (i * 8) s!"ptrOut_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrA_{i}" s!"vptrA_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrB_{i}" s!"vptrB_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrOut_{i}" s!"vptrOut_{i}",
        .load v8d s!"vptrA_{i}" (s!"va_{i}"),
        .load v8d s!"vptrB_{i}" (s!"vb_{i}"),
        .vaddpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store v8d (s!"res_{i}") s!"vptrOut_{i}" ]
    ) ++ [ .ret_void ]

def compileMul {s : Shape} (i1 i2 out : String) : List Instr :=
  let size := getStackSize s
  let v8d := LLVMType.vector .double 8
  [ .comment s!"AVX-512 Optimized multiplication of {size} elements" ] ++ 
    (List.range (size / 8)).flatMap (fun i => 
      [ .gep .double i1 (i * 8) s!"ptrA_{i}",
        .gep .double i2 (i * 8) s!"ptrB_{i}",
        .gep .double out (i * 8) s!"ptrOut_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrA_{i}" s!"vptrA_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrB_{i}" s!"vptrB_{i}",
        .bitcast (.ptr .double) (.ptr v8d) s!"ptrOut_{i}" s!"vptrOut_{i}",
        .load v8d s!"vptrA_{i}" (s!"va_{i}"),
        .load v8d s!"vptrB_{i}" (s!"vb_{i}"),
        .vmulpd (s!"res_{i}") (s!"va_{i}") (s!"vb_{i}"),
        .store v8d (s!"res_{i}") s!"vptrOut_{i}" ]
    ) ++ [ .ret_void ]

def compileLoop (header body exit : String) (condVar : String) (count : String) (loopBody : List Instr) : List Instr :=
  [ .label header,
    .phi .i64 [("0", "entry"), ("inc", "loop_body")] "i",
    .icmp "i" count "cond",
    .br "cond" body exit,
    .label body
  ] ++ loopBody ++
  [ .fadd "inc" "i" "1", -- Note: In real IR, use add i64
    .br "true" header "header",
    .label exit ]

def compileMatMul {m k n : Shape} (iA iB out : String) : List Instr :=
  let v8d := LLVMType.vector .double 8
  [ .comment s!"AVX-512 Optimized MatMul",
    .label "entry" ] ++
  compileLoop "m_header" "m_body" "m_exit" "i" "M" 
    (compileLoop "k_header" "k_body" "k_exit" "k" "K"
      (compileLoop "n_header" "n_body" "n_exit" "j" "N"
        [ .gep .double iA "offsetA" "ptrA",
          .gep .double iB "offsetB" "ptrB",
          .bitcast (.ptr .double) (.ptr v8d) "ptrA" "vptrA",
          .bitcast (.ptr .double) (.ptr v8d) "ptrB" "vptrB",
          .load v8d "vptrA" "va",
          .load v8d "vptrB" "vb",
          .load v8d "out" "vc",
          .vfmaddpd "res" "va" "vb" "vc",
          .store v8d "res" "out"
        ]
      )
    ) ++ [ .ret_void ]

end LeanTensor.Backend
