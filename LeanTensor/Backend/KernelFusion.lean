-- LeanTensor/Backend/KernelFusion.lean
import LeanTensor.Math.Autograd
import Lean

namespace LeanTensor.Backend

open LeanTensor.Autograd

/--
Recursively generates a C expression string for a fused kernel.
Also returns the list of parameter names involved.
-/
def toCExpr : Expr → (String × List String)
  | .const t => 
    if h : t.val.size > 0 then
      (s!"{t.val[0]!}", [])
    else
      ("0.0", [])
  | .param id _ => (id, [id])
  | .add a b => 
    let (sa, pa) := toCExpr a
    let (sb, pb) := toCExpr b
    (s!"({sa} + {sb})", pa ++ pb)
  | .mul a b =>
    let (sa, pa) := toCExpr a
    let (sb, pb) := toCExpr b
    (s!"({sa} * {sb})", pa ++ pb)

/--
Generates a fused C function for a given expression.
-/
def mkFusedKernelC (name : String) (e : Expr) : CFunction :=
  let (c_expr, params) := toCExpr e
  let unique_params := params.eraseDups
  let args := unique_params.map (fun p => ("const double*", p)) ++ [("double*", "out"), ("size_t", "size")]
  -- Manually perform replacements
  let e1 := c_expr.replace "x" "x[i]"
  let e2 := e1.replace "weight" "weight[i]"
  let e3 := e2.replace "bias" "bias[i]"
  let body := s!"    for (size_t i = 0; i < size; ++i) \{\n        out[i] = {e3};\n    }"
  {
    name := name,
    args := args,
    body := body,
    is_fused := true
  }

end LeanTensor.Backend
