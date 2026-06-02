import Lean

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

def loadAndRun (libPath : String) (symbolName : String) (a b out : USize) : IO Unit := do
  let lib ← dlopen libPath
  if let some sym ← dlsym lib symbolName then
    callOp sym a b out
  else
    throw <| IO.userError s!"Symbol {symbolName} not found in {libPath}"

end LeanTensor.Backend
