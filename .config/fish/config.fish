set -gx LC_ALL "en_US.UTF-8"
set -gx BASH_SILENCE_DEPRECATION_WARNING 1

# define XDG paths
set -q XDG_CONFIG_HOME || set -gx XDG_CONFIG_HOME $HOME/.config
set -q XDG_DATA_HOME || set -gx XDG_DATA_HOME $HOME/.local/share
set -q XDG_CACHE_HOME || set -gx XDG_CACHE_HOME $HOME/.cache

# define fish config paths
set -g FISH_CONFIG_DIR $XDG_CONFIG_HOME/fish
set -g FISH_CONFIG $FISH_CONFIG_DIR/config.fish

# Setup only a person at a prompt needs is guarded with `status is-interactive`: Tide's prompt
# process, fzf previews and scripts run this file too.
if status is-interactive
    # load user config (functions/ is auto-loaded by Fish)
    for file in $FISH_CONFIG_DIR/config/*.fish
        source $file
    end

    # theme (syntax highlighting): follows the Ghostty theme
    # fish installs its default theme before config.fish runs, tagged --theme=default. When that tag is
    # gone, an earlier source of this file replaced it (`sc` after a theme switch): reset first so
    # variables only the other theme defines do not linger.
    if not contains -- --theme=default $fish_color_command
        for var in (set --names | string match -r '^fish_(pager_)?color_\w*')
            set -eg $var
        end
        fish_config theme choose default
    end
    switch (_prompt_ghostty_theme)
        case 'Solarized Dark - Vivid'
            source $FISH_CONFIG_DIR/themes/fish-3.3-default.fish
        case '*'
            source $FISH_CONFIG_DIR/themes/kanagawa.fish
    end
end

# general bin paths
fish_add_path $HOME/.local/bin
fish_add_path --path $HOME/go/bin
fish_add_path "$HOME/bin"
fish_add_path "$HOME/.cargo/bin"
fish_add_path "$HOME/.antigravity/antigravity/bin"

# arch-specific paths (Intel: /usr/local, arm64: /opt/homebrew)
if test (uname -m) = arm64
    fish_add_path /opt/homebrew/opt/curl/bin
else
    fish_add_path /usr/local/opt/curl/bin
end

# Java - Not in use right now, so commenting out below.
# set -gx _JAVA_OPTIONS "-Dfile.encoding=UTF-8"
# if type -q /usr/libexec/java_home
#     set -gx JAVA_HOME (/usr/libexec/java_home -v "20")
# end

# pnpm
set -gx PNPM_HOME "$HOME/Library/pnpm"
fish_add_path "$PNPM_HOME/bin"

# bun
set -gx BUN_INSTALL "$HOME/.bun"
fish_add_path "$BUN_INSTALL/bin"
fish_add_path "$HOME/.cache/.bun/bin"

# Haskell (GHCup)
set -q GHCUP_INSTALL_BASE_PREFIX[1]; or set GHCUP_INSTALL_BASE_PREFIX $HOME
fish_add_path $HOME/.ghcup/bin
fish_add_path $HOME/.cabal/bin

# Google Cloud SDK
fish_add_path $HOME/google-cloud-sdk/bin

# c / c++
set -gx USE_CCACHE 1
set -gx CCACHE_DIR $HOME/.ccache

# Secretive
set -l SSH_SECRETIVE_SSH_SOCK $HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh
test -e $SSH_SECRETIVE_SSH_SOCK && set -x SSH_AUTH_SOCK $SSH_SECRETIVE_SSH_SOCK

# Homebrew decides PATH's order. A non-interactive shell started from an activated shell (Tide's
# prompt, previews, scripts) inherits that order and keeps it; MISE_SHELL marks such a shell.
if status is-interactive; or not set -q MISE_SHELL
    # What `brew shellenv fish` prints, written out so that brew is not started by every shell (see
    # Library/Homebrew/cmd/shellenv.sh). Like it, do nothing when Homebrew already leads PATH.
    set -l brew_prefix /usr/local
    set -l brew_repository /usr/local/Homebrew
    if test (uname -m) = arm64
        set brew_prefix /opt/homebrew
        set brew_repository /opt/homebrew
    end

    if test -x $brew_prefix/bin/brew; and test "$PATH[1] $PATH[2]" != "$brew_prefix/bin $brew_prefix/sbin"
        set -gx HOMEBREW_PREFIX $brew_prefix
        set -gx HOMEBREW_CELLAR $brew_prefix/Cellar
        set -gx HOMEBREW_REPOSITORY $brew_repository
        fish_add_path --global --move --path $brew_prefix/bin $brew_prefix/sbin
        if test -n "$MANPATH"
            set -gx MANPATH (string replace -r '^:*(.*?):*$' ':$1' -- "$MANPATH")
        end
        set -q INFOPATH; or set INFOPATH ''
        set -gx INFOPATH $brew_prefix/share/info $INFOPATH
    end
end

# macOS SDK of the selected developer directory, found without running xcrun at every startup.
set -l xcode_dev

if set -q DEVELOPER_DIR
    set xcode_dev (path resolve "$DEVELOPER_DIR")
    if test -d "$xcode_dev/Contents/Developer"
        set xcode_dev "$xcode_dev/Contents/Developer"
    end
else
    set xcode_dev (path resolve /var/db/xcode_select_link)
end

set -l sdk_dir "$xcode_dev/Platforms/MacOSX.platform/Developer/SDKs"
if not test -d "$sdk_dir"
    set sdk_dir "$xcode_dev/SDKs"
end

if test -d "$sdk_dir/MacOSX.sdk"
    set -gx SDKROOT "$sdk_dir/MacOSX.sdk"
end

# Tool hooks are generated on every start rather than saved: `mise activate` writes the current PATH
# into its output, so a saved copy replaces PATH in later shells. jj's completion ships with fish
# and loads on demand.
if status is-interactive
    command -q direnv; and direnv hook fish | source
    command -q mise; and mise activate fish | source
    command -q zoxide; and zoxide init fish | source
    if command -q vivid
        set -l colors (vivid generate ansi-colorful)
        and set -gx LS_COLORS $colors
    end
else if not set -q MISE_SHELL
    # Not started from an activated shell (a GUI app, launchd): shims still resolve mise's tools.
    fish_add_path --global --move --path $HOME/.local/share/mise/shims
else
    # Started from an activated shell. At startup fish moves $fish_user_paths ahead of the inherited
    # PATH, which would let Homebrew's node or python shadow mise's: put those entries that landed
    # before mise's last directory back right after it, keeping the rest of the order.
    set -l mise_dirs (string match -- "$HOME/.local/share/mise/*" $PATH)
    set -l reordered
    set -l held
    for dir in $PATH
        if set -q mise_dirs[1]; and contains -- $dir $fish_user_paths
            set -a held $dir
        else
            set -a reordered $dir
            if test "$dir" = "$mise_dirs[-1]"
                set -a reordered $held
                set -e mise_dirs held
            end
        end
    end
    set PATH $reordered
end

# neovim
set -gx EDITOR nvim
set -gx GIT_EDITOR nvim
set -gx VISUAL nvim
set -gx MANPAGER "nvim +Man!"

if status is-interactive
    stty stop undef
    stty start undef
end

set -g NA_PACKAGE_MANAGER_LIST bun deno pnpm npm yarn
set -g NA_FUZZYFINDER_OPTIONS --bind 'one:accept' --query '^'

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :

# BEGIN tirith-hook v1
if status is-interactive
    tirith init --shell fish | source
end
# END tirith-hook
