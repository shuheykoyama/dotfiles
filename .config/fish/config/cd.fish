function __ls_after_cd__on_variable_pwd --on-variable PWD
    if status --is-interactive
        ls -hlF $PWD
    end
end

# Replaces the ryoppippi/bdf.fish plugin's bdf (cd to a parent directory chosen with fzf). Upstream
# fails when a path component starts with "-", splits paths at spaces, and previews with lsd.
# Defined here so the plugin file is never autoloaded and `fisher update` cannot revert it.
function bdf --description 'cd to a parent directory chosen with fzf'
    test "$PWD" = /; and return
    set -q BDF_SELECTOR; or set -l BDF_SELECTOR fzf
    set -q BDF_LS; or set -l BDF_LS "eza -a --color=always --icons"
    set -l parents
    set -l dir $PWD
    while test "$dir" != /
        set dir (path dirname -- $dir)
        set -a parents $dir
    end
    set -l selected (printf '%s\n' $parents | $BDF_SELECTOR --preview "$BDF_LS {}" --select-1)
    test -n "$selected"; and cd -- $selected
end
