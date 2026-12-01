# zsh-config

My zsh setup: the handful of [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)
pieces I actually use, without the framework, the `omz` command, plugins or
auto-update prompts.

## What's included

| File | What it gives me |
|---|---|
| `themes/robbyrussell.zsh-theme` | The `➜ folder git:(main) ✗` prompt |
| `lib/git.zsh`, `lib/async_prompt.zsh` | `git_prompt_info` for the prompt, computed asynchronously |
| `lib/completion.zsh` | Case-insensitive tab completion with an arrow-key menu |
| `lib/history.zsh` | Big shared history, duplicates removed, `history` timestamps |
| `lib/key-bindings.zsh` | ↑/↓ search history by what's typed, Home/End, Ctrl-←/→, etc. |
| `lib/directories.zsh` | `auto_cd`, `..`/`...`, `-`, `1`–`9`, `d`, `l`/`ll`/`la` |
| `lib/theme-and-appearance.zsh`, `lib/grep.zsh` | Colored `ls`, `grep` and `diff` |
| `lib/termsupport.zsh` | Terminal tab/window titles |
| `lib/misc.zsh`, `lib/functions.zsh` | Pager defaults, URL-safe pasting, helpers the others need |

Deliberately left out: the `git` plugin's ~200 aliases (`gst`, `gco`, …;
unused), the `omz` CLI, auto-update, diagnostics, and the other lib files.

## Set up on a new machine

```sh
git clone https://github.com/OmBudhiraja/zsh-config.git ~/code/p/zsh-config
~/code/p/zsh-config/install.sh
```

Then open a new terminal. `install.sh` works from wherever the repo is cloned.
It adds a marked `# >>> zsh-config >>>` block to the top of `~/.zshrc`
(creating the file if needed, backing it up if not). The block only loads
`init.zsh` if it exists, and otherwise prints a one-line hint, so the shell
always opens.

Running it again is safe: it does nothing if the block is already correct.
It also warns if `~/.zshrc` still loads Oh My Zsh.

**Moved the repo?** Run `install.sh` from the new location; it updates the
path in the block.

Extra completion folders (`fpath=(… $fpath)`) must be added **before** the
block, so `compinit` sees them.

Caches (completion dump, feature probes) go to `~/.cache/zsh-config`, not the repo.

## Updating from upstream

Everything in `lib/` and `themes/` is copied from Oh My Zsh at commit
`74965c96098134b192f00084f966b4b02438a739` (2026-09-22), unchanged except:

- `lib/functions.zsh`: removed `uninstall_oh_my_zsh` and `upgrade_oh_my_zsh`,
  which only work with a full Oh My Zsh install.

To see what changed upstream later:

```zsh
diff -r lib ~/path/to/ohmyzsh/lib
```

## License

Files copied from Oh My Zsh are MIT licensed, © 2009-2026 Robby Russell and
contributors; see [LICENSE](LICENSE). `init.zsh` and this README are mine.
