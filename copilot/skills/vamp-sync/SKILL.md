---
name: vamp-sync
description: Update the plugins used by the user's Neovim config (vamp, at ~/dev/me/vamp) and merge new or changed upstream config from MiniMax (~/dev/src/MiniMax). Use when the user asks to update/upgrade vim/nvim plugins, bump the lockfile, sync/merge/pull in MiniMax changes, or check what changed upstream.
---

# vamp: plugin updates and MiniMax merge

Paths:
- vamp repo: `~/dev/me/vamp` (config lives in `src/`; `~/.config/nvim` holds symlinks into it, and `nvim-pack-lock.json` is symlinked to the repo root copy).
- MiniMax: `~/dev/src/MiniMax` (upstream `https://github.com/nvim-mini/MiniMax`, blobless clone). Use `configs/nvim-0.12/` (the user runs 0.12.x; check `nvim --version` and `ls configs/` in case a newer dir fits).
- Sync marker: `~/.copilot/skills/vamp-sync/last-synced` — one line, the MiniMax commit vamp was last reconciled with. If missing, ask the user with `ask_user` for a baseline commit, or offer the commit nearest the date of vamp's first commit; never guess silently.

vamp is a *highly customised* derivative. Never overwrite vamp files with upstream ones. Review upstream diffs and port only what makes sense.

## Structure mapping

| MiniMax (`configs/nvim-0.12/`) | vamp (`src/`) |
| --- | --- |
| `plugin/10_options.lua` | `lua/vamp/config/settings.lua` |
| `plugin/20_keymaps.lua` | `lua/vamp/config/keymaps.lua` (plus `autocmds.lua`) |
| `plugin/30_mini.lua` | `lua/vamp/mini.lua`, `lua/vamp/mini/` |
| `plugin/40_plugins.lua` | `lua/vamp/plugins.lua` |
| `init.lua` (helpers: `now`, `later`, `now_if_args`, `on_packchanged`, Neovim version check) | `init.lua`, `lua/vamp/init.lua`, `lua/vamp/lib/{safely,on_packchanged,new_autocmd,...}.lua` |
| `after/{ftplugin,lsp,snippets}` | `after/...` (same layout) |
| `snippets/` | `snippets/` |
| `nvim-pack-lock.json` | `~/dev/me/vamp/nvim-pack-lock.json` (vamp's own; do not copy upstream's) |

Primary focus: `mini.lua` and `plugins.lua`. `vamp` uses its own wrappers (`safely.now/later/now_if_args`, `lib.on_packchanged`), `-- stylua: ignore start/end` aligned blocks, and the user's keymap/leader conventions (see the user's global instructions). Translate upstream snippets into those idioms.

## Workflow A: update plugins

1. Check `git -C ~/dev/me/vamp status -sb` is clean (or note unrelated changes).
2. Update headlessly where possible. `vim.pack.update()` normally opens a confirmation buffer; use `force`:
   `nvim --headless -c 'lua vim.pack.update(nil, { force = true })' -c 'qa'`
   (verify against `:h vim.pack.update()` in `$VIMRUNTIME/doc` if unsure). Alternatively, tell the user to run `:lua vim.pack.update()` and `:write` themselves — do not drive it over RPC without asking.
3. Show what changed: `git -C ~/dev/me/vamp --no-pager diff nvim-pack-lock.json`, summarised per plugin old→new rev. For notable plugins (mini.nvim, nvim-treesitter, catppuccin, conform, mason) offer to fetch release notes/CHANGELOG (`gh`, or the plugin's checkout under `~/.local/share/nvim/site/pack/core/opt/<name>`).
4. Sanity check: `nvim --headless -c 'qa'` and look for errors.
5. Offer to commit as `feat: update 'nvim-pack-lock.json'` (matches MiniMax/vamp style; include the Co-authored-by trailer). Don't commit without being asked.

## Workflow B: merge MiniMax changes

1. `git -C ~/dev/src/MiniMax pull --ff-only` (record `git rev-parse HEAD` as NEW). Read BASE from `last-synced`.
2. If BASE == NEW, report "up to date" and stop.
3. List changes: `git -C ~/dev/src/MiniMax --no-pager log --oneline BASE..NEW -- configs/nvim-0.12`, and read CHANGELOG.md. Then per mapped file: `git --no-pager diff BASE..NEW -- configs/nvim-0.12/<file>`.
4. For each hunk, read the corresponding vamp file and classify: **apply** (new feature/fix/option that fits), **adapt** (apply using vamp idioms/keymaps/names), **skip** (conflicts with deliberate vamp customisation, or already present), **ask** (ambiguous, keymap collisions, behaviour changes). Check keymap collisions against `keymaps.lua` and `mini.lua` clue groups.
5. Also watch for: new/removed plugins in `40_plugins.lua` (a new plugin means a new `add` block in `plugins.lua`; the lockfile gains it on next start/update), new `after/` files, `init.lua` helper changes (compare with `lua/vamp/lib/`), minimum Neovim version bumps, and a new `configs/nvim-0.13`-style directory.
6. Present a concise table of hunks with proposed action; ask with `ask_user` for "ask" items and for a go-ahead before large edits. Then make surgical edits, preserving `-- stylua: ignore` alignment; run `stylua` (config: `stylua.toml`) on changed files if available.
7. Validate: `nvim --headless -c 'qa'` for load errors. Fix what you broke.
8. Write NEW to `last-synced` only after the merge is done (including deliberate skips). Offer a commit like `feat: merge MiniMax changes up to <short sha>`; don't commit unprompted.

## Notes
- The user runs Neovim with this CLI inside it; never `:quitall`/restart it. Suggest `<Leader>qr` afterwards if needed.
- Never copy upstream `nvim-pack-lock.json` into vamp.
- Keep summaries brief: counts of applied/adapted/skipped, plus anything needing the user's decision.
