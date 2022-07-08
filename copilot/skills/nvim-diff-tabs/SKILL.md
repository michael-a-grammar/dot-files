---
name: nvim-diff-tabs
description: Open vimdiff tabs in the user's running Neovim - diff matching files between two directories, diff a git branch's changed files against master, or close diff tabs that have no differences. Use when the user asks to diff/compare directories or a branch in vim/nvim. Builds on the nvim-rpc skill.
---

# Diff tabs in Neovim

Load `nvim-rpc` first and follow its rules, including its tab rule: record the current tab first and jump back to it after opening everything, so the user stays in the CLI terminal's tab.

Diff matching files from two directories (vimdiff), one tab per differing file:
1. List files present in both dirs (same relative path) with `comm -12` or a shell loop; skip identical ones with `diff -q`. Report skipped and one-sided files.
2. If many files differ, confirm the approach with the user first (one tab per file, or one tab with the rest in the arglist).
3. For each: `nvim-rpc ex "tabedit <dirA>/<f> | vert diffsplit <dirB>/<f>"`.
4. `:diffsplit` already enables `scrollbind`, `cursorbind` and `diff` in both windows, so mouse-wheel scrolling is linked with no extra setup. Verify with `vim.wo[w].scrollbind`.
5. `tabedit` inserts after the current tab, so tab order may not match creation order; list tabs with `nvim_list_tabpages()` before describing positions. Useful keys for the user: `]c` / `[c` next/prev change, `do` / `dp` obtain/put, `:diffoff!` to leave diff mode.

Diff a branch's changed files against master (one tab per file, master on the LEFT, working copy on the right):
1. List files: `git diff --name-only --diff-filter=M origin/master...HEAD` (modified), `--diff-filter=A` (new), `--diff-filter=D` (deleted).
2. For each modified file write the master version to `/tmp/master-<repo>/<path>` with `git show origin/master:<path>`.
3. Open with the master copy on the left: `nvim-rpc ex "tabedit /tmp/master-<repo>/<f> | rightbelow vert diffsplit <repo>/<f>"`. Plain `vert diffsplit` puts the new window on the LEFT (unless `splitright`), which would put master on the right. If a tab is already open the other way round, swap with `wincmd x` via `nvim_win_call`, then verify with `win_screenpos` that the left window's buffer is the `/tmp/master-` one and `scrollbind` is still set. Note the working copy is then the second window, so edits there still work normally.
4. New files: plain `tabedit` (no master version). Deleted files: no tab, just mention them.
5. Do not create extra tabs, hidden buffers or quickfix lists on the side. Mention the `/tmp` location.

Close diff tabs with no differences (only when the user asks):
- Detect "no difference" on BOTH windows. Checking only the left window with `diff_hlID` misses lines that exist only on the right (they show as filler on the left), which wrongly looks identical. Safer: compare the two buffers' lines directly, e.g. `vim.text.diff(table.concat(a,'\n')..'\n', table.concat(b,'\n')..'\n')` returns an empty string when equal, or run `diff -q` on the files. Remember `diffopt` may ignore whitespace, so use the same option the user sees if that matters.
- Before closing, check no buffer is `modified`. Then `tabclose N` and `nvim_buf_delete(buf, {})` for buffers no longer shown in any window (`#vim.fn.win_findbuf(buf) == 0`). Close from the highest tab number down so numbers don't shift.
- If a tab was closed by mistake, reopen it with `tabedit <a> | vert diffsplit <b>`.
- Report what was closed and what was kept, with the reason.

