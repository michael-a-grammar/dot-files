# User editor setup

I use Neovim (config in `~/.config/nvim`, a Lua config called "vamp", plugins via `vim.pack`, built on mini.nvim). When suggesting editor commands, keymaps or config, assume this setup and use Lua, not Vimscript, for config.

- Leader is `<Space>`. Escape in insert mode is `jj`. `U` is redo. `k` in normal mode is LSP hover.
- 2-space indent, `expandtab`, no wrapping.
- Normal-mode prefixes: `<Leader>q*` quit, `<Leader>w*` windows, `<Leader>y*` tabpages, `<Leader>r*` terminals (`rag` lazygit, `rad` lazydocker), `<Leader>n*` utilities (`n=` format via conform).
- LSP: `gd` definition, `lk` diagnostic float, `laa` code actions, `lac` codelens, `lar` rename.
- Terminal mode: `<C-g>` exits to normal mode.
- Treesitter plus mini.ai/mini.surround text objects. Elixir-specific objects: `A` case, `G` guard, `L` stab clause, `O` cond, `P` pipe.
- Primary languages: Elixir (LSP: expert), Lua (lua_ls, stylua), TypeScript.
- Colourscheme: catppuccin mocha. Spell languages: en_gb, en, it, es.
- Config style: `-- stylua: ignore start/end` around aligned blocks, helper modules in `lua/vamp/lib`.

## mini.nvim details (lua/vamp/mini.lua)

- Almost everything is mini.nvim: basics, files, pick, extra, ai, surround, operators, clue, completion, snippets, diff, git, jump/jump2d, move, bracketed, sessions, visits, statusline, notify, hipatterns, indentscope, splitjoin, trailspace, align, comment, cursorword.
- Which-key style menus come from mini.clue. Leader groups: `a` notify, `c` treesitter context, `f` navigation/files, `g` git (buffer), `@` git (working dir), `h` history, `i` map, `k` option toggles, `n` buffer, `q` quit, `r` terminal, `s` visits, `t` buffers, `u` sessions, `v` vim, `w` windows, `x` text (`xs` surround), `y` tabpages.
- Pickers (mini.pick): `<Leader><Space>` files, `<Leader>/` live grep, `<Leader>*` grep word, `<Leader><` buffers, `<Leader>,` buffers in cwd, `<Leader>'` resume, `<Leader>?` help. File explorer (mini.files): `<Leader>l`, `<Leader>ff` (buffer dir), `<Leader>ft` (cwd).
- mini.ai: `ap`/`ip` are around/inside *last* (not next). Custom objects: `f` function, `k` block, `o` conditional/loop, `a` argument, `c` call, `d` diagnostic, `i` indent, `.` line, `%` buffer, `#` number.
- mini.surround: last-surround suffix is `p`; surround actions are also under `<Leader>xs{a,d,h,r}`.
- Keyboard layout is Colemak (not QWERTY); keep this in mind when suggesting key positions or ergonomics. mini.jump2d labels follow Colemak home-row order.

## Controlling Neovim over RPC

Use the `nvim-rpc` skill and the `nvim-rpc {lua|ex|expr} <code>` helper (`~/.local/bin/nvim-rpc`) for editor tasks. Before using an Ex command or API I'm unsure of, check it against `$VIMRUNTIME/doc` (get the path with `nvim-rpc expr '$VIMRUNTIME'`) or `exists(':Cmd')` rather than relying on memory.

I usually run Copilot CLI inside a Neovim `:terminal` buffer, so `$NVIM` holds the server socket (e.g. `/run/user/1000/nvim.<pid>.0`). Verified working with Neovim 0.12.5. If `$NVIM` is empty, ask the user for the socket path (or to run `:echo v:servername`) instead of guessing.

- Query/act with `nvim --server "$NVIM" --remote-expr '<vimscript expr>'`. For Lua use `luaeval(...)`, e.g. `nvim --server "$NVIM" --remote-expr "luaeval('vim.api.nvim_buf_get_name(0)')"`. Wrap multi-statement Lua in an IIFE and return a string/number/JSON (`vim.json.encode(...)`), since only the return value is printed.
- Run Ex commands with `--remote-expr "execute('edit +42 path/to/file')"`. `--remote-send` types keys into the editor, so use it only when there is no API alternative.
- The CLI terminal is the current buffer, so `%`/`bufnr('%')` refers to it. To act on the user's code, target the previous window/buffer explicitly (`wincmd p`, `#`, or `getbufinfo({'buflisted':1})`) and never assume the current buffer.
- Prefer APIs over key simulation: `nvim_buf_get_lines`/`nvim_buf_set_lines`, `vim.diagnostic.get()`, `vim.lsp.get_clients()`, `getqflist()`, `vim.fn.getreg()`, `nvim_list_wins()`.
- Opening things for the user: `:edit` / `:tabedit` to open files at a line, `:cexpr`/`setqflist` to populate quickfix with findings, `vim.diagnostic.setqflist()`. Prefer new tabs (`:tabedit`) so my window layout isn't disturbed. mini.pick/mini.files are interactive UIs, so never drive them over RPC.
- The shell is fish and the cwd tracks the project (mini.misc auto-root), so use absolute paths in RPC commands.
- Safety: reading state is always fine. Ask before writing into buffers, saving (`:write`, `:wall`), closing buffers/windows, or running `:quitall`/`:restart` (`<Leader>qq`, `<Leader>qf`, `<Leader>qr`), because that could kill this session. Unsaved buffers may exist; check `&modified` first and prefer `nvim_buf_set_lines` edits without saving unless asked.
- Project builds/tests run the way the project documents (usually a container command in its `.github/copilot-instructions.md`), never via RPC into the CLI terminal.
