---
name: elixir-test-module
description: Open the ExUnit test module that belongs to an Elixir module in the user's running Neovim (lib/foo/bar.ex -> test/foo/bar_test.exs). Use when the user asks to open, jump to, or find the test (or tests) for a module/file/buffer. Builds on the nvim-rpc skill.
---

# Open an Elixir module's test in Neovim

Load `nvim-rpc` first and follow its rules (`nvim-rpc` helper, `$NVIM`, never touch the CLI terminal buffer, absolute paths, ask before closing or writing).

## Convention

For an Elixir source file, the test is found by all three of:

1. Path: same directory structure, but rooted at `test/` instead of `lib/`.
2. File name: same name with `_test` added before the extension, and the extension is `.exs`.
   `lib/my_app/foo/bar.ex` -> `test/my_app/foo/bar_test.exs`
3. Module name: the module defined in the source with `Test` appended, as written inside the test file.
   `MyApp.Foo.Bar` -> `MyApp.Foo.BarTest`

Rules 1 and 2 locate the file. Rule 3 confirms it: check the file for `defmodule <Module>Test`. If the file exists but defines a different module, or does not exist, do not guess; see "Not found".

Umbrella or nested apps: take the source path relative to its project root (the directory holding `mix.exs`), and look under that same project's `test/`. Do not search other apps.

## Steps

### 1. Gather state (read-only)

Over RPC, collect:
- The user's current tab, to return to it at the end: `vim.api.nvim_get_current_tabpage()`.
- Listed buffers (`vim.fn.getbufinfo({buflisted=1})`) with name, `filetype` and `windows`. Ignore terminal, ministarter and other non-file buffers.
- The previous buffer: the buffer in the window you reach with `wincmd p` from the CLI terminal (see `nvim-rpc` "Cursor and file in the user's previous window"). Fallback: `#`, then the most recently used listed buffer.

### 2. Decide which modules to look for

For each open `.ex` file (not `.exs`) work out its test path and check whether that test is already open in a window.

- If the previous buffer is an Elixir module (`.ex`, filetype `elixir`, path under `lib/`) and its test is not already open, ask whether to use it. Show its path.
- Otherwise, or if the user says no, list the open Elixir modules whose test is NOT already open and ask which ones (multi-select, nothing selected by default), using paths relative to the project root as labels.
- Modules whose test is already open need no question; tell the user where it is (tab number) and offer to jump to it instead of opening a duplicate.
- If there are no open Elixir modules at all, ask for a module name or path as free text.

Never ask in plain text; use `ask_user`.

### 3. Ask how to display it

One `ask_user` question, applied to all selected modules unless the user says otherwise:

- `split-existing`: reuse an existing split in the previous tab; load the test into the other window of that tab instead of making a new window. Never replace a window that has `diff` set (or any window you did not just open for this purpose); fall back to `split-new` in a new tab and say so.
- `split-new`: open a new split in the previous tab, next to the module (`rightbelow vsplit`).
- `tab`: open each test in a new tab (`tabedit`).

Default to `split-new`. "Previous tab" is the tab holding the module's window if it is open, otherwise the most recently visited tab (`vim.fn.tabpagenr('#')`). If that is the CLI terminal's own tab, say so and use `tab` instead of splitting the CLI terminal.

### 4. Open

Resolve and verify every test path exists first, then open:

- `split-new`: `nvim_set_current_tabpage(<prev>)`, `nvim_set_current_win(<module window>)`, `rightbelow vsplit <test path>`. For several tests, stack them with `rightbelow split` rather than making many narrow columns.
- `split-existing`: `nvim_win_set_buf(<other window>, vim.fn.bufadd(<test path>))` (then `bufload`). If the tab has only one window, fall back to `split-new` and say so.
- `tab`: `tabedit <test path>`.

Leave the cursor at line 1 unless the user asks for the first `test`/`describe`.

### 5. Finish

- Jump back to the tab the user was on before you started (`nvim_set_current_tabpage`), unless they asked to be taken to the test. Verify with `nvim_tabpage_get_number`.
- Report in one or two lines: which tests were opened and where (tab/split), and which were skipped and why.
- Leave no extra hidden buffers, quickfix lists or tabs behind.

## Not found

- File missing: say which path you looked for. Offer to create it (ask first) or to look for a differently named file (`find test -name '<name>_test.exs'` in the same project). Do not open another module's test silently.
- File exists but its `defmodule` is not `<Module>Test`: report what it defines and ask whether to open it anyway.
- Source not under `lib/` (`.exs` scripts, `priv/`, `config/`): there is no convention; say so and ask.
- Source file with several modules: use the primary one (matching the file name) and mention the others.

## Finding the module name

Read it from the file, not the path: `nvim_buf_get_lines(buf, 0, -1, false)` and match `^%s*defmodule%s+([%w%.]+)`. Take the first match unless one matches the path-derived name. Compare with the test file's `defmodule`.

## Path helper

```
nvim-rpc lua "local p = vim.api.nvim_buf_get_name(<buf>) local root = vim.fs.root(p, 'mix.exs') local rel = p:sub(#root + 2) local t = rel:gsub('^lib/', 'test/'):gsub('%.ex$', '_test.exs') return root .. '/' .. t"
```

Check `vim.uv.fs_stat` on the result before opening.
