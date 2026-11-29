function fkill --description 'Choose a process with fzf and kill it'
    set -l pid (ps ax -o pid,time,command | fzf --header-lines=1 --query=(commandline --cut-at-cursor | string collect) | awk '{print $1}')
    test -n "$pid"; and kill $pid
    commandline -f repaint
end
