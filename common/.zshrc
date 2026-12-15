# ############################################################################ #
#                                 Environment                                  #
# ############################################################################ #

export BAT_THEME="Catppuccin Mocha"
export SDKMAN_DIR="$HOME/.sdkman"

export EDITOR="nvim"
export PATH="$HOME/.local/bin:$PATH"
export TERMINAL="ghostty"

export CARGO_HOME="$HOME/.cargo"
export PNPM_HOME="$HOME/.local/share/pnpm"

if (($+commands[ov])); then
  export PAGER="ov -F"
  export MANPAGER="ov -F"
  # Pin bat's three-line file header.
  export BAT_PAGER="ov -F -H3"
  # delta marks files with Δ and hunks with • when navigate is on. Treat
  # files and commits as ov sections; n/N jumps between hunks.
  export DELTA_PAGER="ov -F --section-delimiter '^(commit|added:|removed:|renamed:|Δ)' --section-header --pattern '•'"
fi

DOTNET_HOME="$HOME/.dotnet/tools"
FNM_HOME="$HOME/.local/share/fnm"

# ############################################################################ #
#                                 Zsh options                                  #
# ############################################################################ #

setopt incappendhistory extendedglob hist_ignore_dups
unsetopt beep

# Title
# DISABLE_AUTO_TITLE="true"

# History
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=$HISTSIZE

# Plugins
# https://github.com/junegunn/fzf-git.sh
. ~/.config/zsh/fzf-git.sh/fzf-git.sh
# https://github.com/zsh-users/zsh-autosuggestions
. ~/.config/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh
# https://github.com/catppuccin/zsh-syntax-highlighting.git
. ~/.config/zsh/catppuccin/themes/catppuccin_mocha-zsh-syntax-highlighting.zsh
# https://github.com/zsh-users/zsh-syntax-highlighting
. ~/.config/zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# https://github.com/MichaelAquilina/zsh-you-should-use
. ~/.config/zsh/zsh-you-should-use/zsh-you-should-use.plugin.zsh

# ############################################################################ #
#                                    Hooks                                     #
# ############################################################################ #

autoload -Uz add-zsh-hook

function _set_idle_title() {
  print -Pn '\e]2;%1~\a'
}

function _set_command_title() {
  print -n -- $'\e]2;'"${(q)1}"$'\a'
}

add-zsh-hook precmd _set_idle_title
add-zsh-hook preexec _set_command_title

# ############################################################################ #
#                                   Aliases                                    #
# ############################################################################ #

if (($+commands[batcat])); then
  alias cat="batcat"
elif (($+commands[bat])); then
  alias cat="bat"
fi
alias cd="z"
alias ls="eza -A --color=always --group --header --long --git --group-directories-first --icons=always"
alias vim="nvim"
alias vimdiff="nvim -d"

# ############################################################################ #
#                             Initialize programs                              #
# ############################################################################ #

# OS-specific setup
[ -s "$HOME/.config/zsh/os.zsh" ] && . "$HOME/.config/zsh/os.zsh"

# Cargo
[ -d "$CARGO_HOME/bin" ] && export PATH="$PATH:$CARGO_HOME/bin"

# Atuin
[ -s "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"

if (($+commands[atuin])); then
  eval "$(atuin init zsh)"
fi

# Dotnet
[ -d "$DOTNET_HOME" ] && export PATH="$PATH:$DOTNET_HOME"

# Fast Node Manager
[ -d "$FNM_HOME" ] && export PATH="$PATH:$FNM_HOME"

if (($+commands[fnm])); then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# Go-installed commands
if (($+commands[go])); then
  GO_HOME="$(go env GOBIN)"
  [[ -n "$GO_HOME" ]] || GO_HOME="$(go env GOPATH)/bin"

  export PATH="$PATH:$GO_HOME"
fi

# pnpm
[ -d "$PNPM_HOME" ] && export PATH="$PATH:$PNPM_HOME/bin"

# SDKMAN
[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ] && . "$SDKMAN_DIR/bin/sdkman-init.sh"

# Zoxide
eval "$(zoxide init zsh)"

# ############################################################################ #
#                                    Prompt                                    #
# ############################################################################ #

# Starship
eval "$(starship init zsh)"
