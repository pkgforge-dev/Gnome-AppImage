#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q gnome-shell | awk '{print $2; exit}') # example command to get version of application here
export ARCH VERSION
export OUTPATH=./dist
export OUTNAME=GNOME-"${VERSION#*:}"-anylinux-"$ARCH".AppImage
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=DUMMY
export DESKTOP=DUMMY
export MAIN_BIN=gnome-shell
export PATH_MAPPING='/usr/bin/Xwayland:${SHARUN_DIR}/bin/Xwayland
/usr/bin/gnome-control-center:${SHARUN_DIR}/bin/gnome-control-center
/usr/bin/tecla:${SHARUN_DIR}/bin/tecla
/usr/bin/xkbcomp:${SHARUN_DIR}/bin/xkbcomp'
export PATH_MAPPING_HARDCODED='Xwayland'
# org.gnome.Shell.Screencast loads GStreamer via GJS, not direct DT_NEEDED.
export DEPLOY_GSTREAMER=1

MUTTER_DIR=$(find /usr/lib -maxdepth 1 -type d -name 'mutter-*' | head -n 1)
if [ -z "$MUTTER_DIR" ]; then
	echo "ERROR: Could not find /usr/lib/mutter-*" >&2
	exit 1
fi

# Deploy dependencies
# Do NOT set LIBSYSTEMD_STUB=1: libmutter calls sd-login APIs.
quick-sharun \
	/usr/bin/gnome-shell                \
	/usr/bin/gnome-control-center       \
	/usr/bin/gnome-extensions           \
	/usr/bin/gnome-session*             \
	/usr/bin/mutter                     \
	/usr/bin/gjs*                       \
	/usr/bin/dconf                      \
	/usr/bin/dbus-daemon                \
	/usr/bin/dbus-send                  \
	/usr/bin/glib-compile-schemas       \
	/usr/bin/gnome-keyring-daemon       \
	/usr/bin/ibus-daemon                \
	/usr/bin/tecla                      \
	/usr/bin/Xwayland                   \
	/usr/bin/xkbcomp                    \
	/usr/lib/camel-lock-helper-1.2      \
	/usr/lib/dconf-service              \
	/usr/lib/evolution-addressbook-factory-subprocess \
	/usr/lib/evolution-calendar-factory \
	/usr/lib/evolution-calendar-factory-subprocess \
	/usr/lib/evolution-source-registry  \
	/usr/lib/gnome-control-center-*     \
	/usr/lib/gnome-shell-calendar-server \
	/usr/lib/gnome-shell-hotplug-sniffer \
	/usr/lib/gnome-shell-perf-helper    \
	/usr/lib/gnome-shell-portal-helper  \
	/usr/lib/gnome-session-*            \
	/usr/lib/gvfsd*                     \
	/usr/lib/ibus/ibus-dconf            \
	/usr/lib/ibus/ibus-engine-simple    \
	/usr/lib/ibus/ibus-x11              \
	/usr/lib/mutter-*                   \
	/usr/lib/xdg-desktop-portal-gnome   \
	/usr/lib/gsd-*                      \
	/usr/lib/gnome-shell                \
	/usr/lib/gnome-settings-daemon-*    \
	/usr/lib/gweather-locations         \
	/usr/lib/gjs                        \
	/usr/lib/libgirepository-2.0.so*    \
	/usr/lib/libaccountsservice.so*     \
	/usr/lib/libgdm.so*                 \
	/usr/lib/libgeoclue-2.so*           \
	/usr/lib/libglycin-2.so*            \
	/usr/lib/libgnome-autoar-0.so*      \
	/usr/lib/libgnome-bg-4.so*          \
	/usr/lib/libgnome-bluetooth-3.0.so* \
	/usr/lib/libgnome-qr-4.so*          \
	/usr/lib/libgweather-4.so*          \
	/usr/lib/libibus-1.0.so*            \
	/usr/lib/libmalcontent-0.so*        \
	/usr/lib/libnma-gtk4.so*            \
	/usr/lib/libsoup-3.0.so*            \
	/usr/lib/libupower-glib.so*         \
	/usr/lib/libwebkitgtk-6.0.so*       \
	/usr/share/gnome-control-center     \
	/usr/share/evolution-data-server    \
	/usr/share/fonts/Adwaita            \
	/usr/share/gnome-shell              \
	/usr/share/gnome-session            \
	/usr/share/gnome-settings-daemon    \
	/usr/share/gvfs                     \
	/usr/share/ibus/component           \
	/usr/share/ibus/keymaps             \
	/usr/share/libwacom                 \
	/usr/share/sounds/freedesktop       \
	/usr/share/xml/iso-codes            \
	/usr/share/xdg-desktop-portal       \
	/usr/share/wayland-sessions         \
	/usr/share/applications             \
	/usr/share/dbus-1                   \
	/usr/share/zoneinfo

# Additional changes can be done in between here
# Workaround for Anylinux-AppImages#1068: quick-sharun rewrites all /usr/lib
# occurrences in libmutter, gsd-print-notifications, and gnome-session to
# /tmp/<3chars> (AppDir/lib), while deploying these helpers into AppDir/bin.
for _h in \
	camel-lock-helper-1.2 \
	evolution-addressbook-factory-subprocess \
	evolution-calendar-factory-subprocess \
	gnome-control-center-print-renderer \
	gnome-session-init-worker \
	gsd-printer               \
	gvfsd-fuse                \
	mutter-backlight-helper   \
	mutter-devkit             \
	mutter-x11-frames; do
	if [ -e "./AppDir/bin/$_h" ]; then
		ln -s "../bin/$_h" "./AppDir/lib/$_h"
	fi
done

if [ -e ./AppDir/bin/ibus-x11 ]; then
	mkdir -p ./AppDir/lib/ibus
	ln -s ../../bin/ibus-x11 ./AppDir/lib/ibus/ibus-x11
fi

rm -f \
	./AppDir/share/gvfs/remote-volume-monitors/udisks2.monitor \
	./AppDir/share/ibus/component/gtkextension.xml \
	./AppDir/share/ibus/component/gtkpanel.xml
find ./AppDir/share/gvfs -type d -empty -delete

mkdir -p \
	./AppDir/share/backgrounds/gnome \
	./AppDir/share/gnome-background-properties
cp /usr/share/backgrounds/gnome/adwaita-l.jxl /usr/share/backgrounds/gnome/adwaita-d.jxl \
	./AppDir/share/backgrounds/gnome/
cp /usr/share/gnome-background-properties/adwaita.xml \
	./AppDir/share/gnome-background-properties/

_gnome_link=/tmp/.anylinux-gnome
sed -i "s|/usr/lib/gvfsd-|$_gnome_link/bin/gvfsd-|g" \
	./AppDir/share/gvfs/mounts/*.mount
sed -i "s|<exec>/usr/lib/ibus/|<exec>$_gnome_link/bin/|g" \
	./AppDir/share/ibus/component/*.xml
sed -i "s|/usr/share/backgrounds/gnome/|$_gnome_link/share/backgrounds/gnome/|g" \
	./AppDir/share/gnome-background-properties/adwaita.xml \
	./AppDir/share/glib-2.0/schemas/org.gnome.desktop.background.gschema.xml
sed -i "s|/usr/share/backgrounds/gnome/adwaita-timed.xml|$_gnome_link/share/backgrounds/gnome/adwaita-l.jxl|g" \
	./AppDir/share/glib-2.0/schemas/org.gnome.desktop.screensaver.gschema.xml
glib-compile-schemas ./AppDir/share/glib-2.0/schemas

find ./AppDir/share/applications -type f ! \( \
	-name 'gnome-*-panel.desktop' \
	-o -name 'org.gnome.Settings.desktop' \
	-o -name 'org.gnome.Shell.*.desktop' \
	-o -name 'org.gnome.Tecla.desktop' \
\) -delete

find ./AppDir/share/dbus-1 -type f ! \( \
	-name 'ca.desrt.dconf.service' \
	-o -name 'org.gnome.ScreenSaver.service' \
	-o -name 'org.gnome.Shell.*.service' \
	-o -name 'org.gnome.Settings*.service' \
	-o -name 'org.gnome.evolution.dataserver.Calendar8.service' \
	-o -name 'org.gnome.evolution.dataserver.Sources5.service' \
	-o -name 'org.gnome.keyring.service' \
	-o -name 'org.freedesktop.impl.portal.Secret.service' \
	-o -name 'org.freedesktop.impl.portal.desktop.gnome.service' \
	-o -name 'org.freedesktop.secrets.service' \
	-o -name 'org.gtk.vfs.Daemon.service' \
	-o -name 'org.gtk.vfs.Metadata.service' \
\) -delete
find ./AppDir/share/dbus-1 -type d -empty -delete

printf 'GNOME_SHELL_DATADIR=${SHARUN_DIR}/share/gnome-shell\n' >> ./AppDir/.env
printf 'GI_TYPELIB_PATH=${SHARUN_DIR}/lib/girepository-1.0:${SHARUN_DIR}/lib/%s:${SHARUN_DIR}/lib/gnome-shell:${SHARUN_DIR}/lib/gnome-shell/girepository-1.0:${SHARUN_DIR}/lib/gjs/girepository-1.0\n' "${MUTTER_DIR##*/}" >> ./AppDir/.env
printf 'XDG_CURRENT_DESKTOP=GNOME\nXDG_SESSION_TYPE=wayland\n' >> ./AppDir/.env

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Use --simple-test because headless CI has no /run/dbus/system_bus_socket,
# which makes gnome-shell throw:
# timeLimitsManager.js:193: Gio.IOErrorEnum: Could not connect: No such file or directory
quick-sharun --simple-test ./dist/*.AppImage
