#seleziona il file e lo edita
function fsel
    if test (count $argv) -gt 0
        cd "$argv[1]"; or return
    end

    while true
        set -l row (
            begin
                printf '\033[1;35m/\033[0m\t/\n'
                printf '\033[1;35m..\033[0m\t..\n'

                find . -maxdepth 1 -mindepth 1 -printf '%P\n' | sort | while read -l item
                    if test -d "$item"
                        printf '\033[1;34m%s/\033[0m\t%s\n' "$item" "$item"
                    else
                        printf '%s\t%s\n' "$item" "$item"
                    end
                end
            end | fzf --ansi --delimiter='\t' --with-nth=1 --height 40% --reverse --prompt=(prompt_pwd)' > '
        )

        test -n "$row"; or return

        set -l sel (string split -m 1 \t -- "$row")[2]

        switch "$sel"
            case /
                cd /; or return
            case ..
                cd ..; or return
            case '*'
                if test -d "$sel"
                    cd "$sel"; or return
                else
                    $EDITOR "$sel"
                    return
                end
        end
    end
end
