function git_switch_branch --description "Switch git branch using fzf"
    # `__fish_echo` prints below the command line and redraws the prompt; a plain echo from a key
    # binding is overwritten by the repaint.
    set -l root (git rev-parse --show-toplevel 2>/dev/null)
    or begin
        __fish_echo echo "git_switch_branch: not in a git repository"
        return 1
    end
    # jj owns the working copy of its repositories, so switching with git is refused there.
    if test -d $root/.jj
        __fish_echo echo "git_switch_branch: this is a jj repository, use jj (e.g. jj new <bookmark>)"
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
        # git's messages, errors included, stay visible above the redrawn prompt.
        __fish_echo git switch $branch
    else
        commandline -f repaint
    end
end
