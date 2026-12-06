<p align="center">
  <img src="./pancakes.png" alt="Pancake Logo" width="240">
</p>

<h1 align="center">Pancake</h1>

<p align="center">
  <b>The sweetest, smoothest desktop environment.</b>
</p>

<p align="center">
  <i>A keyboard-first Blossom desktop for Wayland.</i>
</p>

---

Pancake Next is a desktop environment built from Hyprland and a native
Quickshell interface. The earlier experimental Smithay compositor remains in
the repository as archived development work while the new desktop is brought
up in an isolated live image.

Its visual style is **Blossom**: a warm, wallpaper-driven interface combining
the polish of macOS and GNOME with keyboard-first controls and Dwindle tiling.

> [!WARNING]
> Pancake Next is still in early development. Its shell is packaged for a
> disposable Debian VM, but the image has not completed its first boot test.
>
> Pancake is also **not part of the Abora OS ecosystem**. It is its own separate project.

---

## Status

The Pancake Next source currently includes:

* Smart Dwindle tiling and floating transient windows
* Workspace Overview with live window previews and searchable commands
* running-app top bar and pressure-revealed dock
* customizable Blossom themes with wallpaper-derived dynamic accent palettes
* Control Center, calendar, weather, and notifications
* persistent native settings, capture controls, and desktop portals
* first-run theme, workspace, and shortcut setup
* a minimal recovery session with diagnostics and settings backup
* Secret Service credential storage and PolicyKit authentication prompts
* a Blossom multi-monitor lock screen with PAM authentication
* packageable Wayland session and Debian live-image staging

The session is ready for its first VM smoke test, but is not ready as a daily
desktop.

---

## Safe staging

Pancake Next can be staged into a temporary filesystem without installing it:

```sh
stage=$(mktemp -d)
DESTDIR="$stage" ./next/package/install.sh
find "$stage" -type f -print
```

The session itself must currently be tested in the disposable live image or a
VM. See [`next/README.md`](next/README.md) for its guarded launch workflow.

---

## Keybindings

| Binding          | Action                 |
| ---------------- | ---------------------- |
| `Super+Space`    | Pancake Commands       |
| `Super+O`        | Workspace Overview     |
| `Super+Shift+O`  | Switch overview layout |
| `Super+Enter`    | Open terminal          |
| `Super+Q`        | Close focused window   |
| `Super+F`        | Toggle floating        |
| `Super+C`        | Control Center         |
| `Super+W`        | Date and weather       |
| `Super+N`        | Notification history   |
| `Super+Escape`   | Session menu           |
| `Super+L`        | Lock screen            |
| `Super+,`        | Pancake Settings       |
| `Super+Shift+S`  | Capture controls       |
| `Ctrl+Shift+S`   | Region screenshot      |
| `Print`          | Full screenshot        |
| `Super+Shift+R`  | Toggle area recording  |
| `Super+Alt+R`    | Toggle full recording  |

---

## ISO

Pancake ships as its own Debian Live-based Linux distribution.

First validate the live-image wiring without installing or starting anything:

```sh
make iso-preflight
```

Then build the ISO with Docker or Podman:

```sh
make iso
```

Output:

```text
iso/out/debian/pancake-debian-latest.iso
```

Run interactively in QEMU:

```sh
make qemu-debian
```

Or run the automated first-boot check. It waits for Hyprland and Quickshell,
records the serial console, and saves a framebuffer screenshot beside the ISO:

```sh
make qemu-debian-smoke
```

Live ISO login:

```text
user: root
password: none
```

Pancake starts automatically on TTY1. The live shell opens a terminal with
`Super+Enter`. Root autologin is temporary for the disposable alpha image and
will be replaced by the installer/user-creation flow before daily use.

---

## Make Targets

```text
make iso          Build the Debian Pancake Next ISO in a container
make iso-debian   Same as `make iso`
make iso-preflight Validate package and boot wiring without building
make qemu-debian  Boot the newest Debian ISO in QEMU
make qemu-debian-smoke  Headless boot, serial log, and framebuffer capture
make iso-ubuntu   Build the legacy Ubuntu comparison image
make iso-arch     Build the legacy Arch comparison image
```

The Rust/Smithay targets remain available for maintaining the archived
compositor experiment.

---

## License

GPL-3.0
