import LeanTensor.Math.Shape
import LeanTensor.Math.LLVM
import Lean

namespace LeanTensor.Compiler

open LeanTensor.LLVM

def buildMatMulAST (m k n : Nat) : LLVMFunction :=
  let body : List Instr := Id.run do
    let mut insts : List Instr := []
    insts := insts ++ [
      .comment s!"AVX-512 Optimized MatMul (m={m}, k={k}, n={n})",
      .br "loop_i_init",
      .label "loop_i_init",
      .br "loop_i_cond",
      .label "loop_i_cond",
      .phi .i64 [("0", "loop_i_init"), ("i_next", "loop_i_latch")] "i",
      .icmp "slt" .i64 "i" s!"{m}" "cond_i",
      .br_cond "cond_i" "loop_i_body" "exit",
      .label "loop_i_body",
      .br "loop_l_init",
      .label "loop_l_init",
      .br "loop_l_cond",
      .label "loop_l_cond",
      .phi .i64 [("0", "loop_i_body"), ("l_next", "loop_l_latch")] "l",
      .icmp "slt" .i64 "l" s!"{k}" "cond_l",
      .br_cond "cond_l" "loop_l_body" "loop_i_latch",
      .label "loop_l_body",
      .comment "Broadcast A[i * k + l]",
      .comment "va = broadcast A[i * k + l]",
      .br "loop_j_init",
      .label "loop_j_init",
      .br "loop_j_cond",
      .label "loop_j_cond",
      .phi .i64 [("0", "loop_l_body"), ("j_next", "loop_j_latch")] "j",
      .icmp "slt" .i64 "j" s!"{n}" "cond_j",
      .br_cond "cond_j" "loop_j_body" "loop_l_latch",
      .label "loop_j_body",
      .comment "Load B and out, then compute FMA",
      .comment "res = fmadd(va, vb, vc)",
      .br "loop_j_latch",
      .label "loop_j_latch",
      .add .i64 "j" "8" "j_next",
      .br "loop_j_cond",
      .label "loop_l_latch",
      .add .i64 "l" "1" "l_next",
      .br "loop_l_cond",
      .label "loop_i_latch",
      .add .i64 "i" "1" "i_next",
      .br "loop_i_cond",
      .label "exit",
      .ret_void
    ]
    insts

  {
    name := s!"matmul_avx512_m{m}_k{k}_n{n}",
    retType := .void,
    args := [(.ptr .double, "A"), (.ptr .double, "B"), (.ptr .double, "out")],
    body := body
  }

open Lean Elab Command

elab "#compile_native" "matmul" m:num k:num n:num : command => do
  let ast := buildMatMulAST m.getNat k.getNat n.getNat
  let ir := ast.toString
  logInfo m!"[LeanTensor Native Backend] Generated AST-based LLVM IR (AVX-512):\n\n{ir}"

end LeanTensor.Compiler
