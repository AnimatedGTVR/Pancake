# Pancake Next

Pancake Next is the real desktop implementation that follows the Blossom
interaction prototype in `../prototype/`.

The first implementation uses Hyprland for the Wayland compositor and
Quickshell for Pancake's native shell surfaces. This lets Pancake own the user
experience while relying on a mature compositor for displays, input, Dwindle,
XWayland, and hardware compatibility.

Nothing in this directory is installed or activated automatically. Development
must stay inside a nested compositor or disposable virtual machine until the
session reaches the hardware-testing milestone.

## Layout

```text
next/
├── bin/                   Session and desktop command helpers
├── package/               Staged installer and file manifest
├── scripts/               Dependency and VM-only smoke checks
├── lock/                  Independent PAM-backed session lock
├── shell/                 Native Quickshell UI
│   ├── shell.qml          Shell entry point
│   ├── assets/            Self-contained Blossom wallpapers
│   └── components/        Native shell surfaces and services
├── session/
│   ├── hyprland.conf      Pancake's compositor defaults
│   └── pancake.desktop    Display-manager session entry
└── docs/
    └── ROADMAP.md         Route from scaffold to bootable alpha
```

## Development contract

- `Super` is the primary command key.
- Smart Dwindle is the default layout.
- Dialogs and transient surfaces float.
- Workspaces use Pancake's grid presentation by default and can switch to a
  horizontal row.
- The shell has one visual language: Blossom light/dark palettes, adaptive
  accents, restrained glass, and fast spring-like motion.
- Components must work on multiple monitors and remain usable without blur.

## Safe validation

Validate package staging and live-image boot wiring with:

```sh
make iso-preflight
```

This writes only to a temporary staging directory. Once an isolated ISO has
been built, `make qemu-debian-smoke` boots it headlessly, records its serial
log, and captures the real VM framebuffer for review.

The shell can eventually be started inside a disposable Hyprland VM with:

```sh
qs -p ./next/shell
```

Do not run that command in the user's active session. The current machine has
Quickshell 0.3.2 but does not have Hyprland, so this scaffold is intentionally
limited to source-level validation for now.

## Package staging

The installer supports `DESTDIR`, so a complete filesystem tree can be checked
without writing to the host:

```sh
stage=$(mktemp -d)
DESTDIR="$stage" ./next/package/install.sh
find "$stage" -type f -print
```

Inside a disposable VM, the guarded smoke-test entry point is:

```sh
PANCAKE_VM_TEST=1 ./next/scripts/run-vm-session.sh
```

It refuses to launch without both the explicit flag and VM detection.

The recovery session has a separate guarded entry point:

```sh
PANCAKE_VM_TEST=1 ./next/scripts/run-vm-recovery.sh
```

## Shell controls

- `Super + Space` opens the searchable command palette.
- `Super + O` opens the workspace overview.
- `Super + Shift + O` switches the overview between grid and horizontal modes.
- `Super + D` toggles whether the dock stays open.
- `Super + Shift + T` cycles Blossom through automatic, light, and dark modes.
- `Super + C` opens the Control Center.
- `Super + W` opens the date, calendar, and weather panel.
- `Super + N` opens notification history.
- `Super + Escape` opens the session menu.
- `Super + L` locks immediately.
- `Super + ,` opens Pancake Settings.
- `Super + Shift + S` opens native capture controls.
- `Ctrl + Shift + S` immediately captures a selected area.
- Left-clicking the Pancake button opens Overview; right-clicking it opens
  Commands.
- Both surfaces close with `Escape` and are exposed through the `shell`
  Quickshell IPC target.
- Overview requests live Hyprland window thumbnails only while it is visible
  and a window belongs to a valid connected monitor. Unsupported or protected
  windows retain their icon, title, and activation control. Live previews can
  be disabled in Settings or with `shell setWindowPreviews false`.
- The dock normally leaves a seven-pixel bottom-edge target, rises when the
  pointer enters it, and hides after a short grace period.
- Automatic Blossom mode follows local time: day begins at 07:00 and night at
  19:00. IPC callers can also use `shell setTheme light`, `dark`, or `auto`.

Settings offers Dynamic, Violet, Rose, Mint, and Amber accent pairs, plus
validated custom primary and secondary colors in `#RRGGBB` format. Dynamic
samples eight prevalent colors from the active wallpaper, favors saturated
mid-brightness choices, and keeps the second color visibly separated from the
first. Users can set separate day and night wallpapers with absolute local
paths. Missing or unreadable custom images stay transparent over the bundled
Blossom wallpaper, so a bad path does not leave the desktop blank. The lock
screen independently resolves the same palette and wallpaper.

Weather uses Open-Meteo only when coordinates are configured for the isolated
Pancake session:

```sh
export PANCAKE_WEATHER_LAT="40.71"
export PANCAKE_WEATHER_LON="-74.01"
export PANCAKE_WEATHER_LOCATION="New York"
export PANCAKE_WEATHER_UNIT="fahrenheit"
```

Without coordinates, the top bar shows the date and the panel explains how to
enable weather. No location lookup occurs automatically.

Pancake registers a freedesktop notification server inside its own session.
Notifications appear as timed top-right toasts and remain in history until they
are dismissed or cleared. Critical notifications stay visible until handled.
Non-transient history is stored atomically at
`$XDG_STATE_HOME/pancake/notifications.json` and capped at 100 entries. Restored
entries remain readable after logout, while actions are available only while
the sending application and live notification still exist. Applications can
also expose an inline reply field; sending a reply removes that notification
from history and hands the text back through the live notification action.

The session menu locks immediately, while logout, suspend, restart, and power
off require a second click. `swayidle` invokes the same lock after ten minutes
and before suspend. The lock is a separate Quickshell process, covers every
monitor through Wayland's session-lock protocol, and authenticates the current
user through `/etc/pam.d/pancake`. It follows the saved Blossom theme and clock
format. Its launcher falls back to `swaylock` when the native bundle cannot
start.

## Persistent settings

Pancake stores user settings atomically in
`$XDG_CONFIG_HOME/pancake/settings.json` (falling back to
`~/.config/pancake/settings.json`). Theme mode, accent pair, day and night
wallpapers, dock pinning, clock format, weather preferences, and workspace
presentation survive shell and session restarts. The `shell` IPC target
provides `setTheme`, `setAccent`, `setWallpapers`, `setDockPinned`,
`setClock24Hour`, `setWorkspaceLayout`, `setWindowPreviews`,
`toggleWorkspaceLayout`, `setWeather`, `resetSettings`, and `toggleSettings`
for automation and shell controls.

The native Settings panel edits these values directly and replaces the dock's
former placeholder settings command.

## Screenshots

`Ctrl + Shift + S` selects an area, saves it under the user's Pictures
directory, and copies it to the clipboard. `Print` captures the full display,
while `Shift + Print` selects an area. `Super + Shift + S` opens Pancake's
native capture controls, including a clipboard-only capture and a shortcut to
the screenshot folder. Capture results and failures are reported through the
Pancake notification service.

The same capture panel starts area or full-display video recording. A live
status service changes the action to Stop while `wf-recorder` is active.
`Super + Shift + R` toggles area recording and `Super + Alt + R` toggles
full-display recording. Videos are stored under the user's Videos directory in
`Screen Recordings`. A red `REC` indicator in the top bar remains visible while
recording and opens the Capture panel when clicked.

## Desktop portals

Pancake identifies itself as `Pancake:Hyprland` and installs a desktop-specific
portal preference file. Hyprland handles screen casting, screenshots, and
global shortcuts; the GTK backend supplies file, application, and print
choosers. The live launcher creates a D-Bus session when the TTY does not
already have one, allowing portal backends to activate normally.

## Credentials and authorization

Pancake starts GNOME Keyring's Secret Service component for saved network and
application credentials. The Debian image includes the PAM integration for
unlocking a login keyring and `secret-tool` for diagnostics. Passwordless live
sessions may still request a keyring password on first use because no login
password was available to unlock it.

Administrative actions use the KDE PolicyKit authentication agent. Pancake
starts it through `pancake-polkit-agent`, which locates Debian's
architecture-specific libexec path instead of assuming a single `/usr/lib`
layout.

## First run

The first Pancake session opens a four-step Blossom welcome flow after settings
finish loading. It introduces the desktop, chooses grid or horizontal
workspaces, chooses a theme mode, and teaches the main Super shortcuts. Finish
or Skip stores `onboardingComplete` in the settings file. The tour can be
opened again from Settings or with the `shell showWelcome` IPC method.

## Recovery mode

Display managers expose a separate **Pancake (Recovery)** session. It starts a
minimal Hyprland configuration with animations, blur, shadows, and automatic
shell startup disabled, then opens a recovery console. The console can run
`pancake-doctor`, start or restart Quickshell, show its recovery log, and move a
broken settings file to a timestamped backup before clean defaults are created.
`Super + Return` always opens another terminal and `Super + Shift + Q` leaves
the recovery session.

