# Minimal Emacs

Start normally with `emacs`. Configuration: `~/.emacs.d/init.el`.
Based on the core editing packages in https://github.com/rexim/dotfiles/blob/master/.emacs.

Gruber Darker, Ido/Smex, multiple-cursors, Company, Magit, Paredit,
Yasnippet, move-text, simpc-mode and Evil are installed locally in `vendor/`.
Dependencies and generated autoloads are included. Startup requires no network.
Upstream sources are recorded in `vendor/SOURCES.txt`; these local copies do
not update automatically. Personal snippets go in `snippets/`.

Evil enables Vim-style editing by default: `i` enters Insert mode, `Esc`
returns to Normal mode, `v` selects text, and `:w` / `:q` save / quit.
Use `u` to undo and `C-r` to redo. `C-z` toggles Emacs-style editing for a buffer.
Standard Emacs shortcuts remain available. `C-` means Control; `M-` means Alt.

| Key | Action |
| --- | --- |
| C-x C-f | Open a file |
| C-x C-s | Save |
| C-x b | Switch buffer |
| M-x | Search commands with Smex |
| C-> / C-< | Add next / previous matching cursor |
| C-S-c C-S-c | Edit selected lines with multiple cursors |
| M-p / M-n | Move line or selection up / down |
| C-c m s | Git status (Magit) |
| C-c m l | Git log menu |
| C-c c / C-c r | Compile / recompile |
| C-x p | Built-in project commands |
| C-g | Cancel |

Caps Lock is an additional Control key in Niri, configured in
`~/.config/niri/config.kdl` with `options "ctrl:nocaps"`.
Your existing Fcitx Ctrl+Space shortcut still switches Japanese input;
use `C-@` (usually Ctrl+Shift+2 on US keyboards) to set the mark.
Font remains your installed Fira Code at 18 points.

Doom is preserved in `~/.config/emacs` with personal settings in
`~/.config/doom`. Launch it explicitly with
`emacs --init-directory ~/.config/emacs`. To restore Doom as the default,
rename `~/.emacs.d` to a spare name. The previous Niri config is backed up in
`~/.local/share/emacs-backups/before-minimal-20261113-221406/niri-config.kdl`.
