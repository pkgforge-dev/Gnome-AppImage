#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	adwaita-fonts         \
	adwaita-icon-theme    \
	dbus                  \
	dconf                 \
	evolution-data-server \
	gnome-backgrounds     \
	gnome-bluetooth-3.0   \
	gnome-control-center  \
	gnome-keyring         \
	gnome-shell           \
	gst-plugin-pipewire   \
	gst-plugins-good      \
	gvfs                  \
	iso-codes             \
	libmalcontent         \
	mutter-devkit         \
	pipewire-jack         \
	sound-theme-freedesktop \
	tecla                 \
	tzdata                \
	xdg-desktop-portal    \
	xorg-xkbcomp

# Relocate GJS D-Bus launcher scripts relative to their own file location.
for _js in \
	/usr/share/gnome-shell/org.gnome.ScreenSaver \
	/usr/share/gnome-shell/org.gnome.Shell.Extensions \
	/usr/share/gnome-shell/org.gnome.Shell.Notifications \
	/usr/share/gnome-shell/org.gnome.Shell.Screencast; do
	if [ -f "$_js" ] && grep -q "prefix: '/usr'" "$_js"; then
		cat <<-'EOF' > "$_js"
		import Gio from 'gi://Gio';
		import {programInvocationName, programArgs} from 'system';

		const _prefix = Gio.File.new_for_uri(import.meta.url)
		    .get_parent().get_parent().get_parent().get_path();
		imports.package.init({
		    name: 'gnome-shell',
		    prefix: _prefix,
		    libdir: `${_prefix}/lib`,
		});
		const {main} = await import(`${imports.package.moduledir}/main.js`);
		await main([programInvocationName, ...programArgs]);
		EOF
	fi
done

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
# Skip qt6-base-mini, gtk3-mini, and glycin-mini (glycin-ng lacks
# Gly-2.typelib, which gnome-shell background.js imports). Keep full icu.
get-debloated-pkgs --add-mesa --prefer-nano \
	opus-mini    \
	libxml2-mini \
	gtk4-mini

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
