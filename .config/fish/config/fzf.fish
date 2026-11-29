# fzf for fish is PatrickF1/fzf.fish plus the functions bound in fish_user_key_bindings.

# fzf.fish's file search (ctrl-o) also lists dot files.
set -g fzf_fd_opts --hidden --exclude .git

# Colours follow the Ghostty theme. Solarized Dark - Vivid uses solarized-osaka.nvim's colours, from its
# extras/fzf/solarized_osaka_dark.sh without bg and gutter, which would paint an opaque block over the
# translucent terminal. Otherwise they are the Kanagawa Dragon colours of fzf/config, which zsh reads.
set -e FZF_DEFAULT_OPTS_FILE # inherited from zsh, it would add that file's layout options
switch (_prompt_ghostty_theme)
    case 'Solarized Dark - Vivid'
        set -gx FZF_DEFAULT_OPTS "--color=dark \
            --color=bg+:#002c38 --color=border:#063540 --color=fg:#9eabac --color=header:#c94c16 \
            --color=hl+:#c94c16 --color=hl:#c94c16 --color=info:#637981 --color=marker:#c94c16 \
            --color=pointer:#c94c16 --color=prompt:#c94c16 --color=query:#9eabac:regular \
            --color=scrollbar:#063540 --color=separator:#063540 --color=spinner:#c94c16"
    case '*'
        set -gx FZF_DEFAULT_OPTS '--color=16,border:#625e5a,bg+:#282727'
end

# fzf.fish applies its own look only while FZF_DEFAULT_OPTS is unset, and the colours set it. This is
# the plugin's _fzf_wrapper (v11.0) with the colours added after its defaults; defined here, the
# plugin's file is never autoloaded.
function _fzf_wrapper --description "Run fzf with fzf.fish's defaults and the theme colours"
    set -f --export SHELL (command --search fish)
    set -f --export FZF_DEFAULT_OPTS "--cycle --layout=reverse --border --height=90% --preview-window=wrap --marker=\"*\" $FZF_DEFAULT_OPTS"
    fzf $argv
end
