-- LeanTensor/Backend/LLVMGenerator.lean
import Lean

namespace LeanTensor.Backend.LLVM

/--
A subset of LLVM IR types.
-/
inductive LLVMType where
  | void
  | i1
  | i32
  | i64
  | double
  | ptr (base : LLVMType)
  deriving BEq, Inhabited

/--
LLVM IR Instructions.
-/
inductive Instr where
  | comment (s : String)
  | alloca (ty : LLVMType) (name : String)
  | load (ty : LLVMType) (ptr_name : String) (val_name : String)
  | store (ty : LLVMType) (val_name : String) (ptr_name : String)
  | fadd (name : String) (a b : String)
  | fmul (name : String) (a b : String)
  | ret_void
  | getelementptr (name : String) (ty : LLVMType) (ptr_name : String) (index : String)
  -- NVPTX Intrinsics

/--
A simple LLVM Function.
-/
structure LLVMFunction where
  name : String
  retType : LLVMType
  args : List (LLVMType × String)
  body : List Instr

/--
Serializes LLVM types to string.
-/
def LLVMType.toString : LLVMType → String
  | .void => "void"
  | .i1 => "i1"
  | .i32 => "i32"
  | .i64 => "i64"
  | .double => "double"
  | .ptr base => s!"{base.toString}*"

/--
Serializes instructions to string.
-/
def Instr.toString : Instr → String
  | .comment s => s!"; {s}"
  | .alloca ty name => s!"    %{name} = alloca {ty.toString}"
  | .load ty ptr val => s!"    %{val} = load {ty.toString}, {ty.toString}* %{ptr}"
  | .store ty val ptr => s!"    store {ty.toString} %{val}, {ty.toString}* %{ptr}"
  | .fadd name a b => s!"    %{name} = fadd double %{a}, %{b}"
  | .fmul name a b => s!"    %{name} = fmul double %{a}, %{b}"
  | .ret_void => "    ret void"
  | .getelementptr name ty ptr idx => 
    s!"    %{name} = getelementptr inbounds {ty.toString}, {ty.toString}* %{ptr}, i64 %{idx}"

/--
Generates the full LLVM IR source for a function.
Includes NVPTX specific declarations if needed.
-/
def generateLLVM (fn : LLVMFunction) : String :=
  -- CPU target triple
    let target := "target triple = \"x86_64-unknown-linux-gnu\"\n\n"
"
  let argsStr := ", ".intercalate (fn.args.map (fun (t, n) => s!"{t.toString} %{n}"))
  let header := s!"define {fn.retType.toString} @{fn.name}({argsStr}) \{\n"
  let body := "\n".intercalate (fn.body.map Instr.toString)
  target ++ intrinsics ++ header ++ body ++ "\n}\n"

end LeanTensor.Backend.LLVM
