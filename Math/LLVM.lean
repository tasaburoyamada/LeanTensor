namespace LeanTensor.LLVM

inductive Intrinsic where
  | add_pd_512
  | mul_pd_512
  | vfmadd_pd_512

def Intrinsic.toString : Intrinsic → String
  | .add_pd_512 => "@llvm.x86.avx512.add.pd.512"
  | .mul_pd_512 => "@llvm.x86.avx512.mul.pd.512"
  | .vfmadd_pd_512 => "@llvm.x86.avx512.vfmadd.pd.512"

inductive LLVMType where
  | void
  | i64
  | double
  | ptr (t : LLVMType)
  | vector (t : LLVMType) (n : Nat)

def LLVMType.toString : LLVMType → String
  | .void => "void"
  | .i64 => "i64"
  | .double => "double"
  | .ptr t => s!"{t.toString}*"
  | .vector t n => s!"<{n} x {t.toString}>"

inductive Instr where
  | load (t : LLVMType) (src : String) (dst : String)
  | store (t : LLVMType) (val : String) (dst : String)
  | call_intrinsic (intr : Intrinsic) (retT : LLVMType) (args : List String) (dst : String)
  | gep (t : LLVMType) (src : String) (offset : Nat) (dst : String)
  | bitcast (f t : LLVMType) (src dst : String)
  | ret (t : LLVMType) (val : String)
  | ret_void
  | label (name : String)

def Instr.toString : Instr → String
  | .load t src dst => s!"    %{dst} = load {t.toString}, {t.toString}* %{src}"
  | .store t val dst => s!"    store {t.toString} %{val}, {t.toString}* %{dst}"
  | .call_intrinsic intr retT args dst =>
      let argsStr := ", ".intercalate (args.map (fun a => s!"{retT.toString} %{a}"))
      s!"    %{dst} = call {retT.toString} {intr.toString}({argsStr})"
  | .gep t src off dst => s!"    %{dst} = getelementptr inbounds {t.toString}, {t.toString}* %{src}, i64 {off}"
  | .bitcast f t s d => s!"    %{d} = bitcast {f.toString} %{s} to {t.toString}"
  | .ret t v => s!"    ret {t.toString} %{v}"
  | .ret_void => "    ret void"
  | .label n => s!"{n}:"

end LeanTensor.LLVM
