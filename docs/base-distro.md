# Pancake OS Base Distro

Pancake is its own desktop environment and should not be branded or structured as Abora.

The default live ISO base is Debian Live. It stages Pancake Next's Hyprland and
Quickshell session into the image without installing anything on the build host.
The Ubuntu and Arch profiles remain legacy comparison targets.

## Default ISO

Build the Debian Live ISO:

```sh
make iso-preflight
make iso
```

On an Arch/pacman host, install a container runtime first:

```sh
sudo pacman -S docker
sudo systemctl enable --now docker
```

The build runs Debian's `live-build` inside a Debian container. Do not install `live-build` on the Arch host.

The container installs Hyprland and Quickshell from Trixie backports, then uses
`next/package/install.sh` with `DESTDIR` to stage the Pancake shell, compositor
configuration, wallpapers, PAM-backed lock surface, launcher, and
display-manager entry into the image.
The image also includes Pancake's Hyprland/GTK portal routing so sandboxed apps
can open files and use screen sharing inside the session.

The Debian ISO is written to:

```sh
iso/out/debian/pancake-debian-latest.iso
```

Boot this file. Older files named like `iso/out/pancake-YYYY.MM.DD-x86_64.iso` are legacy Arch ISOs.

## Legacy Arch ISO

The old Arch-based image can still be built explicitly:

```sh
sudo make iso-arch
```

Keep this only as a temporary comparison target while the Debian base is tested.

Legacy Arch ISO output goes under:

```sh
iso/out/arch/
```

## Live Session

The Debian image temporarily uses root autologin on TTY1 for the disposable
alpha. Pancake normally starts automatically from that login. This is a bring-up
shortcut, not the planned installed-system login design.

The profile normally starts automatically on TTY1. It can also be started with:

```sh
start-pancake
```

The live profile starts Pancake Next directly. Use `Super+Enter` for a terminal.

## Automated VM smoke test

After building the ISO, run:

```sh
make qemu-debian-smoke
```

The QEMU runner boots without touching the active desktop, watches the serial
console for Hyprland, Quickshell, and the Hyprland IPC socket, then saves a PNG
of the VM framebuffer under `iso/out/debian/smoke-*/`. A successful process
check plus a readable screenshot is the first-boot alpha gate.
