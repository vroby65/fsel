#!/usr/bin/env bash
set -euo pipefail

EDITOR_CMD="${EDITOR:-nano}"

if [[ $# -gt 0 ]]; then
    cd -- "$1" || exit 1
fi

while true; do
    row="$(
        {
            printf '\033[1;35m/\033[0m\t/\n'
            printf '\033[1;35m..\033[0m\t..\n'

            find . -maxdepth 1 -mindepth 1 -printf '%P\n' | sort | while IFS= read -r item; do
                if [[ -d "$item" ]]; then
                    printf '\033[1;34m%s/\033[0m\t%s\n' "$item" "$item"
                else
                    printf '%s\t%s\n' "$item" "$item"
                fi
            done
        } | fzf --ansi --delimiter=$'\t' --with-nth=1 --height 40% --reverse --prompt="$(pwd) > "
    )"

    [[ -n "$row" ]] || exit 0

    sel="${row#*$'\t'}"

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
            else
                "$EDITOR_CMD" "$sel"
                exit 0
            fi
            ;;
    esac
done
