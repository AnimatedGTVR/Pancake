#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
NEXT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
missing=0

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        printf '  %-18s OK\n' "$1"
    else
        printf '  %-18s MISSING\n' "$1"
        missing=1
    fi
}

printf 'Pancake Next session dependencies\n'
for command_name in Hyprland qs foot brightnessctl curl grim slurp wl-copy wf-recorder setsid xdg-open xdg-user-dir playerctl pancake-lock swaylock swayidle gnome-keyring-daemon secret-tool pancake-polkit-agent pancake-screenshot pancake-record pancake-doctor pancake-recovery pancake-recovery-console; do
    check_command "$command_name"
done

printf '\nSource bundle\n'
for path in \
    "$NEXT_DIR/shell/shell.qml" \
    "$NEXT_DIR/lock/shell.qml" \
    "$NEXT_DIR/package/pam/pancake" \
    "$NEXT_DIR/shell/assets/blossom-day.jpg" \
    "$NEXT_DIR/shell/assets/blossom-night.png" \
    "$NEXT_DIR/session/hyprland.conf" \
    "$NEXT_DIR/session/recovery-hyprland.conf" \
    "$NEXT_DIR/session/pancake-portals.conf" \
    "$NEXT_DIR/session/pancake.desktop" \
    "$NEXT_DIR/session/pancake-recovery.desktop"
do
    if [ -s "$path" ]; then
        printf '  %-18s OK\n' "$(basename "$path")"
    else
        printf '  %-18s MISSING\n' "$path"
        missing=1
    fi
done

if [ "$missing" -ne 0 ]; then
    printf '\nSession is not ready to launch.\n' >&2
    exit 1
fi

printf '\nSession dependency check passed.\n'
