-- LeanTensor/Backend/LLVM.lean
namespace Lib

/--
LLVM Type system representation for the CPU backend.
-/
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

/--
Core LLVM IR Instructions.
-/
inductive Instr where
  | load (t : LLVMType) (src : String) (dst : String)
  | store (t : LLVMType) (val : String) (dst : String)
  | fadd (dst : String) (a : String) (b : String)
  | fmul (dst : String) (a : String) (b : String)
  | vaddpd (dst : String) (a : String) (b : String)
  | vmulpd (dst : String) (a : String) (b : String)
  | vfmaddpd (dst : String) (a : String) (b : String) (c : String)
  | loop_begin (header body exit : String)
  | icmp (op1 op2 dst : String)
  | br (cond true_label false_label : String)
  | gep (t : LLVMType) (src : String) (offset : Nat) (dst : String)
  | bitcast (t_from t_to : LLVMType) (src : String) (dst : String)
  | alloca_shared (dst typ size : String)
  | ret (t : LLVMType) (val : String)
  | ret_void
  | phi (t : LLVMType) (vals : List (String × String)) (dst : String)
  | label (name : String)

  def Instr.toString : Instr → String
  | .load t src dst => s!"    %{dst} = load {t.toString}, {t.toString}* %{src}"
  | .store t val dst => s!"    store {t.toString} %{val}, {t.toString}* %{dst}"
  | .fadd dst a b => s!"    %{dst} = fadd double %{a}, %{b}"
  | .fmul dst a b => s!"    %{dst} = fmul double %{a}, %{b}"
  | .vaddpd dst a b => s!"    %{dst} = call <8 x double> @llvm.x86.avx512.add.pd.512(<8 x double> %{a}, <8 x double> %{b})"
  | .vmulpd dst a b => s!"    %{dst} = call <8 x double> @llvm.x86.avx512.mul.pd.512(<8 x double> %{a}, <8 x double> %{b})"
  | .vfmaddpd d a b c => s!"    %{d} = call <8 x double> @llvm.x86.avx512.vfmadd.pd.512(<8 x double> %{a}, <8 x double> %{b}, <8 x double> %{c})"
  | .loop_begin h b e => s!"{h}: ; loop header\n    br label %{b}\n{b}:"
  | .icmp o1 o2 d => s!"    %{d} = icmp slt i64 %{o1}, %{o2}"
  | .br c t f => s!"    br i1 %{c}, label %{t}, label %{f}"
  | .gep t src off dst => s!"    %{dst} = getelementptr inbounds {t.toString}, {t.toString}* %{src}, i64 {off}"
  | .bitcast f t s d => s!"    %{d} = bitcast {f.toString} %{s} to {t.toString}"
  | .alloca_shared d t s => s!"    %{d} = alloca {t}, i64 {s}, align 64"
  | .ret t val => s!"    ret {t.toString} %{val}"
  | .ret_void => "    ret void"
  | .comment c => s!"    ; {c}"
  | .phi t vals dst => 
      let valsStr := ", ".intercalate (vals.map (fun (val, lab) => s!"[%{val}, %{lab}]"))
      s!"    %{dst} = phi {t.toString} {valsStr}"
  | .label name => s!"{name}:"

structure LLVMFunction where
  name : String
  retType : LLVMType
  args : List (LLVMType × String)
  body : List Instr

def LLVMFunction.toString (fn : LLVMFunction) : String := Id.run do
  let argsStr := ", ".intercalate (fn.args.map (fun (t, n) => s!"{t.toString} %{n}"))
  let header := s!"define {fn.retType.toString} @{fn.name}({argsStr}) \{\n"
  let body := "\n".intercalate (fn.body.map Instr.toString)
  
  -- Automatically add intrinsic declarations based on body usage
  let mut declarations := ""
  if fn.body.any (fun i => match i with | .vaddpd .. => true | _ => false) then
    declarations := declarations ++ "declare <8 x double> @llvm.x86.avx512.add.pd.512(<8 x double>, <8 x double>)\n"
  if fn.body.any (fun i => match i with | .vmulpd .. => true | _ => false) then
    declarations := declarations ++ "declare <8 x double> @llvm.x86.avx512.mul.pd.512(<8 x double>, <8 x double>)\n"
  if fn.body.any (fun i => match i with | .vfmaddpd .. => true | _ => false) then
    declarations := declarations ++ "declare <8 x double> @llvm.x86.avx512.vfmadd.pd.512(<8 x double>, <8 x double>, <8 x double>)\n"

  return declarations ++ "\n" ++ header ++ body ++ "\n}"

end LeanTensor.Backend
