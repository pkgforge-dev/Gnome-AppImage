#!/bin/sh
set -eu

DEFAULT_DIR=/opt/gnome-appimage
FALLBACK_DIR=/usr/local/libexec/gnome-appimage
DEFAULT_DESKTOP_DIR=/usr/share/wayland-sessions
FALLBACK_DESKTOP_DIR=/usr/local/share/wayland-sessions
APP_NAME=GNOME.AppImage
DESKTOP_NAME=gnome-appimage.desktop

can_write_dir() {
	_p=$1
	while [ ! -e "$_p" ] && [ ! -L "$_p" ]; do
		_next=${_p%/*}
		[ -n "$_next" ] || _next=/
		[ "$_next" != "$_p" ] || break
		_p=$_next
	done
	[ -d "$_p" ] || return 1
	_probe=$(mktemp "$_p/.gnome-appimage.XXXXXX" 2>/dev/null) || return 1
	rm -f "$_probe"
}

[ "$(id -u)" = 0 ] || { echo "Run as root: sudo $0 $*" >&2; exit 1; }

if [ "${1:-}" = "--uninstall" ]; then
	_removed=0
	for _d in "$DEFAULT_DESKTOP_DIR/$DESKTOP_NAME" "$FALLBACK_DESKTOP_DIR/$DESKTOP_NAME"; do
		if [ -e "$_d" ] || [ -L "$_d" ]; then
			rm -f "$_d"
			echo "Removed $_d"
			_removed=1
		fi
	done
	for _dir in "$DEFAULT_DIR" "$FALLBACK_DIR"; do
		_app="$_dir/$APP_NAME"
		if [ -e "$_app" ] || [ -L "$_app" ]; then
			rm -f "$_app"
			rmdir "$_dir" 2>/dev/null || :
			echo "Removed $_app"
			_removed=1
		fi
	done
	if [ "$_removed" = 0 ]; then
		echo "Nothing to remove"
	fi
	exit 0
fi

[ -f "${1:-}" ] || { echo "Usage: sudo $0 /path/to/GNOME-*.AppImage | --uninstall" >&2; exit 1; }

if can_write_dir "$DEFAULT_DIR"; then
	DIR="$DEFAULT_DIR"
elif can_write_dir "$FALLBACK_DIR"; then
	# /usr/local/libexec gets usr_t on SELinux systems without adding to PATH.
	DIR="$FALLBACK_DIR"
else
	echo "Neither $DEFAULT_DIR nor $FALLBACK_DIR is writable" >&2
	exit 1
fi

if can_write_dir "$DEFAULT_DESKTOP_DIR"; then
	DESKTOP_DIR="$DEFAULT_DESKTOP_DIR"
elif can_write_dir "$FALLBACK_DESKTOP_DIR"; then
	DESKTOP_DIR="$FALLBACK_DESKTOP_DIR"
else
	echo "Neither $DEFAULT_DESKTOP_DIR nor $FALLBACK_DESKTOP_DIR is writable" >&2
	exit 1
fi

APP="$DIR/$APP_NAME"
DESKTOP="$DESKTOP_DIR/$DESKTOP_NAME"

install -Dm755 "$1" "$APP"
mkdir -p "$DESKTOP_DIR"
printf '[Desktop Entry]\nName=GNOME (AppImage)\nComment=GNOME 51 Wayland session\nExec=%s --display-server --wayland\nTryExec=%s\nType=Application\nDesktopNames=GNOME\n' "$APP" "$APP" > "$DESKTOP"
chmod 644 "$DESKTOP"
echo "Installed $DESKTOP -> $APP"

if [ "$DESKTOP_DIR" = "$FALLBACK_DESKTOP_DIR" ]; then
	echo "Note: $DESKTOP_DIR requires a display manager that scans it (GDM, SDDM 0.21+, ReGreet)."
	echo "LightDM, tuigreet, and older SDDM need explicit configuration to include it."
fi
