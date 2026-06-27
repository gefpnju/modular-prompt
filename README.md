# modular-prompt

A modular Bash prompt that reads a JSON config and adds git branch and exit code segments. It is meant for learners who want to see how `PROMPT_COMMAND` works without pulling in a prompt framework.

## Quick start

Copy the repository somewhere stable and source the entry file from your shell:

```sh
git clone https://github.com/gefpnju/modular-prompt.git ~/.shell-prompt
printf '\n. "$HOME/.shell-prompt/.bashrc"\n' >> ~/.bashrc
exec bash
```

If you do not want to clone, place the files in `~/.shell-prompt` and add the same `source` line manually. A prompt with a clean git branch and a successful last command looks like this:

```text
~/code/modular-prompt (main) $
```

A failed command adds the exit code segment:

```text
~/code/modular-prompt (main) [1] $
```

## How it works

`prompt.sh` loads `prompt.json`, sources the two segment files, and installs `_sp_update_prompt` as `PROMPT_COMMAND`. Bash runs that function before drawing each prompt.

The function captures `$?` first, so the exit code segment describes the command you just ran, not a command used while building the prompt. The git segment runs only when the current directory is inside a work tree.

The `.bashrc` file is a small entry point. It looks for `prompt.sh` under `SHELL_PROMPT_HOME` and falls back to `$HOME/.shell-prompt`.

## Configuration

`prompt.json` is plain JSON. The loader uses `python3` from the standard library, so no package install is needed.

| Key | Type | Default | Purpose |
| --- | --- | --- | --- |
| `show_git` | boolean | `true` | Show the git branch segment. |
| `show_exit` | boolean | `true` | Show the exit code segment. |
| `exit_only_on_error` | boolean | `true` | Hide `[0]` when the last command passed. |
| `prompt_char` | string | `$` | Final prompt character. |
| `git_dirty_marker` | string | `*` | Marker added when the work tree has changes. |

Invalid or missing keys fall back to the defaults in `prompt.sh`. Keep the file valid JSON; comments are not supported.

## Segments

The git segment prints `(branch)` in a work tree. If `git status --porcelain` returns output, it appends the dirty marker. Detached HEAD shows the short commit id instead of a branch name.

The exit segment prints `[status]` only when the status is non-zero, unless `exit_only_on_error` is set to `false`. This keeps the prompt quiet after successful commands.

## Development & Tests

Run the test script from the repository root:

```sh
./tests/run.sh
```

The tests source `prompt.sh`, override the git segment with a fixed value, and check the exit segment, config loader, and final `PS1`. They do not modify your real prompt because they run in a subshell.

## Limitations & License

The prompt needs Bash and `python3`; it does not run in plain `sh`. Git is optional. The project is released under the MIT license. Source: https://github.com/gefpnju/modular-prompt
