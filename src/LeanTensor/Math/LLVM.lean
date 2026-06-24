namespace LeanTensor.LLVM

inductive Intrinsic where
  | fma_pd_512
  | fadd_pd_512
  | fmul_pd_512

def Intrinsic.toString : Intrinsic → String
  | .fma_pd_512 => "@llvm.x86.avx512.vfmadd.pd.512"
  | .fadd_pd_512 => "@llvm.x86.avx512.add.pd.512"
  | .fmul_pd_512 => "@llvm.x86.avx512.mul.pd.512"

inductive LLVMType where
  | void
  | i1
  | i64
  | double
  | ptr (t : LLVMType)
  | vector (n : Nat) (t : LLVMType)

def LLVMType.toString : LLVMType → String
  | .void => "void"
  | .i1 => "i1"
  | .i64 => "i64"
  | .double => "double"
  | .ptr _ => "ptr"
  | .vector n t => s!"<{n} x {t.toString}>"

inductive Instr where
  | comment (msg : String)
  | label (name : String)
  | phi (t : LLVMType) (incoming : List (String × String)) (dst : String)
  | add (t : LLVMType) (op1 op2 : String) (dst : String)
  | icmp (cond : String) (t : LLVMType) (op1 op2 : String) (dst : String)
  | br_cond (cond : String) (ifTrue ifFalse : String)
  | br (dest : String)
  | load (t : LLVMType) (src : String) (dst : String)
  | store (t : LLVMType) (val : String) (dst : String)
  | call_intrinsic (intr : Intrinsic) (retT : LLVMType) (args : List (LLVMType × String)) (dst : String)
  | gep (t : LLVMType) (src : String) (offset : String) (dst : String)
  | bitcast (f t : LLVMType) (src dst : String)
  | ret_void

def Instr.toString : Instr → String
  | .comment msg => s!"  ; {msg}"
  | .label n => s!"{n}:"
  | .phi t incoming dst => 
      let incStr := ", ".intercalate (incoming.map (fun (val, lbl) => s!"[ %{val}, %{lbl} ]"))
      s!"  %{dst} = phi {t.toString} {incStr}"
  | .add t op1 op2 dst => s!"  %{dst} = add {t.toString} %{op1}, %{op2}"
  | .icmp cond t op1 op2 dst => s!"  %{dst} = icmp {cond} {t.toString} %{op1}, %{op2}"
  | .br_cond cond t f => s!"  br i1 %{cond}, label %{t}, label %{f}"
  | .br dest => s!"  br label %{dest}"
  | .load t src dst => s!"  %{dst} = load {t.toString}, ptr %{src}"
  | .store t val dst => s!"  store {t.toString} %{val}, ptr %{dst}"
  | .call_intrinsic intr retT args dst =>
      let argsStr := ", ".intercalate (args.map (fun (t, a) => s!"{t.toString} %{a}"))
      s!"  %{dst} = call {retT.toString} {intr.toString}({argsStr})"
  | .gep t src off dst => s!"  %{dst} = getelementptr inbounds {t.toString}, ptr %{src}, i64 %{off}"
  | .bitcast f t s d => s!"  %{d} = bitcast {f.toString} %{s} to {t.toString}"
  | .ret_void => "  ret void"

structure LLVMFunction where
  name : String
  retType : LLVMType
  args : List (LLVMType × String)
  body : List Instr

def LLVMFunction.toString (fn : LLVMFunction) : String := Id.run do
  let argsStr := ", ".intercalate (fn.args.map (fun (t, n) => s!"{t.toString} %{n}"))
  let header := s!"define {fn.retType.toString} @{fn.name}({argsStr}) " ++ "{\n"
  let body := "\n".intercalate (fn.body.map Instr.toString)
  return header ++ body ++ "\n}"

end LeanTensor.LLVM
