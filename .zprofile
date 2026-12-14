[ -f ~/.profile ] && . ~/.profile

if [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ]; then
  case "$(tty)" in
    /dev/tty1|/dev/tty2)
      exec env WLR_RENDERER=gles2 dbus-run-session wayfire
      ;;
  esac
fi
