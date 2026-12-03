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
source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Starship
eval "$(starship init zsh)"

# Resaltado de sintaxis: siempre al final
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#ffffff'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ffffff'
source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

export PATH=$PATH:/home/talentless/.spicetify
export PATH="$HOME/.local/bin:$PATH"
alias zepico='hyprshade on vibrance-strong'
alias zepicoff='hyprshade off'

quickactions() {
    python - "$1" <<'PY'
import json
import sys
from pathlib import Path

path = Path.home() / ".config/serpantinum/settings.json"
mode = sys.argv[1].lower() if len(sys.argv) > 1 else "toggle"

if mode not in {"on", "off", "toggle"}:
    print("Uso: quickactions [on|off|toggle]")
    raise SystemExit(1)

if not path.exists():
    print(f"No se encontró el archivo: {path}")
    raise SystemExit(1)

data = json.loads(path.read_text())
general = data.setdefault("general", {})
current = general.get("quickactions", True)

new_value = {
    "on": True,
    "off": False,
    "toggle": not current,
}[mode]

general["quickactions"] = new_value
path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")

print("Acciones rápidas activadas." if new_value else
      "Acciones rápidas desactivadas.")
PY
}
