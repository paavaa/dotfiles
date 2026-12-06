-- Atajos personales de Hyprland (Lua)
local mainMod = _G.mainMod or "SUPER"

-- Cambiar a escritorios específicos (1-8)
for i = 1, 8 do
    local ws = tostring(i)
    hl.bind("CTRL + F" .. ws, hl.dsp.focus({ workspace = ws }),
        { description = "Cambiar al escritorio " .. ws })
end

-- Abrir aplicaciones
hl.bind(mainMod .. " + Insert", hl.dsp.exec_cmd("ghostty"),
    { description = "Abrir Ghostty" })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("spotify-launcher"),
    { description = "Abrir Spotify" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("dolphin"),
    { description = "Abrir Dolphin" })
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("brave"),
    { description = "Abrir Brave Browser" })
hl.bind(mainMod .. " + U", hl.dsp.exec_cmd("pkill rofi || ~/.config/rofi/launchers/type-2/launcher.sh"),
    { description = "Abrir lanzador de aplicaciones Rofi" })

-- Gestión general de ventanas
hl.bind(mainMod .. " + Page_Up",
    hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Maximizar/restaurar ventana" })

hl.bind(mainMod .. " + Q", hl.dsp.window.close(),
    { description = "Cerrar ventana activa" })

hl.bind(mainMod .. " + Page_Down", function()
    if hl.get_workspace("special:minimized") then
        hl.dispatch(hl.dsp.window.move({
            workspace = hl.get_active_workspace(),
            window = "tag:minimized"
        }))
        hl.dispatch(hl.dsp.window.clear_tags({ window = "tag:minimized" }))
    else
        hl.dispatch(hl.dsp.window.tag({
            tag = "minimized",
            window = hl.get_active_window()
        }))
        hl.dispatch(hl.dsp.window.move({
            workspace = "special:minimized",
            follow = false
        }))
    end
end, { description = "Ocultar/recuperar ventana" })

hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "Cambiar de ventana" })

-- Mostrar/ocultar el escritorio
local previousWorkspace = nil

hl.bind(mainMod .. " + SHIFT + D", function()
    local active = hl.get_active_workspace()

    if active.name == "Desktop" then
        if previousWorkspace then
            hl.dispatch(hl.dsp.focus({ workspace = previousWorkspace }))
        end
    else
        previousWorkspace = active.name
        hl.dispatch(hl.dsp.focus({ workspace = "name:Desktop" }))
    end
end, { description = "Mostrar/ocultar escritorio" })

-- Captura de región silenciosa al portapapeles y disco
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[mkdir -p "$HOME/Imágenes/Screenshots" && FILE="$HOME/Imágenes/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png" && grim -g "$(slurp -d)" "$FILE" && wl-copy < "$FILE"]]),
    { description = "Captura de región silenciosa" })

-- Infinite Desktop v2: workspaces relativos, tiling y movimiento
hl.bind(mainMod .. " + Z", hl.dsp.focus({ workspace = "-1" }))
hl.bind(mainMod .. " + X", hl.dsp.focus({ workspace = "+1" }))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "+1" }))

hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("python3 ~/scripts/floating_tile_toggle.py"))

hl.bind(mainMod .. " + left", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py left"))
hl.bind(mainMod .. " + right", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py right"))
hl.bind(mainMod .. " + up", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py up"))
hl.bind(mainMod .. " + down", hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py down"))

hl.bind(mainMod .. " + ALT + left", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py left"))
hl.bind(mainMod .. " + ALT + right", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py right"))
hl.bind(mainMod .. " + ALT + up", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py up"))
hl.bind(mainMod .. " + ALT + down", hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py down"))

hl.bind(mainMod .. " + SHIFT + left", hl.dsp.exec_cmd("python3 ~/scripts/move_window.py left"), { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.exec_cmd("python3 ~/scripts/move_window.py right"), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.exec_cmd("python3 ~/scripts/move_window.py up"), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.exec_cmd("python3 ~/scripts/move_window.py down"), { repeating = true })

hl.bind(mainMod .. " + CTRL + left", hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py left"), { repeating = true })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py right"), { repeating = true })
hl.bind(mainMod .. " + CTRL + up", hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py up"), { repeating = true })
hl.bind(mainMod .. " + CTRL + down", hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py down"), { repeating = true })
