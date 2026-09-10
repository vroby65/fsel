# AGENTS.md

## Project

`fsel` is a small interactive file selector built on `fzf`. It browses directories,
opens files with `$EDITOR`, and executes executable files. Two implementations are
maintained in parallel and are expected to behave the same way.

## Files

- `fsel`, `fsel.sh` — Bash implementation. Both files hold the same content.
- `fsel.fish` — Fish implementation (source it, or install it in `~/.config/fish/functions/`).
- `README.md` — user documentation. It embeds a full copy of the Bash script.
- `LICENSE` — MIT.

## Behavior contract

Both implementations follow these rules:

- `/` is listed first and `..` second; directories come before files, and each
  group is sorted alphabetically (`find ... | sort`).
- Directories are printed in blue with a trailing `/`; rows are tab-separated and
  only the display column is shown (`--with-nth=1`).
- Hidden entries are excluded by default; the `.` key toggles their visibility.
- Keys: `Enter` enters a directory or opens a file with `$EDITOR` (default `nano`),
  `Right` additionally executes executable files, `Left` goes to the parent directory.
- Bash uses `set -euo pipefail`; a cancelled selection exits with status 0.
- The Bash script runs as a standalone process, so it cannot change the parent
  shell's working directory. Only the Fish function can, because it runs in the shell.

## Environment

Requires `bash`, `fish` (for the Fish version), `fzf`, `find`, and `sort`. `find`
must support `-printf`, so BSD/macOS `find` is not sufficient without changes.

## Verification

There is no automated test suite; `fsel` is interactive. Run these checks after any
change:

```bash
bash -n fsel.sh
shellcheck fsel.sh
diff -q fsel fsel.sh   # must report no differences
fish -n fsel.fish
```

Then smoke-test manually with `./fsel.sh /tmp`, covering: entering a directory,
`..`, `/`, the `.` hidden-file toggle, `Left`, opening a file, and executing a file.

## Completion criteria

- `fsel` and `fsel.sh` are byte-identical.
- A behavior or keybinding change is applied to both the Bash and the Fish
  implementation.
- `README.md` features, behavior list, and embedded script copy match the code.

## Documentation sync

Update `README.md` in the same change as any behavior, keybinding, or requirement
change. Update this file only when the file map, the behavior contract, the
environment requirements, or the verification commands change.
