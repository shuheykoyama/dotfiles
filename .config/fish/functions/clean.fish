function clean
    # brew
    type -q brew && brew cleanup -s
    # mise
    type -q mise && mise prune

    exit
end
