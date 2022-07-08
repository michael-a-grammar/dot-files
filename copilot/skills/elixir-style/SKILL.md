---
name: elixir-style
description: The user's Elixir style guide. Use whenever writing, editing, refactoring or reviewing Elixir code (.ex, .exs, scripts included), or when asked to apply or check "the style guide".
---

# Elixir style

A condensed checklist of https://github.com/christopheradams/elixir_style_guide (CC BY 3.0), plus the user's own preferences. Read the full rule (with examples) there if one is unclear or disputed.

- Reviewed commit: `1f2fdf68fe54af49a92bf7c1e876dd7fc8c8b149`
- Last checked: 2026-12-22

## Check for upstream changes

When using this skill, if "Last checked" is more than 30 days old:

1. Get the latest commit that touched the guide:

   ```
   gh api 'repos/christopheradams/elixir_style_guide/commits?path=README.md&per_page=1' --jq '.[0].sha'
   ```

2. If it matches "Reviewed commit", set "Last checked" to today and carry on.
3. If it differs, read the changes:

   ```
   gh api repos/christopheradams/elixir_style_guide/compare/<reviewed>...<latest> --jq '.files[] | select(.filename == "README.md") | .patch'
   ```

   Tell the user which rules changed. Ignore typos, links and translations. Ask before changing the checklist; once settled, update "Reviewed commit" and "Last checked".

If the check fails (offline, no auth), say so, carry on with this checklist and leave the date alone. Also run it whenever the user asks.

## Precedence

The user's preferences, then this checklist. If a repo's own formatter or lint config or established convention conflicts, follow the repo and say so.

## User preferences

- `@spec` on every function, private ones included.
- Arrow-clause (`->`) results on their own line.
- Named keyword options at call sites (`indent: n`), not bare positional values.
- Prefer `do ... end` blocks in most cases: an `if` or `for` whose `do:` wraps onto a new line becomes a block; one that fits on one line can stay. When applying this to existing code, list the candidates and ask which to convert.
- Group one-line `@type`s together with no blank lines between them, and keep multiline types (such as a struct `t`) separate, after the group. This takes priority over alphabetical order.
- A function written with `do:` that runs onto a new line becomes a `do ... end` block. This overrides the guide's `long-dos` rule.

## Formatting

The formatter handles most of this; run it. Lines are at most 98 characters.

- No blank line directly after `defmodule`. Use blank lines to split a function into logical paragraphs.
- A function's `do:` stays on the same line as its head; otherwise use a `do ... end` block (see user preferences).
- Blank line after a multiline assignment.
- Multiline lists, maps and structs: one element per line, brackets on their own lines, opening bracket on the assignment line.
- If any `case`/`cond` clause is multiline, make them all multiline, separated by blank lines.
- Multiline `with`: align the clauses; use block syntax if the body is multiline or there is an `else`.
- Comments go above the line, with one space after `#`.
- Omit optional keyword list brackets.

## Expressions

- Group one-line clauses of the same function together; separate multiline ones with blank lines.
- With more than one multiline clause, use no one-line clauses for that function.
- Pipe to chain calls, but never for a single step. Start a pipeline with a bare value, not a call with arguments.
- Parentheses on calls (including zero-arity and in pipelines) and on `def`s with arguments; none on `def`s without.
- One-line `if`/`unless` uses `do:`. Never `unless` with `else`.
- Catch-all `cond` clause is `true`.

## Naming

- `snake_case` for atoms, functions, variables and files; `CamelCase` for modules, acronyms uppercase.
- Booleans end in `?`; guard-safe checks start with `is_`.
- No private function sharing a public one's name; avoid `name`/`do_name` pairs.

## Comments

- Prefer expressive code. Comments longer than a word are capitalised and punctuated, at most 100 characters per line.
- Annotations (`TODO`, `FIXME`, `OPTIMIZE`, `HACK`, `REVIEW`) go above the code as `KEYWORD: note`.

## Modules

- One module per file, unless used only internally. Keep a single-file script as one file.
- Directories mirror module nesting. Avoid repeated fragments in names.
- Order, with a blank line between groups, terms sorted alphabetically: `@moduledoc`, `@behaviour`, `use`, `import`, `require`, `alias`, module attributes, `defstruct`, `@type`, `@callback`, `@macrocallback`, `@optional_callbacks`, then macros, guards and functions.
- Refer to the current module as `__MODULE__`, or alias it.

## Docs and types

- `@moduledoc` (or `@moduledoc false`) on the line after `defmodule`, followed by a blank line. Heredocs with markdown.
- Keep `@typedoc` with its `@type`, pairs separated by blank lines. Long unions go one member per line.
- A module's main type is `t`.
- `@spec` sits directly above the function, after `@doc`, with no blank line.

## Structs, errors, data

- `defstruct`: `nil` fields as atoms first, then keyword defaults; no brackets for a pure keyword list.
- Exception names end in `Error`. Error messages are lowercase with no trailing punctuation.
- Use keyword list shorthand. Maps use `key:` when all keys are atoms, otherwise `=>` for every key.
- Match string prefixes with `<>`, not binary patterns.

## Metaprogramming and tests

- No needless metaprogramming.
- In ExUnit assertions the tested expression goes left and the expected value right, unless it is a pattern match.
