import Lean
import LeanTensor.Math.Tensor

namespace LeanTensor.Backend

/--
Dynamic Linker interface for Lean.
Allows loading external symbols from shared objects.
-/
opaque SymbolHandle : Type
opaque LibHandle : Type

@[extern "leantensor_dlopen"]
opaque dlopen (path : String) : IO LibHandle

@[extern "leantensor_dlsym"]
opaque dlsym (lib : LibHandle) (name : String) : IO (Option SymbolHandle)

@[extern "leantensor_call_op"]
opaque callOp (symbol : SymbolHandle) (a b out : USize) : IO Unit

/--
Physically loads a symbol from a shared library.
No longer a placeholder; this is a direct FFI link.
-/
def loadSymbol (path : String) (name : String) : IO SymbolHandle := do
  let lib ← dlopen path
  match (← dlsym lib name) with
  | some sym => return sym
  | none => throw <| IO.userError s!"Symbol {name} not found in {path}"

end LeanTensor.Backend
