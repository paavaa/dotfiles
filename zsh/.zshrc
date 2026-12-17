alias xi="sudo xbps-install"

export PATH="$HOME/.local/bin:$PATH"
export GTK_IM_MODULE=simple

setwall() {
    if [ -z "$1" ]; then
        echo "Uso: setwall /ruta/al/wallpaper"
        return 1
    fi
    "$HOME/.local/bin/cycle-wallpaper.sh" "$1"
}
eval "$(starship init zsh)"

typeset -A ZSH_HIGHLIGHT_STYLES

# Comandos válidos (sudo, mkdir, cat, nvim, xi, setwall) -> Rosado fuerte
ZSH_HIGHLIGHT_STYLES[command]='fg=#FF1E8E,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#FF1E8E,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#FF1E8E,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#FF1E8E,bold'

# Flags (-i, -l, -a, --help, --repository) -> Pantone 18-4141 TCX e Índigo fuerte
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#3272AF,bold'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#5B2EFF,bold'

# Cadenas entre comillas ("ejemplo", 'ejemplo') -> Pantone 18-1547 TCX
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#973B36,bold'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#973B36,bold'

# Comandos inválidos / errores de escritura -> Rojo intenso
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#E01B24,bold'

# Rutas de archivos existentes (/etc/..., ~/dotfiles) -> Azul eléctrico subrayado
ZSH_HIGHLIGHT_STYLES[path]='fg=#2E8BFF,underline'

# Historial persistente
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS

# Sugerencias basadas en el historial
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
