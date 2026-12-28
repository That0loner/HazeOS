#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

PT_DIR="platform-tools/darwin"
ADB="$PT_DIR/adb"
FASTBOOT="$PT_DIR/fastboot"

fail() {
  echo "[ERROR] $*" >&2
  exit 1
}

for f in images/system.img images/system_ext.img images/product.img images/vendor_boot.img images/vbmeta.img \
         "$ADB" "$FASTBOOT" "$PT_DIR/lib64/libc++.dylib"; do
  if [ ! -f "$f" ]; then
    fail "Missing $f - extract the full release zip first."
  fi
done

xattr -dr com.apple.quarantine "$PT_DIR" 2>/dev/null || true
chmod +x "$ADB" "$FASTBOOT" 2>/dev/null || true
"$ADB" version >/dev/null 2>&1 || fail "Bundled adb could not run on this Mac (x86_64 or Apple silicon macOS is required)."
"$FASTBOOT" --version >/dev/null 2>&1 || fail "Bundled fastboot could not run on this Mac (x86_64 or Apple silicon macOS is required)."

wait_fastboot() {
  local n=0
  until "$FASTBOOT" devices 2>/dev/null | grep -qw fastboot; do
    n=$((n + 1))
    if [ "$n" -ge 180 ]; then
      echo "[ERROR] Timed out waiting for a fastboot device." >&2
      echo "        Make sure the phone is in bootloader mode (Power + Volume Down) and USB is connected." >&2
      return 1
    fi
    sleep 1
  done
}

ensure_bootloader() {
  while "$FASTBOOT" getvar is-userspace 2>&1 | grep -qi 'is-userspace: yes'; do
    echo "[*] Device is in fastbootd; rebooting to bootloader..."
    "$FASTBOOT" reboot bootloader
    wait_fastboot
  done
}

wait_userspace() {
  local n=0
  until "$FASTBOOT" getvar is-userspace 2>&1 | grep -qi 'is-userspace: yes'; do
    n=$((n + 1))
    if [ "$n" -ge 120 ]; then
      echo "[ERROR] Did not reach fastbootd. Run 'fastboot reboot fastboot' manually and rerun." >&2
      return 1
    fi
    sleep 1
  done
}

cat <<'EOF'
============================================================
 HazeOS (ColorOS 17 for Pixel 7a lynx) - community port
============================================================

BEFORE YOU START - boot the phone to the bootloader:
  1. Back up anything important. This will WIPE ALL USER DATA.
  2. Power off the phone.
  3. Hold Power + Volume Down until the bootloader screen appears.
  4. Connect the USB cable and keep the phone on that screen.

If USB debugging is already authorized, this script can reboot the
connected phone to the bootloader for you instead.

This will:
  1. Flash vendor_boot (EROFS fstab support) and vbmeta (AVB disabled)
     in the bootloader
  2. Flash system, system_ext and product in fastbootd
  3. WIPE ALL USER DATA (userdata + metadata)

Requirements: Pixel 7a (lynx), unlocked bootloader, stock
DP11.260918.006 firmware as the base. Do NOT re-lock the
bootloader or flash a stock vbmeta.
EOF
read -r -p "Continue? [y/N] " ans
case "$ans" in
  y|Y|yes|YES) ;;
  *) echo "Cancelled."; exit 1 ;;
esac

if "$ADB" devices | tr -d '\r' | grep -qE '^[0-9A-Za-z._:-]+[[:space:]]+device$'; then
  echo "[*] Rebooting connected device to bootloader..."
  "$ADB" reboot bootloader
else
  echo "[*] No authorized ADB device detected."
  echo "    Make sure the phone is in bootloader mode (Power + Volume Down)"
  echo "    with the USB cable connected, then press Enter here."
  read -r _
fi

echo "[*] Waiting for bootloader..."
wait_fastboot
ensure_bootloader
if ! "$FASTBOOT" getvar product 2>&1 | grep -qi 'product: lynx'; then
  fail "This is not a Pixel 7a (lynx). Aborting."
fi
if ! "$FASTBOOT" getvar unlocked 2>&1 | grep -qi 'unlocked: yes'; then
  fail "Bootloader is not unlocked. Aborting."
fi

echo "[*] Flashing vendor_boot..."
"$FASTBOOT" flash vendor_boot images/vendor_boot.img
echo "[*] Flashing vbmeta..."
"$FASTBOOT" flash vbmeta images/vbmeta.img

echo "[*] Rebooting to fastbootd..."
"$FASTBOOT" reboot fastboot
wait_fastboot
wait_userspace

echo "[*] Flashing system..."
"$FASTBOOT" flash system images/system.img
echo "[*] Flashing system_ext..."
"$FASTBOOT" flash system_ext images/system_ext.img
echo "[*] Flashing product..."
"$FASTBOOT" flash product images/product.img

echo "[*] Wiping user data and metadata..."
"$FASTBOOT" erase userdata
"$FASTBOOT" erase metadata

echo "[*] Rebooting..."
"$FASTBOOT" reboot
echo
echo "[OK] Done. First boot can take several minutes. Do NOT re-lock the bootloader."
