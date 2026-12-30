#!/bin/sh
set -eu

DIR=/opt/gnome-appimage
APP="$DIR/GNOME.AppImage"
DESKTOP=/usr/share/wayland-sessions/gnome-appimage.desktop

[ "$(id -u)" = 0 ] || { echo "Run as root: sudo $0 $*" >&2; exit 1; }

if [ "${1:-}" = "--uninstall" ]; then
	rm -f "$DESKTOP" "$APP"
	rmdir "$DIR" 2>/dev/null || :
	echo "Removed $DESKTOP and $APP"
	exit 0
fi

[ -f "${1:-}" ] || { echo "Usage: sudo $0 /path/to/GNOME-*.AppImage | --uninstall" >&2; exit 1; }
install -Dm755 "$1" "$APP"
mkdir -p /usr/share/wayland-sessions
printf '[Desktop Entry]\nName=GNOME (AppImage)\nComment=GNOME 51 Wayland session\nExec=%s --display-server --wayland\nTryExec=%s\nType=Application\nDesktopNames=GNOME\n' "$APP" "$APP" > "$DESKTOP"
chmod 644 "$DESKTOP"
echo "Installed $DESKTOP -> $APP"
