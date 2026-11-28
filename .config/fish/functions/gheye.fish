function gheye --description 'Render the README of a GitHub repository (owner/name)'
    if test (count $argv) -ne 1
        echo "usage: gheye <owner>/<repository>" >&2
        return 1
    end
    # Fetch first, so a failed request is not rendered as if it were the README.
    set -l readme (gh api repos/$argv[1]/readme -H 'Accept: application/vnd.github.raw')
    or return
    printf '%s\n' $readme | glow
end
