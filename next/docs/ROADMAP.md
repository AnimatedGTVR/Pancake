# Pancake Next roadmap

## Milestone 0 — interaction prototype

Status: active and reviewable in `prototype/` and the private Pancake Blossom
Site.

- Blossom day/night direction
- top bar, running apps, workspace grid, dock, overview, command palette
- Smart Dwindle behaviors and floating transient windows
- settings model and Super command map

## Milestone 1 — native shell scaffold

Status: started in `next/`.

- Quickshell entry point and one instance per monitor
- native layer-shell top bar
- live Hyprland workspace and toplevel models
- native pinned-app dock
- isolated Hyprland session defaults

Exit criteria: the top bar and dock render in a disposable Hyprland VM, update
from real compositor state, and launch/focus real applications.

## Milestone 2 — shell surfaces

Status: started in `next/shell/components/`. The IPC-backed command palette and
workspace overview are implemented as native layer-shell surfaces. Both consume
live Hyprland window/workspace state, and Commands searches installed desktop
entries. Overview now uses compositor-provided window thumbnails with an
icon-and-title fallback.

- overview workspace switching, live window activation, persistent grid or
  horizontal presentation, and guarded live window thumbnails (implemented)
- command, open-window, and installed-application filtering are active
- Super command palette exposed through Quickshell IPC (implemented)
- calendar, notifications, weather, and quick settings
- bottom-edge dock reveal, delayed hiding, and `Super + D` pinning (implemented)
- shared Blossom day/night theme service, wallpaper surfaces, persistent color
  overrides, palette presets, and separate day/night user wallpapers
  (implemented), including automatic wallpaper color extraction with guarded
  brightness and color separation
- Control Center with live PipeWire volume, NetworkManager Wi-Fi, BlueZ,
  UPower battery, brightness command, and Blossom controls (implemented)
- native clock, calendar, and opt-in Open-Meteo weather surface (implemented)
- notification daemon, timed toasts, actions, and history center (implemented)

Exit criteria: the website prototype's core workflow is reproduced with real
Wayland surfaces.

## Milestone 3 — desktop services

- notification persistence across logout and live inline replies (implemented)
- atomic JSON settings persistence and native settings panel (implemented);
  schema migration remains
- screenshot and screen-recording integration with native capture controls
  (implemented)
- NetworkManager, BlueZ, PipeWire, brightness, and power controls
- xdg-desktop-portal configuration for Hyprland screen sharing and GTK chooser
  fallbacks (implemented)
- PolicyKit authentication agent and Secret Service storage (implemented)
- custom multi-monitor Pancake lock surface with PAM authentication and a
  `swaylock` startup fallback (implemented); power-action authorization remains
- native session menu with confirmations, direct lock, and idle locking
  (implemented)

Exit criteria: ordinary desktop tasks work without borrowing UI from another
desktop environment.

## Milestone 4 — session and packaging

- `pancake.desktop` Wayland session entry and guarded launcher (implemented)
- staged install layout and manifest for shell, config, themes, and wallpapers
  (implemented); native distro package formats remain
- bootable development image
- Debian Trixie live-image profile stages Pancake Next and its runtime services
  (implemented); the image still needs its first container build and VM boot
- first-run experience and separate minimal recovery session (implemented)

Exit criteria: Pancake boots in a disposable VM and can be selected from a
display manager without changing the host's active desktop.

## Milestone 5 — hardware alpha

- multi-monitor, fractional scaling, hot-plug, suspend/resume
- Intel, AMD, and NVIDIA coverage
- touchpad gestures and touchscreen behavior
- accessibility and reduced-motion audit
- crash recovery and safe shell restart

Exit criteria: an opt-in alpha suitable for dedicated test machines.

