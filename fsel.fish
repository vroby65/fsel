# select the file and edit it
function __fsel_run_selected --argument-names sel
    if string match -q '*/*' -- "$sel"
        "$sel"
    else
        "./$sel"
    end
end

function fsel
    set -l editor_cmd "$EDITOR"
    set -l show_hidden false

    if test -z "$editor_cmd"
        set editor_cmd nano
    end

    if test (count $argv) -gt 0
        cd "$argv[1]"; or return
    end

    while true
        set -l selection (
            begin
                printf '\033[1;35m/\033[0m\t/\n'
                printf '\033[1;35m..\033[0m\t..\n'

                set -l items
                if test "$show_hidden" = true
                    set items (find . -maxdepth 1 -mindepth 1 -printf '%P\n' | sort)
                else
                    set items (find . -maxdepth 1 -mindepth 1 ! -name '.*' -printf '%P\n' | sort)
                end

                for item in $items
                    if test -d "$item"
                        printf '\033[1;34m%s/\033[0m\t%s\n' "$item" "$item"
                    end
                end

                for item in $items
                    if not test -d "$item"
                        printf '%s\t%s\n' "$item" "$item"
                    end
                end
            end | fzf --ansi --delimiter='\t' --with-nth=1 --reverse --prompt=(prompt_pwd)' > ' --expect=enter,right,left,.
        )

        test (count $selection) -gt 0; or return

        set -l key enter
        set -l row "$selection[1]"

        if test (count $selection) -gt 1
            set key "$selection[1]"
            set row "$selection[2]"
        end

        set -l sel (string split -m 1 \t -- "$row")[2]

        if test "$key" = .
            if test "$show_hidden" = true
                set show_hidden false
            else
                set show_hidden true
            end
            continue
        end

        if test "$key" = left
            cd ..; or return
            continue
        end

        switch "$sel"
            case /
                cd /; or return
            case ..
                cd ..; or return
            case '*'
                if test -d "$sel"
                    cd "$sel"; or return
                else if test "$key" = right -a -x "$sel"
                    __fsel_run_selected "$sel"
                    return
                else
                    $editor_cmd "$sel"
                    return
                end
        end
    end
end
