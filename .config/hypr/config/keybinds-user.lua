-- Atajos personales independientes del shell
-- Hyprland 0.56+ / Lua

-- Reemplazar atajos de Serpantinum


-- Desactivar el movimiento predeterminado de ventanas
-- con SUPER + SHIFT + número para los escritorios 1-5
hl.unbind("SUPER + SHIFT + 1")
hl.unbind("SUPER + SHIFT + 2")
hl.unbind("SUPER + SHIFT + 3")
hl.unbind("SUPER + SHIFT + 4")
hl.unbind("SUPER + SHIFT + 5")

-- Cambiar a escritorios específicos
hl.bind("CTRL + F1", hl.dsp.focus({ workspace = "1" }),
    { description = "Cambiar al escritorio 1" })
hl.bind("CTRL + F2", hl.dsp.focus({ workspace = "2" }),
    { description = "Cambiar al escritorio 2" })
hl.bind("CTRL + F3", hl.dsp.focus({ workspace = "3" }),
    { description = "Cambiar al escritorio 3" })
hl.bind("CTRL + F4", hl.dsp.focus({ workspace = "4" }),
    { description = "Cambiar al escritorio 4" })
hl.bind("CTRL + F5", hl.dsp.focus({ workspace = "5" }),
    { description = "Cambiar al escritorio 5" })
hl.bind("CTRL + F6", hl.dsp.focus({ workspace = "6" }),
    { description = "Cambiar al escritorio 6" })
hl.bind("CTRL + F7", hl.dsp.focus({ workspace = "7" }),
    { description = "Cambiar al escritorio 7" })
hl.bind("CTRL + F8", hl.dsp.focus({ workspace = "8" }),
    { description = "Cambiar al escritorio 8" })


-- Abrir aplicaciones
hl.bind("SUPER + Insert", hl.dsp.exec_cmd("ghostty"),
    { description = "Abrir Ghostty" })
hl.bind("SUPER + S", hl.dsp.exec_cmd("spotify-launcher"),
    { description = "Abrir Spotify" })
hl.bind("SUPER + E", hl.dsp.exec_cmd("dolphin"),
    { description = "Abrir Dolphin" })
hl.bind("SUPER + H", hl.dsp.exec_cmd("brave"),
    { description = "Abrir Brave Browser" })
--hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("rofi -show drun"), { 
--    description = "Abrir Rofi",
--})

-- Maximizar/restaurar ventana
hl.bind("SUPER + Page_Up",
    hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Maximizar/restaurar ventana" })

-- cerrar ventana / aplicación
hl.bind("SUPER + Q", hl.dsp.window.close(), {
    description = "Cerrar ventana activa"
})

-- Ocultar/recuperar ventana
local previousWorkspace = nil

hl.bind("SUPER + Page_Down", function()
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

-- Cambiar a la siguiente ventana
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end, { description = "Cambiar de ventana" })


-- Liberar los atajos de Serpantinum
hl.unbind("SUPER + Left")
hl.unbind("SUPER + Right")
hl.unbind("SUPER + Up")
hl.unbind("SUPER + Down")

hl.unbind("SUPER + SHIFT + Left")
hl.unbind("SUPER + SHIFT + Right")
hl.unbind("SUPER + SHIFT + Up")
hl.unbind("SUPER + SHIFT + Down")

-- SUPER + flechas: enfocar ventanas
hl.bind("SUPER + Left",
    hl.dsp.focus({ direction = "l" }))

hl.bind("SUPER + Right",
    hl.dsp.focus({ direction = "r" }))

hl.bind("SUPER + Up",
    hl.dsp.focus({ direction = "u" }))

hl.bind("SUPER + Down",
    hl.dsp.focus({ direction = "d" }))

-- SUPER + SHIFT + flechas: mover ventanas
hl.bind("SUPER + SHIFT + Left",
    hl.dsp.window.move({ direction = "l" }))

hl.bind("SUPER + SHIFT + Right",
    hl.dsp.window.move({ direction = "r" }))

hl.bind("SUPER + SHIFT + Up",
    hl.dsp.window.move({ direction = "u" }))

hl.bind("SUPER + SHIFT + Down",
    hl.dsp.window.move({ direction = "d" }))


-- Mostrar/ocultar el escritorio
hl.unbind("SUPER + SHIFT + D")
hl.bind("SUPER + SHIFT + D", function()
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


-- Captura de pantalla con Satty
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd([[mkdir -p "$HOME/Imágenes/Screenshots" && FILE="$HOME/Imágenes/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png" && grim -g "$(slurp -d)" "$FILE" && wl-copy < "$FILE" && notify-send "Captura lista" "Copiada al portapapeles y guardada"]]), {
    description = "Captura de región silenciosa"
})


-- Infinite Desktop v2: atajos del repositorio oficial
local mainMod = "SUPER"

-- Limpiar binds previos que chocan con los atajos oficiales
for _, key in ipairs({"Left", "Right", "Up", "Down"}) do
    hl.unbind(mainMod .. " + " .. key)
    hl.unbind(mainMod .. " + SHIFT + " .. key)
    hl.unbind(mainMod .. " + ALT + " .. key)
    hl.unbind(mainMod .. " + CTRL + " .. key)
end

hl.unbind("SUPER + D")
hl.unbind("SUPER + U")
hl.unbind("SUPER + Z")
hl.unbind("SUPER + X")
hl.unbind("SUPER + SHIFT + Z")
hl.unbind("SUPER + SHIFT + X")

-- Evitar que los números de SUPER vuelvan a cambiar de escritorio
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.unbind("SUPER + " .. key)
    hl.unbind("SUPER + SHIFT + " .. key)
end

-- Mantener el lanzador de Serpantinum en SUPER + U
hl.bind(mainMod .. " + U",
    hl.dsp.exec_cmd("serpantinum msg toggle launcher"),
    { description = "Abrir lanzador de Serpantinum" })

-- Workspaces: configuración original del repositorio
hl.bind(mainMod .. " + Z",
    hl.dsp.focus({ workspace = "-1" }))

hl.bind(mainMod .. " + X",
    hl.dsp.focus({ workspace = "+1" }))

hl.bind(mainMod .. " + SHIFT + Z",
    hl.dsp.window.move({ workspace = "-1" }))

hl.bind(mainMod .. " + SHIFT + X",
    hl.dsp.window.move({ workspace = "+1" }))

-- Alternar layout
hl.bind(mainMod .. " + D",
    hl.dsp.exec_cmd("python3 ~/scripts/floating_tile_toggle.py"))

-- Navegar entre ventanas
hl.bind(mainMod .. " + left",
    hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py left"))

hl.bind(mainMod .. " + right",
    hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py right"))

hl.bind(mainMod .. " + up",
    hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py up"))

hl.bind(mainMod .. " + down",
    hl.dsp.exec_cmd("python3 ~/scripts/navigate_windows.py down"))

-- Mover ventanas en mosaico
hl.bind(mainMod .. " + ALT + left",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py left"))

hl.bind(mainMod .. " + ALT + right",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py right"))

hl.bind(mainMod .. " + ALT + up",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py up"))

hl.bind(mainMod .. " + ALT + down",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window_tiled.py down"))

-- Mover ventanas flotantes
hl.bind(mainMod .. " + SHIFT + left",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window.py left"),
    { repeating = true })

hl.bind(mainMod .. " + SHIFT + right",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window.py right"),
    { repeating = true })

hl.bind(mainMod .. " + SHIFT + up",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window.py up"),
    { repeating = true })

hl.bind(mainMod .. " + SHIFT + down",
    hl.dsp.exec_cmd("python3 ~/scripts/move_window.py down"),
    { repeating = true })

-- Redimensionar ventanas
hl.bind(mainMod .. " + CTRL + left",
    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py left"),
    { repeating = true })

hl.bind(mainMod .. " + CTRL + right",
    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py right"),
    { repeating = true })

hl.bind(mainMod .. " + CTRL + up",
    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py up"),
    { repeating = true })

hl.bind(mainMod .. " + CTRL + down",
    hl.dsp.exec_cmd("python3 ~/scripts/resize_window.py down"),
    { repeating = true })

-- Captura de región con edición rápida (satty) y copia al portapapeles

-- Lanzador de aplicaciones (Rofi)
hl.bind("SUPER + U", hl.dsp.exec_cmd("rofi -show drun"),
    { description = "Abrir lanzador de aplicaciones Rofi" })

-- Atajos IPC de Lucid Shell
hl.unbind("SUPER + SPACE")
hl.unbind("SUPER + W")

hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs -c lucid ipc call launcher toggle"),
    { description = "Lanzador de aplicaciones (Lucid)" })
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("qs -c lucid ipc call launcher wallpaper"),
    { description = "Selector de fondos (Lucid)" })
hl.bind("SUPER + W", hl.dsp.exec_cmd("qs -c lucid ipc call workspaces toggle"),
    { description = "Vista general de escritorios (Lucid)" })
hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs -c lucid ipc call session toggle"),
    { description = "Menú de sesión (Lucid)" })
