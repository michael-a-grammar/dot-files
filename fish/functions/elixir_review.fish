function elixir_review --description 'Review changed Elixir code against my style standards'
    set -l root (git rev-parse --show-toplevel)
    or return

    set -l base $argv[1]

    if not set -q argv[1]
        set base (git_main_or_master)[1]
    end

    set -l merge_base (git merge-base "$base" HEAD)
    or return

    set -l pathspecs ':/*.ex' ':/*.exs'
    set -l untracked (git -C $root ls-files --others --exclude-standard -- $pathspecs)
    set -l tmp (mktemp -d)

    git diff $merge_base -- $pathspecs >$tmp/changes.diff

    if not test -s $tmp/changes.diff; and not set -q untracked[1]
        echo "no Elixir changes since $base"
        rm -r $tmp
        return
    end

    set -l prompt "Review the Elixir changes in $root. The diff is in $tmp/changes.diff: report only on its changed lines."

    if set -q untracked[1]
        set prompt "$prompt Also review these new files in full: "(string join ', ' -- $untracked)
    end

    copilot --agent elixir-reviewer \
        --add-dir $root \
        --add-dir $tmp \
        --add-dir ~/.copilot/skills/elixir-style \
        -p $prompt

    set -l review_status $status

    rm -r $tmp

    return $review_status
end
