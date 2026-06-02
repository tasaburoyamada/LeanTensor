Test.OpsTest
Test.IndexingTest
Test.AutogradTest
Test.GgufSuite
Test.CompilerEndToEnd
Test.BackendTest
Test.CustomTestFramework

open Lib.Test Lib.Test.CustomTestFramework

def main (args : List String) : IO UInt32 := do
  -- Collect all test groups
  let opsGroup ← opsTests
  let indexingGroup ← indexingTests
  let autogradGroup ← autogradTests
  let ggufGroup ← ggufTests
  let compilerGroup ← compilerTests
  let backendGroup ← backendTests

  -- Combine them into a list of TestGroup
  let allGroups := [
    opsGroup,
    indexingGroup,
    autogradGroup,
    ggufGroup,
    compilerGroup,
    backendGroup
  ]

  -- Print the report
  printReport allGroups

  -- Determine exit code (0 for success, 1 for failure)
  let hasFailures := allGroups.any (fun group => group.results.any (fun res => match res with | .failure _ _ => true | _ => false))
  if hasFailures then
    return 1
  else
    return 0

