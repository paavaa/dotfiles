-- Comandos de inicio de sesión (Hyprland + Waybar)
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    hl.exec_cmd("/home/talentless/.local/bin/hyprshade on vibrance-strong")
    hl.exec_cmd("waybar")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd(
        "python3 ~/scripts/infinite_desktop_core.py 1.6 > /tmp/infinite-desktop.log 2>&1"
    )
end)

-- Servicios esenciales en Arch
hl.exec_cmd("systemctl --user start hyprpolkitagent")
