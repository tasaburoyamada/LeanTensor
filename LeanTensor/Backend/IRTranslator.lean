-- LeanTensor/Backend/IRTranslator.lean
import LeanTensor.Backend.LLVMGenerator
import LeanTensor.Math.Autograd

namespace LeanTensor.Backend.LLVM

open LeanTensor.Autograd

/--
Translates an expression into a sequence of LLVM instructions.
This version is simplified and targets a scalar loop body.
-/
def translateExpr (target_name : String) : Expr → (List Instr × String)
  | .const t => 
    let val := if t.val.size > 0 then t.val[0]! else 0.0
    -- In real LLVM we'd use constant literals, but for this DSL
    -- we'll simulate it with a comment and a name.
    ([.comment s!"const {val}"], s!"{val}")
  | .param id _ => ([], id)
  | .add a b =>
    let (insts_a, name_a) := translateExpr s!"{target_name}_a" a
    let (insts_b, name_b) := translateExpr s!"{target_name}_b" b
    (insts_a ++ insts_b ++ [.fadd target_name name_a name_b], target_name)
  | .mul a b =>
    let (insts_a, name_a) := translateExpr s!"{target_name}_a" a
    let (insts_b, name_b) := translateExpr s!"{target_name}_b" b
    (insts_a ++ insts_b ++ [.fmul target_name name_a name_b], target_name)

/--
Creates an LLVM function that evaluates an Expr over a range.
Equivalent to a fused kernel.
-/
def mkFusedLLVM (name : String) (e : Expr) : LLVMFunction :=
  let (body_insts, result_name) := translateExpr "res" e
  -- Simplified: Assume x, weight, bias are pointers passed as args
  {
    name := name,
    retType := .void,
    args := [(.ptr .double, "x"), (.ptr .double, "weight"), (.ptr .double, "bias"), (.ptr .double, "out"), (.i64, "n")],
    body := [
      .comment "Loop Control Flow implemented via LLVM AST",
      .llvm_loop_begin "loop_header" "loop_body" "loop_exit",
      .llvm_icmp "i" "n" "cmp_res",
      .llvm_br "cmp_res" "loop_body" "loop_exit",
      .comment "The following is a symbolic representation of the inner body",
      .load .double "x" "val_x",
      .load .double "weight" "val_w",
      .load .double "bias" "val_b"
    ] ++ body_insts ++ [
      .store .double result_name "out",
      .ret_void
    ]
  }

end LeanTensor.Backend.LLVM
