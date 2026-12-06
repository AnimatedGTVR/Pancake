#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
NEXT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
export PATH="$NEXT_DIR/bin:$PATH"

if [ "${PANCAKE_VM_TEST:-0}" != "1" ]; then
    printf '%s\n' 'Refusing to start: set PANCAKE_VM_TEST=1 inside the disposable VM.' >&2
    exit 2
fi

if ! command -v systemd-detect-virt >/dev/null 2>&1 || ! systemd-detect-virt --vm --quiet; then
    printf '%s\n' 'Refusing to start: this machine was not detected as a virtual machine.' >&2
    exit 2
fi

export PANCAKE_SHELL_PATH="$NEXT_DIR/shell"
export PANCAKE_HYPRLAND_CONFIG="$NEXT_DIR/session/hyprland.conf"
export PANCAKE_RECOVERY_CONFIG="$NEXT_DIR/session/recovery-hyprland.conf"
export PANCAKE_RECOVERY_CONSOLE="$NEXT_DIR/bin/pancake-recovery-console"
export PANCAKE_PORTAL_CONFIG="$NEXT_DIR/session/pancake-portals.conf"
exec "$NEXT_DIR/bin/pancake-recovery"
