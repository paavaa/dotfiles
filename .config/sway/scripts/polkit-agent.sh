#!/bin/sh
PATTERN='polkit-gnome-authentication-agent|polkit-mate-authentication-agent|lxqt-policykit-agent|hyprpolkitagent'

if pgrep -u "$(id -u)" -f "$PATTERN" >/dev/null 2>&1; then
    exit 0
fi

for agent in \
    /usr/libexec/polkit-gnome-authentication-agent-1 \
    /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 \
    /usr/libexec/polkit-mate-authentication-agent-1 \
    /usr/lib/mate-polkit/polkit-mate-authentication-agent-1
do
    if [ -x "$agent" ]; then
        exec "$agent"
    fi
done

if command -v lxqt-policykit-agent >/dev/null 2>&1; then
    exec lxqt-policykit-agent
fi

echo "polkit-agent.sh: no se encontró ningún agente" >&2
exit 1
