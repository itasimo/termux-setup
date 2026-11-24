# Loaded from ~/.zshrc after oh-my-zsh. Applies the active theme's prompt.

export TERMUX_THEMES="$HOME/.config/termux-themes"

_theme_load() {
  local name="$(cat "$TERMUX_THEMES/current" 2>/dev/null || echo default)"
  # Reset whatever the previous theme may have set
  PROMPT='%n@%m %~ %# '
  RPROMPT=''
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
  [[ -f "$TERMUX_THEMES/themes/$name/theme.zsh" ]] && source "$TERMUX_THEMES/themes/$name/theme.zsh"
}

# Wrapper so `theme set` also updates the prompt in this shell
theme() {
  bash "$TERMUX_THEMES/theme" "$@" && case "$1" in
    list|ls|new|create|edit|remove|rm|greet|style|font|current|help|-h|--help|"") ;;
    *) _theme_load ;;
  esac
}

_theme_load
