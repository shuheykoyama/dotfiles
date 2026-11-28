# Enable YJIT in every Ruby that has it (3.2+; ~15-25% faster, no code changes). An environment
# variable rather than RUBYOPT=--yjit, which stops older Rubies such as macOS's /usr/bin/ruby from
# starting. Set here in the tracked dotfiles via `set -gx` rather than a `set -Ux` universal
# variable, which would live in the gitignored fish_variables and not be reproducible.
set -gx RUBY_YJIT_ENABLE 1
