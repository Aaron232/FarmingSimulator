# Snacks Hotkeys

Scope: LazyVim stock Snacks picker/explorer mappings.
Leader is usually `<Space>`.

## Open Snacks

### Explorer
| Key | Action |
| --- | --- |
| `<leader>e` | Explorer, root dir |
| `<leader>E` | Explorer, cwd |
| `<leader>fe` | Explorer, root dir |
| `<leader>fE` | Explorer, cwd |

### Main Pickers
| Key | Action |
| --- | --- |
| `<leader><space>` | Find files, root dir |
| `<leader>,` | Buffers |
| `<leader>/` | Grep, root dir |
| `<leader>:` | Command history |
| `<leader>n` | Notification history |

### Files
| Key | Action |
| --- | --- |
| `<leader>fb` | Buffers |
| `<leader>fB` | Buffers, all |
| `<leader>fc` | Find Neovim config file |
| `<leader>ff` | Find files, root dir |
| `<leader>fF` | Find files, cwd |
| `<leader>fg` | Find git files |
| `<leader>fp` | Projects |
| `<leader>fr` | Recent |
| `<leader>fR` | Recent, cwd |

### Search
| Key | Action |
| --- | --- |
| `<leader>s"` | Registers |
| `<leader>s/` | Search history |
| `<leader>sa` | Autocmds |
| `<leader>sb` | Buffer lines |
| `<leader>sB` | Grep open buffers |
| `<leader>sc` | Command history |
| `<leader>sC` | Commands |
| `<leader>sd` | Diagnostics |
| `<leader>sD` | Buffer diagnostics |
| `<leader>sg` | Grep, root dir |
| `<leader>sG` | Grep, cwd |
| `<leader>sh` | Help pages |
| `<leader>sH` | Highlights |
| `<leader>si` | Icons |
| `<leader>sj` | Jumps |
| `<leader>sk` | Keymaps |
| `<leader>sl` | Location list |
| `<leader>sm` | Marks |
| `<leader>sM` | Man pages |
| `<leader>sp` | Plugin specs |
| `<leader>sq` | Quickfix list |
| `<leader>sR` | Resume last picker |
| `<leader>su` | Undotree |
| `<leader>sw` | Word/visual selection, root dir |
| `<leader>sW` | Word/visual selection, cwd |

### Git
| Key | Action |
| --- | --- |
| `<leader>gd` | Git diff hunks |
| `<leader>gD` | Git diff against origin |
| `<leader>gs` | Git status |
| `<leader>gS` | Git stash |
| `<leader>gi` | GitHub issues, open |
| `<leader>gI` | GitHub issues, all |
| `<leader>gp` | GitHub pull requests, open |
| `<leader>gP` | GitHub pull requests, all |

### UI
| Key | Action |
| --- | --- |
| `<leader>uC` | Colorschemes |

### Todos
| Key | Action |
| --- | --- |
| `<leader>st` | Todos |
| `<leader>sT` | TODO/FIX/FIXME |

## Inside Snacks Picker

### Move / Confirm / Close
| Key | Action |
| --- | --- |
| `<CR>` | Confirm/open selected item |
| `<Esc>` | Cancel/close picker |
| `q` | Cancel/close picker |
| `j` / `<Down>` / `<C-j>` / `<C-n>` | Move down |
| `k` / `<Up>` / `<C-k>` / `<C-p>` | Move up |
| `gg` | Top |
| `G` | Bottom |
| `<C-d>` | Scroll list down |
| `<C-u>` | Scroll list up |

### Select / Open
| Key | Action |
| --- | --- |
| `<Tab>` | Select item and move next |
| `<S-Tab>` | Select item and move previous |
| `<C-a>` | Select all / clear all |
| `<C-s>` | Open in split |
| `<C-v>` | Open in vertical split |
| `<C-t>` | Open in tab |
| `<S-CR>` | Pick window, then jump |

### Preview / Layout / Toggles
| Key | Action |
| --- | --- |
| `<A-p>` | Toggle preview |
| `<C-b>` | Preview scroll up |
| `<C-f>` | Preview scroll down |
| `<A-m>` | Toggle maximize |
| `<A-w>` | Cycle picker window |
| `/` | Toggle focus between input/list |
| `?` | Help for picker keys |
| `<A-h>` | Toggle hidden files |
| `<A-i>` | Toggle ignored files |
| `<A-f>` | Toggle follow |
| `<A-r>` | Toggle regex |
| `<C-g>` | Toggle live search in input, print path in list |
| `<C-q>` | Send selected/results to quickfix |

## Inside Snacks Explorer

### Navigate
| Key | Action |
| --- | --- |
| `<CR>` / `l` | Open file or toggle folder |
| `h` | Close folder |
| `<BS>` | Go up one directory |
| `.` | Focus current directory / set cwd |
| `Z` | Close all folders |
| `H` | Toggle hidden files |
| `I` | Toggle gitignored files |

### File Operations
| Key | Action |
| --- | --- |
| `a` | Add file/folder. Folders end with `/` |
| `r` | Rename current file |
| `d` | Delete selected/current file |
| `m` | Move selected files here, or rename single file |
| `c` | Copy selected files here, or copy single file as new name |
| `y` | Yank selected/current file path |
| `p` | Paste copied/yanked file paths here |
| `o` | Open with system application |
| `u` | Refresh tree |
| `<Tab>` | Select file |
| `v` / `V` | Visual select files |

### Explorer Quick Actions
| Key | Action |
| --- | --- |
| `<leader>/` | Grep in current directory |
| `<C-t>` | Terminal in current directory |
| `<C-c>` | Change tab directory to current directory |
| `P` | Toggle preview |
| `]g` / `[g` | Next/previous git change |
| `]d` / `[d` | Next/previous diagnostic |
| `]e` / `[e` | Next/previous error |
| `]w` / `[w` | Next/previous warning |

## Commands

| Command | Action |
| --- | --- |
| `:lua Snacks.dashboard()` | Open Snacks dashboard |
| `:lua Snacks.picker()` | Show available pickers |
| `:lua Snacks.explorer()` | Open Snacks explorer |

## Verify Your Exact Setup

Use these when a key differs:

```vim
:map <leader>e
:map <leader>ff
:map <leader>sk
```

Inside a picker/explorer, press:

```text
?
```

Sources:
- LazyVim keymaps: https://www.lazyvim.org/keymaps
- Snacks explorer docs: https://github.com/folke/snacks.nvim/blob/main/docs/explorer.md
- Snacks picker docs: https://github.com/folke/snacks.nvim/blob/main/docs/picker.md
