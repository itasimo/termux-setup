# Prompt for the 'catppuccin-mocha' theme. Uses terminal color indices, so it takes on
# this theme's own palette automatically.
#
#  ╭─ user in ~/dir  main ✗
#  ╰─❯

ZSH_THEME_GIT_PROMPT_PREFIX=" %F{3} "
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{1}✗"
ZSH_THEME_GIT_PROMPT_CLEAN=""

PROMPT='%F{4}╭─%f %F{5}%B%n%b%f %F{8}in%f %F{6}%~%f$(git_prompt_info)
%F{4}╰─%f%(?.%F{2}.%F{1})❯%f '
RPROMPT='%F{8}%D{%H:%M}%f'

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8"
