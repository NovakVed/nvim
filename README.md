# nvim

My Neovim setup for macOS, built on [LazyVim](https://www.lazyvim.org): Python, LeetCode, debugging and
tests, with the same editing keys as my IdeaVim setup. My [Ghostty](https://ghostty.org) terminal settings are
here too.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/NovakVed/nvim/main/install.sh | bash
```

On a new Mac it asks for your password once, to install Homebrew. The script:

1. installs what is missing: Homebrew, Neovim, git, ripgrep, fd, fzf, lazygit, tree-sitter, uv, Python and the
   JetBrainsMono Nerd Font (and adds Homebrew to `~/.zprofile` if it had to install it)
2. moves an existing Neovim config to `~/.config/nvim.backup-<date>` and downloads this one to `~/.config/nvim`
3. links Ghostty to the settings in this repository (your old Ghostty settings are kept as a backup)
4. installs the exact plugin versions from `lazy-lock.json`, then the language tools
5. checks that everything works and lists anything that is missing

Sign in to LeetCode once per computer with `<space>kk`.

## Keep computers in sync

`~/.config/nvim` is a normal git clone of this repository.

- **Get the latest setup:** run the install command again.
- **Share a change:** commit and push from `~/.config/nvim`.
- **Change Ghostty:** edit `ghostty/config.ghostty`, then press `Cmd-Shift-,` in Ghostty.
- **Update plugins:** `:Lazy update`, try it, then commit `lazy-lock.json` (and `lazyvim.json` if it changed).
- **Check the setup:** `nvim --headless -c "luafile ~/.config/nvim/scripts/check.lua"`

## Keys

`<space>` is the leader key. Press it and wait to see everything; this list is what differs from
[LazyVim's defaults](https://www.lazyvim.org/keymaps).

### Editing

| Keys | What it does |
| --- | --- |
| `jk` | leave insert mode |
| `Ctrl-a` / `Ctrl-x` | next / previous value: numbers, dates, `true`/`false`, `yes`/`no`, `on`/`off`, `==`/`!=`, `&&`/`\|\|`, weekdays, months, and `and`/`or` in Python and Lua |
| `g Ctrl-a` on selected lines | count up: 1, 2, 3 |
| `ysiw"`, `cs"'`, `ds"` | add, change, remove surrounding quotes or brackets |
| `S"` on a selection | surround it |
| `Q` | put an extra cursor here (press again to remove it) |
| `zq*` then `gvc` | change every match of the word under the cursor |
| `H` / `L` | start / end of the line |
| `U` | redo |
| `J` / `K` on a selection | move it down / up |
| `zj` / `zk` | empty line below / above |
| `==` | select everything |
| `//` on a selection | search for it |

### Getting around

| Keys | What it does |
| --- | --- |
| `gj` / `gk` (or `[b` / `]b`) | previous / next open file |
| `-` | file explorer |
| `<space>ff`, `<space>fa` | find a file, find text |
| `<space>fs`, `<space>fu` | file structure, find usages |
| `gd`, `gi`, `gt` | go to definition, implementation, type |
| `<space>re`, `<space>fo` | rename, format |
| `<space>\` | split the window |

### Python and LeetCode

`\` is the local leader key.

| Keys | What it does |
| --- | --- |
| `\r` | run the file |
| `\i` / `\I` | IPython / run the file, then IPython |
| `<space>kk` | LeetCode menu |
| `<space>kr` / `<space>ks` | run / submit the solution |
| `<space>tr` / `<space>tt` | run the nearest test / all tests in the file |

Tests written as plain `def test_...` functions need pytest in the project, otherwise Neovim reports that no
tests ran. Add it once per project (run `uv init` first if there is no `pyproject.toml`):

```bash
uv add --dev pytest
```

## Files

| Path | What is in it |
| --- | --- |
| `lua/config/` | options and keys |
| `lua/plugins/` | `python.lua`, `leetcode.lua`, `editing.lua`, `colorscheme.lua` |
| `lazyvim.json` | LazyVim extras that are switched on |
| `ghostty/config.ghostty` | Ghostty settings |
| `install.sh`, `scripts/check.lua` | installer and self-check |

Based on the [LazyVim starter](https://github.com/LazyVim/starter), Apache License 2.0.
