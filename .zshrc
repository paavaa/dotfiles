# Created by newuser for 5.9

# Autocompletado nativo
autoload -Uz compinit
compinit

# Historial de comandos
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
setopt SHARE_HISTORY

# Navegación
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS

# Sugerencias automáticas
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Starship
eval "$(starship init zsh)"

# Resaltado de sintaxis: siempre al final
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#ffffff'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ffffff'
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

export PATH=$PATH:/home/talentless/.spicetify
export PATH="$HOME/.local/bin:$PATH"
alias zepico='hyprshade on vibrance-strong'
alias zepicoff='hyprshade off'

setwall() {
    if [ -z "$1" ]; then
        echo "Uso: setwall /ruta/al/wallpaper"
        return 1
    fi
    local WALL_PATH="$(realpath "$1")"
    ln -sf "$WALL_PATH" "$HOME/.config/rofi/current_wallpaper.jpg"
    matugen image "$WALL_PATH"
}
