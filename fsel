#!/usr/bin/env bash
set -euo pipefail

EDITOR_CMD="${EDITOR:-nano}"
SHOW_HIDDEN=false

run_selected() {
    local sel="$1"

    if [[ "$sel" == */* ]]; then
        "$sel"
    else
        "./$sel"
    fi
}

if [[ $# -gt 0 ]]; then
    cd -- "$1" || exit 1
fi

while true; do
    selection="$(
        {
            printf '\033[1;35m/\033[0m\t/\n'
            printf '\033[1;35m..\033[0m\t..\n'

            items=()
            if [[ "$SHOW_HIDDEN" == true ]]; then
                mapfile -t items < <(find . -maxdepth 1 -mindepth 1 -printf '%P\n' | sort)
            else
                mapfile -t items < <(find . -maxdepth 1 -mindepth 1 ! -name '.*' -printf '%P\n' | sort)
            fi

            for item in "${items[@]}"; do
                [[ -d "$item" ]] || continue
                printf '\033[1;34m%s/\033[0m\t%s\n' "$item" "$item"
            done

            for item in "${items[@]}"; do
                [[ -d "$item" ]] && continue
                printf '%s\t%s\n' "$item" "$item"
            done
        } | fzf --ansi --delimiter=$'\t' --with-nth=1 --reverse --prompt="$(pwd) > " --expect=enter,right,left,.
    )"

    [[ -n "$selection" ]] || exit 0

    key="${selection%%$'\n'*}"
    row="${selection#*$'\n'}"

    if [[ "$row" == "$selection" ]]; then
        key="enter"
        row="$selection"
    fi

    sel="${row#*$'\t'}"

    if [[ "$key" == "." ]]; then
        if [[ "$SHOW_HIDDEN" == true ]]; then
            SHOW_HIDDEN=false
        else
            SHOW_HIDDEN=true
        fi
        continue
    fi

    if [[ "$key" == "left" ]]; then
        cd .. || exit 1
        continue
    fi

    case "$sel" in
        /)
            cd / || exit 1
            ;;
        ..)
            cd .. || exit 1
            ;;
        *)
            if [[ -d "$sel" ]]; then
                cd -- "$sel" || exit 1
            elif [[ "$key" == "right" && -x "$sel" ]]; then
                run_selected "$sel"
                exit 0
            else
                "$EDITOR_CMD" "$sel"
                exit 0
            fi
            ;;
    esac
done
