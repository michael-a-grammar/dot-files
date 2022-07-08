---
name: nvim-rpc
description: Interact with the user's running Neovim over RPC (open files, jump to locations, fill quickfix, read buffers/diagnostics/selection, inspect mappings and commands, look up Ex commands and Neovim docs). Use whenever the user asks to do something "in vim/nvim/the editor".
---

# Driving Neovim over RPC

Neovim 0.12.x. The CLI runs inside a Neovim `:terminal` (the "CLI terminal"), so `$NVIM` is the server socket. If it is empty, ask the user for `:echo v:servername`.

## Helper

`nvim-rpc` (in `~/.local/bin`) wraps `nvim --server "$NVIM" --remote-expr`:

```
nvim-rpc lua  'return vim.api.nvim_buf_get_name(0)'   # Lua chunk; tables come back as JSON
nvim-rpc ex   'tabedit /abs/path/file.ex'              # Ex command (execute())
nvim-rpc expr 'getcwd()'                               # Vimscript expression
```

Only return values are printed, so always `return` something from Lua chunks. Returned tables are JSON-encoded automatically.

## Rules

- The current buffer/window is the CLI terminal. Resolve the buffer you are meant to act on (the previous window via `wincmd p`/`#`, or `vim.fn.getbufinfo({buflisted=1})`) and refer to it by buffer id in every call, never `%`/`0`. If it is ambiguous, ask which buffer.
- Reading state is always fine. Ask before: writing buffers, `:write`/`:wall`, closing buffers/windows/tabs, `:quitall`, `:restart`, or anything that could kill this session. Check `vim.bo[buf].modified` first.
- Open things in a new tab (`:tabedit`) rather than disturbing the user's windows.
- Ask questions with `ask_user`, never in plain text.
- mini.pick / mini.files / mini.starter are interactive UIs; never drive them.
- Avoid `--remote-send` (types keys). Use the API.
- Use absolute paths.

## Verify before using an Ex command or API you are unsure of

1. Defined here? `nvim-rpc expr "exists(':CommandName')"` (2 = exists, 0 = no).
2. List user/plugin commands: `nvim-rpc lua "return vim.tbl_keys(vim.api.nvim_get_commands({}))"`.
3. Read the docs from disk. Runtime dir: `nvim-rpc expr '$VIMRUNTIME'`. Help files live in its `doc/`: `index.txt` lists every Ex command, `api.txt` the API, plus `lua.txt`, `lsp.txt`, `diagnostic.txt`, `options.txt`, `news.txt`. Find a tag with `grep -n '^:tabedit' "$VIMRUNTIME/doc/tags"`, then grep that file for `\*:tabedit\*`.
4. Version-specific APIs: `nvim-rpc lua "return vim.version()"`.

## Introspect the user's setup

- Mapping: `nvim-rpc lua "return vim.fn.maparg('<Leader>ff','n',false,true)"`; origin of a mapping: `nvim-rpc ex 'verbose nmap <Space>ff'`.
- All normal mappings: `nvim-rpc lua "return vim.api.nvim_get_keymap('n')"` (large; filter with `vim.tbl_filter`).
- Plugins: `nvim-rpc lua "return vim.tbl_map(function(p) return p.spec.name end, vim.pack.get())"`.
- Options: `nvim-rpc expr '&shiftwidth'`, `nvim-rpc lua "return vim.bo[<bufnr>].filetype"`.
- LSP: `vim.lsp.get_clients({bufnr=<bufnr>})` (return only names/ids, the objects are large).
- Capture messages: `nvim-rpc lua "return vim.api.nvim_exec2('messages', {output=true}).output"`.

## Recipes

Whenever you open tabs for the user: record the current tab first (`vim.api.nvim_get_current_tabpage()`), and after opening everything jump back to it with `nvim_set_current_tabpage(tp)` (verify with `nvim_tabpage_get_number`). That tab is the CLI terminal, so leave the user there; each `tabedit` otherwise steals focus.

Open file at line/col in a new tab:
`nvim-rpc ex 'tabedit +call\ cursor(42,5) /abs/path/file.ex'`

Several files in splits: `+N` cursor positions are unreliable when chaining `botright vsplit ... | split ...`. Open them, then set cursors with `nvim_win_set_cursor(win, {line, 0})` over `nvim_tabpage_list_wins(0)` and verify. The first listed window is the CLI terminal.

Diffing directories or a branch against master (vimdiff tabs), and closing empty diff tabs: use the `nvim-diff-tabs` skill.

Quickfix from findings:
`nvim-rpc lua "vim.fn.setqflist({}, ' ', {title='Findings', items={{filename='/abs/a.ex', lnum=10, col=1, text='msg'}}}) vim.cmd('copen') return 'ok'"`

Diagnostics for a buffer: `nvim-rpc lua "return vim.diagnostic.get(<bufnr>)"`; all to quickfix: `nvim-rpc lua "vim.diagnostic.setqflist() return 'ok'"`.

Read lines: `nvim-rpc lua "return vim.api.nvim_buf_get_lines(<bufnr>, 0, -1, false)"`.

Replace lines (ask first): `nvim-rpc lua "vim.api.nvim_buf_set_lines(<bufnr>, start0, end0, false, {'new','lines'}) return 'ok'"`.

Last visual selection (marks `'<` `'>`) in the user's buffer:
`nvim-rpc lua "local b=<bufnr> local s=vim.api.nvim_buf_get_mark(b,'<') local e=vim.api.nvim_buf_get_mark(b,'>') return vim.api.nvim_buf_get_lines(b, s[1]-1, e[1], false)"`

Cursor and file in the user's previous window:
`nvim-rpc lua "local w=vim.fn.win_getid(vim.fn.winnr('#')) return {vim.api.nvim_win_get_cursor(w), vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))}"`

Show a message to the user: `nvim-rpc lua "vim.notify('text') return 'ok'"` (mini.notify displays it).

Terminal for the user: `nvim-rpc ex 'tabnew | terminal lazygit'`. Project builds/tests still go through the project's documented container command, not the editor.

## Handy built-ins

`:tabedit`, `:vsplit`, `:botright split`, `:cexpr`/`:cfile`/`:copen`/`:cnext`, `:lopen`, `:g/pat/cmd`, `:s///`, `:bufdo`/`:windo`/`:tabdo`/`:argdo`, `:execute`, `:verbose`, `:messages`, `:marks`, `:registers`, `:jumps`, `:changes`, `:undolist`, `:Inspect`, `:InspectTree`. Use `:normal` sparingly. This config uses `vim.pack` (`:help vim.pack`), not lazy.nvim.
