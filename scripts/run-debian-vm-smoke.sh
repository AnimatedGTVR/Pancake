#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
ISO=${1:-}
TIMEOUT=${PANCAKE_VM_BOOT_TIMEOUT:-180}

if [[ -z "$ISO" ]]; then
    ISO=$(find "$ROOT/iso/out/debian" -maxdepth 1 -type f -name 'pancake-debian-*.iso' -printf '%T@ %p\n' 2>/dev/null \
        | sort -nr | head -n 1 | cut -d' ' -f2- || true)
fi
if [[ -z "$ISO" || ! -f "$ISO" ]]; then
    printf 'error: no Debian ISO found; run make iso-debian first or pass an ISO path\n' >&2
    exit 1
fi
command -v qemu-system-x86_64 >/dev/null 2>&1 || {
    printf 'error: qemu-system-x86_64 is required for the isolated boot test\n' >&2
    exit 1
}
command -v python3 >/dev/null 2>&1 || {
    printf 'error: python3 is required to capture the VM screenshot\n' >&2
    exit 1
}

stamp=$(date +%Y%m%d-%H%M%S)
output="$ROOT/iso/out/debian/smoke-$stamp"
mkdir -p "$output"
serial_log="$output/serial.log"
ppm="$output/pancake-vm.ppm"
png="$output/pancake-vm.png"
monitor_socket="/tmp/pancake-qemu-monitor-$$.sock"
qemu_pid=''

cleanup() {
    if [[ -n "$qemu_pid" ]] && kill -0 "$qemu_pid" 2>/dev/null; then
        kill "$qemu_pid" 2>/dev/null || true
        wait "$qemu_pid" 2>/dev/null || true
    fi
    rm -f "$monitor_socket"
}
trap cleanup EXIT

qemu_args=(
    -machine q35
    -m 4096
    -smp 4
    -cdrom "$ISO"
    -boot d
    -device virtio-vga
    -device virtio-tablet
    -nic user,model=virtio-net-pci
    -display none
    -serial "file:$serial_log"
    -monitor "unix:$monitor_socket,server=on,wait=off"
    -no-reboot
)
if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    qemu_args=(-enable-kvm "${qemu_args[@]}")
fi

printf 'Booting %s in an isolated QEMU VM\n' "$ISO"
printf 'Artifacts: %s\n' "$output"
qemu-system-x86_64 "${qemu_args[@]}" >"$output/qemu.log" 2>&1 &
qemu_pid=$!

# Debian Live's BIOS menu may wait indefinitely even when the UEFI menu has a
# timeout. Press Enter through the QEMU monitor so the smoke test always boots
# the default live entry. Repeating it is harmless if firmware is still early.
python3 - "$monitor_socket" <<'PY'
import socket
import sys
import time

monitor = sys.argv[1]
for delay in (3, 4, 5):
    time.sleep(delay)
    client = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
    try:
        client.connect(monitor)
        client.settimeout(1)
        try:
            client.recv(4096)
        except TimeoutError:
            pass
        client.sendall(b"sendkey ret\n")
    except (FileNotFoundError, ConnectionRefusedError):
        pass
    finally:
        client.close()
PY

deadline=$((SECONDS + TIMEOUT))
ready=false
while (( SECONDS < deadline )); do
    if ! kill -0 "$qemu_pid" 2>/dev/null; then
        printf 'error: QEMU exited before Pancake became ready\n' >&2
        break
    fi
    if [[ -f "$serial_log" ]] && grep -q 'PANCAKE_VM_READY' "$serial_log"; then
        ready=true
        printf 'Pancake reported Hyprland, Quickshell, and the IPC socket ready.\n'
        sleep 3
        break
    fi
    sleep 1
done

python3 - "$monitor_socket" "$ppm" <<'PY'
import socket
import sys
import time

monitor, output = sys.argv[1:]
client = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
for _ in range(100):
    try:
        client.connect(monitor)
        break
    except (FileNotFoundError, ConnectionRefusedError):
        time.sleep(0.1)
else:
    raise SystemExit("could not connect to the QEMU monitor")

client.settimeout(2)
try:
    client.recv(4096)
except TimeoutError:
    pass
client.sendall(f"screendump {output}\n".encode())
time.sleep(2)
client.sendall(b"quit\n")
client.close()
PY

wait "$qemu_pid" 2>/dev/null || true
qemu_pid=''

if [[ -f "$ppm" ]]; then
    "$ROOT/scripts/ppm-to-png.py" "$ppm" "$png"
    printf 'VM screenshot: %s\n' "$png"
else
    printf 'error: QEMU did not produce a framebuffer screenshot\n' >&2
    exit 1
fi

if [[ "$ready" != true ]]; then
    printf 'error: Pancake did not report ready within %ss; inspect %s\n' "$TIMEOUT" "$serial_log" >&2
    exit 1
fi

printf 'VM smoke test passed. Serial log: %s\n' "$serial_log"
