import Lake
open Lake DSL

package «LeanTensor» where

require Lbir from ".." / "lbir"

lean_lib «LeanTensor» where
  srcDir := "src"


@[default_target]
lean_exe «lean-tensor» where
  root := `Main

@[test_driver]
lean_exe «test_driver» where
  root := `LeanTensor.Test.Main
  srcDir := "src"
