---
name: elixir-test-run
description: Run the ExUnit test (or describe block, or whole file) under the cursor in the user's Neovim, using the project's own container test command, and report the result. Use when the user asks to run/rerun "this test", "the test I'm in", "the test under my cursor", or the current test file. Builds on the nvim-rpc skill.
---

# Run the Elixir test at the cursor

Load `nvim-rpc` first and follow its rules. Tests never run on the host or inside the CLI terminal: use the project's container command.

## 1. Find the test file and cursor

The cursor lives in the user's code window, not the CLI terminal. Over RPC, read the previous window (`wincmd p` / `#`; see `nvim-rpc` "Cursor and file in the user's previous window"):

- absolute file path and cursor line (1-based),
- whether the buffer is modified (if so, ask before running; unsaved edits are not tested; never `:write` without asking).

If that buffer is not an `*_test.exs` file but is an Elixir module, offer to open and use its test (see `elixir-test-module`), or ask which test file. If there is no suitable buffer, ask for a file path.

## 2. Work out what to run

Scope, in this order:

1. Cursor on or inside a `test "..."` block (including its body): run that test. Use `file:line` where line is the line of the `test` keyword.
2. Cursor on a `describe "..."` line (not inside a test within it): run the describe block with `file:line` on the `describe` line.
3. Cursor elsewhere in the file (module attributes, setup, between tests): run the whole file, and say so.

Find the enclosing block by scanning lines upward from the cursor for `^%s*test%s`, `^%s*describe%s`, `^%s*property%s` and matching `end` indentation (a block encloses the cursor if its indent is lower than the cursor line's indent and no closer `end` at that indent lies between). Treat `property` like `test`. Do not run on a test line that is a `@tag`/`@moduletag` line unless it directly precedes the `test`.

Always also offer the whole file as the alternative; ask only if the user did not state which they want (default: the scope above, no question).

## 3. Get the run command from the project

Do not hardcode the command. Find the project root (`vim.fs.root(path, 'mix.exs')`) and read `<root>/.github/copilot-instructions.md` (fallback: `<root>/AGENTS.md`, `<root>/README.md`, then the user's global instructions) for the documented container test command. It will look like:

```
<container-wrapper> <args> mix test [path[:line]]
```

Substitute the path relative to the project root and `:line`. Take the wrapper, its arguments and the service name exactly as documented. If no command is documented, ask rather than guess.

Rules for running it:
- Run from the project root (`cd <root> &&`).
- Pass `mix test ...` as direct arguments. Do NOT wrap it in `sh -c '...'`: some wrappers swallow the output when you do.
- Never run on the host with a bare `mix test` when the project says tests must run in a container.
- If it fails with `lock mismatch: the dependency is out of date`, run the documented wrapper with `mix deps.get` once, then retry (container dependencies can be stale).
- Use a sync bash call with a generous `initial_wait` (120+ s); long runs finish in the background and you are notified.

## 4. Report

- Summarise in 2-4 lines: what ran (file:line or whole file), pass/fail counts from the `Finished in ... / N tests, M failures` line, and the first failing assertion message with its `file:line`.
- On failure, put failures in the quickfix list and open it only if the user asks to see it. Parse ExUnit output lines of the form `  1) test name (Module)` followed by `test/path_test.exs:LINE` and use those as items (`filename` = absolute path, `lnum`, `text` = test name and the first assertion line):

```
nvim-rpc lua "vim.fn.setqflist({}, ' ', {title='ExUnit failures', items={{filename='/abs/test/foo_test.exs', lnum=18, text='test name: Expected truthy, got nil'}}}) return #vim.fn.getqflist()"
```

- Do not touch the user's windows or tabs; do not `copen` unless asked. Do not leave extra buffers.
- On success, say so briefly. Do not paste full output.

## Notes

- A flaky or order-dependent failure: re-run the same command once with `--seed 0` only if asked; otherwise report the seed shown in the output.
- Compile errors before tests start are reported as such, with the first error and its file:line.
- Property tests: `file:line` works the same.
