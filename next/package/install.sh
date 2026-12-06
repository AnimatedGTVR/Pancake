#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
NEXT_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
DESTDIR=${DESTDIR:-}
PREFIX=${PREFIX:-/usr}

install -Dm755 "$NEXT_DIR/bin/pancake-session" "$DESTDIR$PREFIX/bin/pancake-session"
install -Dm755 "$NEXT_DIR/bin/pancake-screenshot" "$DESTDIR$PREFIX/bin/pancake-screenshot"
install -Dm755 "$NEXT_DIR/bin/pancake-record" "$DESTDIR$PREFIX/bin/pancake-record"
install -Dm755 "$NEXT_DIR/bin/pancake-recovery" "$DESTDIR$PREFIX/bin/pancake-recovery"
install -Dm755 "$NEXT_DIR/bin/pancake-recovery-console" "$DESTDIR$PREFIX/bin/pancake-recovery-console"
install -Dm755 "$NEXT_DIR/bin/pancake-doctor" "$DESTDIR$PREFIX/bin/pancake-doctor"
install -Dm755 "$NEXT_DIR/bin/pancake-polkit-agent" "$DESTDIR$PREFIX/bin/pancake-polkit-agent"
install -Dm755 "$NEXT_DIR/bin/pancake-lock" "$DESTDIR$PREFIX/bin/pancake-lock"
install -Dm644 "$NEXT_DIR/session/pancake.desktop" "$DESTDIR$PREFIX/share/wayland-sessions/pancake.desktop"
install -Dm644 "$NEXT_DIR/session/pancake-recovery.desktop" "$DESTDIR$PREFIX/share/wayland-sessions/pancake-recovery.desktop"
install -Dm644 "$NEXT_DIR/session/hyprland.conf" "$DESTDIR/etc/pancake/hyprland.conf"
install -Dm644 "$NEXT_DIR/session/recovery-hyprland.conf" "$DESTDIR/etc/pancake/recovery-hyprland.conf"
install -Dm644 "$NEXT_DIR/session/pancake-portals.conf" "$DESTDIR$PREFIX/share/xdg-desktop-portal/pancake-portals.conf"
install -Dm644 "$NEXT_DIR/package/pam/pancake" "$DESTDIR/etc/pam.d/pancake"

find "$NEXT_DIR/shell" -type f \( -name '*.qml' -o -path '*/assets/*' \) -print | while IFS= read -r source; do
    relative=${source#"$NEXT_DIR/shell/"}
    install -Dm644 "$source" "$DESTDIR$PREFIX/share/pancake/shell/$relative"
done

find "$NEXT_DIR/lock" -type f -name '*.qml' -print | while IFS= read -r source; do
    relative=${source#"$NEXT_DIR/lock/"}
    install -Dm644 "$source" "$DESTDIR$PREFIX/share/pancake/lock/$relative"
done

printf 'Pancake Next staged under %s\n' "${DESTDIR:-/}"
