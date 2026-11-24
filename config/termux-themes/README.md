# termux-themes

Everything for the theme switcher lives in this folder.

```
termux-themes/
├── theme            the switcher script (run `theme help`)
├── init.zsh         sourced by ~/.zshrc; loads the active theme's prompt
├── current          name of the active color theme
├── current-font     name of the active font (independent of the color theme)
├── backup/          your original .zshrc, .autostart and colors (before the switcher)
└── themes/          28 themes — your two (default, call-of-the-night),
                     five curated (dracula, nord, gruvbox, catppuccin-mocha,
                     tokyo-night) and 21 imported from your old `chcolor`
                     set (ayu-*, material*, monokai-dark, one-dark, snazzy,
                     tomorrow-night*, nekonako-*, owl4ce-*, xshin, …)
```

Run `theme` to see them all. Every palette theme shares one prompt that uses
color *indices*, so it takes on that theme's own colors automatically. Themes
with no greeting fall back to the default rxfetch (which also recolors itself
to the active palette).

## Colors, font and apps stay in sync

Switching a color theme also retints anything that follows the terminal
palette: **rxfetch**, **btop** (set to the `TTY` theme), and 16-color CLI
output. The **font** is a separate axis — `theme font <name>` — so changing
colors never disturbs your font, and vice-versa. Fonts come from `~/.fonts/`.

## A theme = a folder with any of these files

| file                | what it does                          | if missing          |
|---------------------|---------------------------------------|---------------------|
| `colors.properties` | terminal colors (copied to ~/.termux) | uses default's      |
| `font.ttf`          | terminal font (copied to ~/.termux)   | uses default's      |
| `theme.zsh`         | prompt, RPROMPT, plugin colors        | plain zsh prompt    |
| `greeting.sh`       | shown when a session opens            | nothing shown       |
| `greeting.style`    | which greeting style to show          | the first style     |

## Commands

```
theme                       list themes
theme call-of-the-night     switch (same as `theme set call-of-the-night`)
theme default               back to the original look
theme new my-theme          new theme copied from default
theme new my-theme call-of-the-night   ...or copied from another theme
theme edit my-theme         open it in nvim
theme remove my-theme
theme style                 list greeting styles (call-of-the-night: city, image)
theme style image           switch greeting style
theme font                  list fonts (● = active, from ~/.fonts)
theme font JetBrains        switch font (partial name works)
```

## Uninstall completely

    cp ~/.config/termux-themes/backup/.zshrc ~/.config/termux-themes/backup/.autostart ~/
    theme default && rm -rf ~/.config/termux-themes
