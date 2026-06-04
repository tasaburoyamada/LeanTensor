
inductive TestResult where
  | success (name : String)
  | failure (name : String) (message : String)

structure TestGroup where
  name : String
  results : List TestResult

def runTest (name : String) (body : Bool) : IO TestResult := do
  try
    if body then
      return .success name
    else
      return .failure name "Test body evaluated to false."
  catch e =>
    return .failure name s!"Exception: {e.toString}"

def runTestGroup (groupName : String) (tests : List (IO TestResult)) : IO TestGroup := do
  let mut results := []
  for test in tests do
    results := results ++ [(← test)]
  return { name := groupName, results := results }

partial def printReport (groups : List TestGroup) (indent : Nat := 0) : IO Unit := do
  let indentStr := String.ofList (List.replicate indent ' ')
  for group in groups do
    IO.println s!"{indentStr}Group: {group.name}"
    for result in group.results do
      match result with
      | .success name => IO.println s!"{indentStr}  ✓ {name}"
      | .failure name message => IO.println s!"{indentStr}  ✖ {name}: {message}"
    -- Assuming nested groups for future extension, though not implemented yet
    -- for nestedGroup in group.nestedGroups do
    --   printReport [nestedGroup] (indent + 2)

-- Helper for simple Prop tests, to be used in test files
def mkTest (name : String) (body : Bool) : IO TestResult := runTest name body

-- Helper for grouping tests
def mkTestGroup (groupName : String) (tests : List (IO TestResult)) : IO TestGroup :=
  runTestGroup groupName tests

