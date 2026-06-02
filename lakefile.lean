import Lake
open Lake DSL

package «LeanTensor» where
  -- add package configuration options here

lean_lib «LeanTensor» where
  srcDir := "."

@[default_target]
lean_exe «lean-tensor» where
  root := `Main

@[test_driver]
lean_exe «test_driver» where
  root := `Test.Main
  srcDir := "."
