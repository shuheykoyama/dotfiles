function git_switch_branch --description "Switch git branch using fzf"
    if not git rev-parse --is-inside-work-tree >/dev/null 2>&1
        echo "Not in a git repository"
        return 1
    end

    # Full ref names, so that remotes' HEAD (shown as "origin") and a detached HEAD, neither of which
    # `git switch` accepts, are not offered.
    set -l branch (git for-each-ref --format='%(refname)' refs/heads refs/remotes | \
        string match -v -r '^refs/remotes/[^/]+/HEAD$' | \
        string replace -r '^refs/(heads|remotes/[^/]+)/' '' | \
        sort -u | \
        fzf --height=40% --reverse --prompt="Switch to branch: ")

    if test -n "$branch"
        git switch $branch
        commandline -f repaint
    end
end
