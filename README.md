<div align="center">

# Gnome-AppImage

[![GitHub Downloads](https://img.shields.io/github/downloads/pkgforge-dev/Gnome-AppImage/total?logo=github&label=GitHub%20Downloads)](https://github.com/pkgforge-dev/Gnome-AppImage/releases/latest)
[![CI Build Status](https://github.com/pkgforge-dev/Gnome-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/pkgforge-dev/Gnome-AppImage/releases/latest)
[![Latest Stable Release](https://img.shields.io/github/v/release/pkgforge-dev/Gnome-AppImage)](https://github.com/pkgforge-dev/Gnome-AppImage/releases/latest)

<p align="center">
  <img src="https://github.com/pkgforge-dev.png" width="128" />
</p>


| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/pkgforge-dev/Gnome-AppImage/releases/latest) | [Click here](https://gitlab.gnome.org/GNOME/gnome-shell) |

</div>

---

AppImage made using [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh), which makes it extremely easy to turn any binary into a portable package reliably without using containers or similar tricks.

**This AppImage bundles everything and it should work on any Linux distro, including old and musl-based ones.**

This AppImage doesn't require FUSE to run at all, thanks to the [uruntime](https://github.com/VHSgunzo/uruntime).

This AppImage is also supplied with a self-updater by default, so any updates to this application won't be missed, you will be prompted for permission to check for updates and if agreed you will then be notified when a new update is available.

Self-updater is disabled by default if AppImage managers like [am](https://github.com/ivan-hc/AM), [soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) exist, which manage AppImage updates.

## Install

```sh
sudo ./install-session.sh /path/to/GNOME-*.AppImage
```

## Uninstall

```sh
sudo ./install-session.sh --uninstall
```

---

More at: [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
