# Neovim cheat sheet — same keys as your VS Code
leader = Space (press it and wait for the menu) · Shift+Space = back to normal mode (Esc and Ctrl+C are turned off)

## Splits & windows
| Keys                     | Action                               |
|--------------------------|--------------------------------------|
| `s h`                    | split to the side                    |
| `s v`                    | split below                          |
| `s x` / `s e` / `s o`    | close split / equal sizes / only this |
| `Ctrl h j k l`           | move between splits                  |
| `Cmd h j k l`            | same                                 |
| `Ctrl ← → ↑ ↓`           | resize split                         |
| `Cmd ,`                  | toggle terminal (opens in the project folder) |

## Files
| Keys                     | Action                               |
|--------------------------|--------------------------------------|
| `space space`            | quick open (find file)               |
| `space ,`                | all open files                       |
| `space e`                | file explorer on/off                 |
| `space s g`              | search in files                      |
| `space b d` / `space b o`| close file / close other files       |
| `Shift h` / `Shift l`    | previous / next open file            |
| `-`                      | folder as editable text (Oil), `:w` applies |
| `space h a` · `space 1-4`| pin file · jump to pinned file       |

## In the file explorer (same as VS Code)
`a` new file (end with `/` for folder) · `r` rename · `d` delete · `c` copy · `x` cut · `p` paste ·
`s` open to the side · `S` open below · `Enter` open / expand

## Code
| Keys                     | Action                               |
|--------------------------|--------------------------------------|
| `space g d` (or `g d`)   | go to definition                     |
| `space g r`              | references                           |
| `space g i`              | implementations                      |
| `Shift k`                | hover docs                           |
| `space c a`              | code action                          |
| `space c r`              | rename symbol                        |
| `space c s`              | go to symbol                         |
| `space c d`              | show error under cursor              |
| `space c f`              | format (also on save)                |
| `Ctrl n`                 | multi-cursor: select word, again = next match |
| `Shift j / k` (visual)   | move lines down / up                 |
| `gsa iw "`               | surround word with " (`gsd "` delete, `gsr " '` replace) |

## Debug
`space d a` start · `space d b` breakpoint · `space d c` continue · `space d o` step over ·
`space d e` evaluate · `space d t` stop · `space d i` step into · `space d O` step out · `space d u` panels

## Git & Claude's changes
Files reload by themselves within ~1 s when changed on disk.
| Keys                     | Action                               |
|--------------------------|--------------------------------------|
| `space g g`              | lazygit (source control)             |
| `space g v` / `space g V`| side-by-side diff of all changes / close |
| `] h` / `[ h`            | next / previous change               |
| `space g p`              | preview change                       |
| `space g u`              | undo this change                     |
| `space g e`              | list changed files                   |
| `space g h`              | history of this file                 |

`space w` save · `space q` close · `space Q` quit all · `space L` plugins · `:Mason` servers
