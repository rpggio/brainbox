# Development Guide

Guide for developers working on the Unison Notes API.

## Table of Contents

- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Unison Basics](#unison-basics)
- [Development Workflow](#development-workflow)
- [Testing](#testing)
- [Debugging](#debugging)
- [Code Style](#code-style)
- [Common Tasks](#common-tasks)

## Getting Started

### Prerequisites

1. **Install Unison**
   ```bash
   ./install-unison.sh
   ```

2. **Verify Installation**
   ```bash
   ucm version
   ```

3. **Initialize Codebase**
   ```bash
   cd unison-backend
   ucm
   ```

### First Steps

1. Load the core modules:
   ```
   .notes> load notes.u
   .notes> load storage.u
   ```

2. Explore the code:
   ```
   .notes> view Note
   .notes> view Storage.create
   ```

3. Run tests:
   ```
   .notes> load tests.u
   .notes> run test.createNote
   ```

## Project Structure

### Core Modules

```
notes.u              - Data models and types
  ├── Note           - Main note type
  ├── NoteId         - Note identifier
  ├── Request types  - API request structures
  └── Response types - API response structures

storage.u            - Storage layer
  ├── Storage        - Storage type and operations
  ├── CRUD ops       - Create, read, update, delete
  └── Search ops     - Tag and text search

handlers.u           - API handlers
  ├── HandlerContext - Execution context
  ├── ApiResponse    - Response types
  └── Handler fns    - One per endpoint

server.u             - HTTP server
  ├── Router         - Request routing
  ├── HttpRequest    - Request type
  └── HttpResponse   - Response type
```

### Test Modules

```
tests.u              - Unit tests
integration_tests.u  - Integration tests
edge_case_tests.u    - Edge case tests
```

## Unison Basics

### Key Concepts

#### 1. Content-Addressed Code

Code is identified by hash, not location:

```unison
-- This function has a unique hash
add1 : Nat -> Nat
add1 x = x + 1

-- Renaming doesn't change the hash
increment = add1  -- Same function, different name
```

#### 2. Abilities (Effects)

Effects are explicit in the type:

```unison
-- Pure function
double : Nat -> Nat
double x = x * 2

-- Function with IO
printDouble : Nat -> '{IO} ()
printDouble x =
  printLine (Nat.toText (double x))
```

#### 3. Pattern Matching

Exhaustive pattern matching prevents errors:

```unison
match optionalValue with
  Some value -> "Got: " ++ value
  None -> "No value"
```

#### 4. Immutability

All values are immutable:

```unison
-- This creates a NEW note, doesn't modify the old one
updateTitle : Note -> Text -> Note
updateTitle note newTitle =
  Note.Note note.id newTitle note.content note.tags note.createdAt note.updatedAt
```

### Type System

#### Structural Types

```unison
-- Nominal type (must use constructor)
unique type NoteId = NoteId Text

-- Structural type (compatible with any matching structure)
type Point = { x : Nat, y : Nat }
```

#### Type Aliases

```unison
type RouteHandler = HttpRequest -> HandlerContext -> '{IO} HttpResponse
```

#### Optional Types

```unison
type Optional a = Some a | None

-- Usage
getValue : Optional Nat -> Nat
getValue opt = Optional.getOrElse 0 opt
```

### Common Patterns

#### Creating New Types

```unison
unique type MyType =
  { field1 : Text
  , field2 : Nat
  , field3 : [Text]
  }

-- Constructor is automatically created
myValue = MyType.MyType "text" 42 ["a", "b"]
```

#### Updating Records

```unison
-- Can't modify in place, must create new value
updateField : MyType -> Text -> MyType
updateField mt newValue =
  match mt with
    MyType.MyType _ f2 f3 ->
      MyType.MyType newValue f2 f3
```

#### Working with Lists

```unison
-- Map
doubled = List.map (x -> x * 2) [1, 2, 3]

-- Filter
evens = List.filter (x -> x % 2 == 0) [1, 2, 3, 4]

-- Fold
sum = List.foldl (+) 0 [1, 2, 3, 4, 5]
```

## Development Workflow

### 1. Create Feature Branch

```bash
git checkout -b feature/my-feature
```

### 2. Start UCM

```bash
ucm
.notes>
```

### 3. Edit Code

Use your favorite editor to edit `.u` files.

### 4. Load Changes

```
.notes> load myfile.u
```

Unison will:
- Type check your code
- Show any errors
- Add definitions to the codebase

### 5. Test Changes

```
.notes> run myTestFunction
```

### 6. View Definitions

```
.notes> view MyFunction
.notes> docs MyFunction
```

### 7. Search

```
.notes> find : Text -> Note
.notes> find "search"
```

## Testing

### Running Tests

#### All Tests

```bash
./run-tests.sh
```

#### Specific Test Suite

```
ucm
.notes> load tests.u
.notes> run test.createNote
.notes> run runAllTests
```

#### Integration Tests

```
.notes> load integration_tests.u
.notes> run test.integration.noteLifecycle
```

#### Edge Cases

```
.notes> load edge_case_tests.u
.notes> run test.edge.emptyTitle
```

### Writing Tests

#### Test Structure

```unison
test.myFeature : '{IO} TestResult
test.myFeature = do
  -- Setup
  ctx = createTestContext()

  -- Execute
  result = myFunction ctx

  -- Verify
  match !result with
    Expected value ->
      TestResult.Pass "Test description"
    _ ->
      TestResult.Fail "Test name" "Error message"
```

#### Assertions

```unison
-- Simple boolean assertion
assert "my test" (1 + 1 == 2)

-- Equality assertion
assertEqual "my test" expected actual
```

#### Test Context

```unison
-- Creates isolated test environment
ctx = createTestContext()

-- Has its own storage
storage = Ref.read ctx.storage

-- Generates unique IDs
id = ctx.generateId()
```

### Test Best Practices

1. **Test one thing** per test function
2. **Use descriptive names**: `test.createNoteWithEmptyTitle`
3. **Clean up**: Each test should be independent
4. **Test edges**: Empty values, large values, special characters
5. **Test errors**: Not just success cases

## Debugging

### Print Debugging

```unison
debugFunction : Nat -> '{IO} Nat
debugFunction x = do
  printLine ("Input: " ++ Nat.toText x)
  result = x * 2
  printLine ("Result: " ++ Nat.toText result)
  result
```

### Trace Values

```unison
-- Use Debug.toText to inspect values
printLine (Debug.toText myComplexValue)
```

### REPL Exploration

```
.notes> view myFunction
.notes> run myFunction testInput
```

### Type Holes

Use `?` as a placeholder:

```unison
myFunction : Note -> Text
myFunction note = ?

-- Unison will tell you what type should replace `?`
```

### Common Errors

#### Type Mismatch

```
Type mismatch:
  Expected: Nat
  Actual: Text
```

**Solution**: Check function signatures and arguments.

#### Missing Pattern

```
Pattern match is not exhaustive
```

**Solution**: Add all cases or use wildcard `_`.

#### Circular Definition

```
Circular reference detected
```

**Solution**: Break circular dependency or use lazy evaluation.

## Code Style

### Naming Conventions

```unison
-- Types: PascalCase
unique type NoteId = ...
type MyType = ...

-- Functions: camelCase
createNote : ...
getNoteById : ...

-- Constants: camelCase
defaultPort = 8080

-- Type parameters: lowercase
map : (a -> b) -> [a] -> [b]
```

### Documentation

```unison
-- Use comments for complex logic
-- Calculate the sum using a fold
sum = List.foldl (+) 0 numbers

-- Document why, not what
-- We cache results because computation is expensive
cachedResult = memoize expensiveFunction
```

### Function Length

Keep functions short and focused:

```unison
-- Good: Single responsibility
validateTitle : Text -> Boolean
validateTitle title = Text.size title > 0

-- Good: Composed from smaller functions
processNote : Note -> '{IO} ()
processNote note = do
  when (validateTitle note.title) do
    saveNote note
    notifyObservers note
```

### Pattern Matching

Always handle all cases:

```unison
-- Good: All cases covered
handleResult : Optional Nat -> Text
handleResult opt =
  match opt with
    Some n -> Nat.toText n
    None -> "No value"

-- Bad: Missing case (won't compile)
handleResult : Optional Nat -> Text
handleResult opt =
  match opt with
    Some n -> Nat.toText n
```

## Common Tasks

### Adding a New Endpoint

1. **Define request/response types** in `notes.u`:
   ```unison
   unique type MyRequest = { field : Text }
   unique type MyResponse = { result : Text }
   ```

2. **Add handler** in `handlers.u`:
   ```unison
   myHandler : HandlerContext -> MyRequest -> '{IO} ApiResponse
   myHandler ctx request = do
     -- Implementation
     ApiResponse.Success 200 jsonBody
   ```

3. **Add route** in `server.u`:
   ```unison
   myRoute = Route.Exact HttpMethod.POST "/my-endpoint"
   myRouteHandler = req ctx -> ...
   ```

4. **Add tests** in `tests.u`:
   ```unison
   test.myEndpoint : '{IO} TestResult
   test.myEndpoint = do
     -- Test implementation
   ```

### Adding Storage Methods

1. **Add function** in `storage.u`:
   ```unison
   Storage.myOperation : Storage -> Param -> Result
   Storage.myOperation storage param = ...
   ```

2. **Add tests** in `tests.u`:
   ```unison
   test.storage.myOperation : '{IO} TestResult
   ```

3. **Use in handlers** in `handlers.u`:
   ```unison
   storage = Ref.read ctx.storage
   result = Storage.myOperation storage param
   ```

### Adding New Data Fields

1. **Update type** in `notes.u`:
   ```unison
   unique type Note =
     { id : NoteId
     , title : Text
     , content : Text
     , tags : [Text]
     , newField : Text  -- Add here
     , createdAt : Nat
     , updatedAt : Nat
     }
   ```

2. **Update constructors** and functions

3. **Update tests** to handle new field

4. **Update documentation**

### Refactoring

1. **Make changes** in editor

2. **Reload** in UCM:
   ```
   .notes> load myfile.u
   ```

3. **Unison shows** what changed:
   ```
   ⍟ These definitions have been updated:
     - myFunction : Nat -> Nat
   ```

4. **Run tests** to verify:
   ```
   .notes> run runAllTests
   ```

## Performance Considerations

### Storage

Current in-memory storage is O(n) for searches.

For production, consider:
- Indexed searches
- Database backend
- Caching layer

### List Operations

```unison
-- Slow: Multiple passes
result = List.filter pred (List.map fn xs)

-- Better: Single pass
result = List.map fn xs |> List.filter pred

-- Best: Fused operation
result = List.filterMap (x ->
  let y = fn x in
  if pred y then Some y else None) xs
```

### JSON Encoding

Current implementation uses string concatenation.

For production:
- Use proper JSON library
- Stream large responses
- Compress responses

## Resources

### Unison Documentation

- [Language Reference](https://www.unison-lang.org/docs/language-reference/)
- [Abilities Guide](https://www.unison-lang.org/docs/abilities/)
- [Base Library](https://share.unison-lang.org/@unison/base/latest)

### Community

- [Unison Slack](https://unison-lang.org/slack)
- [GitHub Discussions](https://github.com/unisonweb/unison/discussions)
- [Unison Blog](https://www.unison-lang.org/blog/)

### This Project

- [API Documentation](API.md)
- [Main README](README.md)

## Troubleshooting

### UCM Won't Start

```bash
# Clear UCM state
rm -rf ~/.unison
ucm
```

### Code Won't Load

1. Check for syntax errors
2. Check for type errors
3. Check for circular dependencies
4. Try loading dependencies first

### Tests Fail

1. Check test output for specific failure
2. Run individual tests
3. Add debug prints
4. Check test data setup

### Performance Issues

1. Profile code execution
2. Check for unnecessary computations
3. Consider data structure changes
4. Add caching where appropriate

---

**Happy coding with Unison! 🚀**
