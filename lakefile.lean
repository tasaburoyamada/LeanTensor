import Lake
open Lake DSL

package «LeanTensor» where
  -- add package configuration options here

lean_lib «LeanTensor» where
  -- add library configuration options here
  srcDir := "Lib"

extern_lib «leantensor_ops» pkg := do
  let name := nameToStaticLib "leantensor_ops"
  let src := pkg.dir / "c" / "leantensor_ops.c"
  let oFile := pkg.buildDir / "c" / "leantensor_ops.o"
  let srcJob ← inputTextFile src
  let weakArgs := #["-I", (← getLeanIncludeDir).toString, "-fPIC", "-mavx512f", "-mfma"]
  let oJob ← buildO oFile srcJob weakArgs
  buildStaticLib (pkg.buildDir / "lib" / name) #[oJob]

@[default_target]
lean_exe «lean-tensor» where
  root := `Main

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git"

-- require LSpec from git
--  "https://github.com/yatima-inc/LSpec.git" @ "main"

@[test_driver]
lean_exe «test» where
  root := `Test.Main

lean_exe compiler_test where
  root := `Test.CompilerTest
