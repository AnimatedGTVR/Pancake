#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
STAGE=$(mktemp -d "${TMPDIR:-/tmp}/pancake-preflight.XXXXXX")
errors=0

pass() { printf '  [ok] %s\n' "$*"; }
fail() { printf '  [error] %s\n' "$*" >&2; errors=$((errors + 1)); }
note() { printf '  [info] %s\n' "$*"; }

cd "$ROOT"
printf 'Pancake Debian live-image preflight\n'

printf '\nSource and package staging\n'
if DESTDIR="$STAGE" PREFIX=/usr ./next/package/install.sh >/dev/null; then
    pass "Pancake package stages into an isolated directory"
else
    fail "package staging failed"
fi

while IFS= read -r path; do
    [ -n "$path" ] || continue
    if [ -e "$STAGE$path" ]; then
        :
    else
        fail "manifest entry was not staged: $path"
    fi
done < next/package/manifest.txt

manifest_count=$(grep -c '^/' next/package/manifest.txt)
pass "$manifest_count package manifest entries are present"

for executable in \
    next/package/install.sh \
    scripts/build-debian-iso-container.sh \
    distro/debian-live/config/includes.chroot/usr/local/bin/start-pancake \
    distro/debian-live/config/includes.chroot/usr/local/bin/pancake-live-health
do
    if [ -x "$executable" ]; then
        pass "$executable is executable"
    else
        fail "$executable is not executable"
    fi
done

printf '\nShell syntax\n'
find next/bin scripts distro/debian-live/auto distro/debian-live/config/hooks \
    distro/debian-live/config/includes.chroot/usr/local/bin \
    -type f -print | while IFS= read -r script; do
        case "$script" in
            *.py) continue ;;
        esac
        shebang=$(head -n 1 "$script")
        case "$shebang" in
            *bash*) bash -n "$script" ;;
            *sh*) sh -n "$script" ;;
        esac
    done
pass "shell entry points parse successfully"

printf '\nLive boot wiring\n'
grep -q 'exec /usr/local/bin/start-pancake' \
    distro/debian-live/config/includes.chroot/root/.bash_profile \
    && pass "TTY1 autologin launches start-pancake" \
    || fail "TTY1 does not launch start-pancake"
grep -q 'pancake-live-health' \
    distro/debian-live/config/includes.chroot/usr/local/bin/start-pancake \
    && pass "VM readiness reporter is launched" \
    || fail "VM readiness reporter is not launched"
grep -q 'console=ttyS0,115200n8' distro/debian-live/auto/config \
    && pass "serial boot diagnostics are enabled" \
    || fail "serial boot diagnostics are missing"
grep -q '^export LIBSEAT_BACKEND=builtin$' \
    distro/debian-live/config/includes.chroot/root/.bash_profile \
    && grep -q '^export LIBSEAT_BACKEND=builtin$' \
        distro/debian-live/config/includes.chroot/usr/local/bin/start-pancake \
    && pass "root live session uses the VM-compatible built-in seat backend" \
    || fail "root live session does not consistently use the built-in seat backend"

for package in hyprland quickshell qt6-wayland seatd dbus-user-session xdg-desktop-portal-hyprland procps; do
    if grep -qx "$package" distro/debian-live/config/package-lists/pancake.list.chroot; then
        pass "live package list includes $package"
    else
        fail "live package list is missing $package"
    fi
done

printf '\nHost capabilities (informational)\n'
if command -v podman >/dev/null 2>&1 || command -v docker >/dev/null 2>&1; then
    pass "container runtime available for ISO build"
else
    note "Docker/Podman absent; source is ready but this host cannot build the ISO"
fi
if command -v qemu-system-x86_64 >/dev/null 2>&1; then
    pass "QEMU available for isolated boot test"
else
    note "QEMU absent; this host cannot run the VM smoke test"
fi

printf '\n'
if [ "$errors" -ne 0 ]; then
    printf 'Preflight failed with %s error(s). Staging kept at %s\n' "$errors" "$STAGE" >&2
    exit 1
fi
printf 'Preflight passed. Isolated staging: %s\n' "$STAGE"
