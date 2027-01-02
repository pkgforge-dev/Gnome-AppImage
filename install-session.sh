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

pick_dir() {
	if can_write_dir "$1"; then
		printf '%s\n' "$1"
	elif can_write_dir "$2"; then
		printf '%s\n' "$2"
	else
		echo "Neither $1 nor $2 is writable" >&2
		exit 1
	fi
}

[ "$(id -u)" = 0 ] || { echo "Run as root: sudo $0 $*" >&2; exit 1; }

if [ "${1:-}" = "--uninstall" ]; then
	_removed=0
	for _path in \
		"$DEFAULT_DESKTOP_DIR/$DESKTOP_NAME" \
		"$FALLBACK_DESKTOP_DIR/$DESKTOP_NAME" \
		"$DEFAULT_DIR/$APP_NAME" \
		"$FALLBACK_DIR/$APP_NAME"; do
		if [ -e "$_path" ] || [ -L "$_path" ]; then
			rm -f "$_path"
			case "$_path" in
				*/"$APP_NAME") rmdir "${_path%/*}" 2>/dev/null || : ;;
			esac
			echo "Removed $_path"
			_removed=1
		fi
	done
	[ "$_removed" = 1 ] || echo "Nothing to remove"
	exit 0
fi

[ -f "${1:-}" ] || { echo "Usage: sudo $0 /path/to/GNOME-*.AppImage | --uninstall" >&2; exit 1; }

# /usr/local/libexec gets usr_t on SELinux systems without adding to PATH.
DIR=$(pick_dir "$DEFAULT_DIR" "$FALLBACK_DIR")
DESKTOP_DIR=$(pick_dir "$DEFAULT_DESKTOP_DIR" "$FALLBACK_DESKTOP_DIR")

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
