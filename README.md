# fsel

A small interactive file selector for Bash using `fzf`.

It lets you browse directories, open files with your preferred editor, and visually distinguish folders from files using colors.

## Features

- `/` always shown first to jump to the filesystem root
- `..` always shown second to go up one directory
- Directories shown before files, each group sorted alphabetically
- Directories shown in color
- Full-terminal file list
- Hidden files omitted by default; `.` toggles their visibility
- `Enter` opens directories and edits files
- `Right` opens directories and executes executable files
- `Left` goes to the parent directory
- Optional starting directory as argument
- Lightweight and easy to modify

## Requirements

- Bash
- `fzf`
- `find`
- `sort`

## Installation

Clone the repository or copy the script locally:

```bash
chmod +x fsel.sh
```

Make sure `fzf` is installed.

### Debian / Ubuntu / Linux Mint

```bash
sudo apt install fzf
```

## Usage

Run it with:

```bash
./fsel.sh
```

Or start from a specific directory:

```bash
./fsel.sh /path/to/start
```

## Behavior

- `Enter` on `/` moves to the root directory
- `Enter` or `Right` on `..` goes to the parent directory
- `Left` always goes to the parent directory
- `.` shows or hides hidden files and directories
- `Enter` or `Right` on a directory enters it
- `Enter` on a file opens it with `$EDITOR`
- `Right` on an executable file runs it
- `Right` on a non-executable file opens it with `$EDITOR`

Example:

```bash
EDITOR=micro ./fsel.sh
```

If `EDITOR` is not set, the script uses `nano` by default.

## Important note

This is a standalone Bash script, not a shell function.

Because of that, when you change directory inside the script, the directory change only affects the script itself, not the parent shell.

So this works:

- browse directories inside the selector
- open files from the selected location

But this does **not** persist after the script exits:

- changing the current directory of your terminal session

If you want persistent `cd` behavior, use a shell function instead of a normal executable script.

## Example script

```bash
#!/usr/bin/env bash
set -euo pipefail

EDITOR_CMD="${EDITOR:-nano}"
SHOW_HIDDEN=false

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
                if [[ "$sel" == */* ]]; then
                    "$sel"
                else
                    "./$sel"
                fi
                exit 0
            else
                "$EDITOR_CMD" "$sel"
                exit 0
            fi
            ;;
    esac
done
```

## Customization ideas

You can easily extend it to:

- color executable files differently
- color symbolic links differently
- preview files with `fzf --preview`
- make sorting case-insensitive

## License

MIT
