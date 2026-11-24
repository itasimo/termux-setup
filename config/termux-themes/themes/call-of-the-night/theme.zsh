# Call of the Night prompt
#
#  ╭─ (moon) user in ~/dir (branch) main ✗
#  ╰─❯                                  02:14 (moon/sun)
#
# Icons are Nerd Font codepoints (your font.ttf has them).

_cotn_pink='#ff5fa2'
_cotn_violet='#c27bff'
_cotn_moon='#ffd98a'
_cotn_teal='#7fe0c3'
_cotn_cyan='#9cf0fa'
_cotn_dim='#6b5f99'

_cotn_i_moon=$''    # nf-fa-moon_o
_cotn_i_sun=$''     # nf-fa-sun_o
_cotn_i_branch=$''  # powerline branch

ZSH_THEME_GIT_PROMPT_PREFIX=" %F{$_cotn_teal}$_cotn_i_branch "
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{$_cotn_pink}✗"
ZSH_THEME_GIT_PROMPT_CLEAN=""

PROMPT='%F{$_cotn_dim}╭─%f %F{$_cotn_moon}$_cotn_i_moon%f %F{$_cotn_violet}%B%n%b%f %F{$_cotn_dim}in%f %F{$_cotn_cyan}%~%f$(git_prompt_info)
%F{$_cotn_dim}╰─%f%(?.%F{$_cotn_pink}.%F{#ff4f7b})❯%f '

# Clock on the right, with a moon at night and a sun during the day
_cotn_sky() {
  local h=${(%):-%D{%H}}
  (( 10#$h >= 19 || 10#$h < 6 )) && print -n $_cotn_i_moon || print -n $_cotn_i_sun
}
RPROMPT='%F{$_cotn_dim}%D{%H:%M}%f %F{$_cotn_moon}$(_cotn_sky)%f'

# Plugin colors
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=$_cotn_dim"
