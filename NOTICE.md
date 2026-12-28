# NOTICE / Legal information

## Unofficial community port

This package is an **unofficial, non-commercial community port** of ColorOS 17
to the Google Pixel 7a (`lynx`). It is not affiliated with, sponsored by,
endorsed by, or supported by Google LLC, OPPO, OnePlus, or any mobile carrier.
"Android", "Pixel" and "Google" are trademarks of Google LLC. "ColorOS",
"OPPO", "OnePlus" and "Oplus" are trademarks of their respective owners. All
trademarks are the property of their respective owners and are used only to
describe the software and hardware involved.

## Proprietary software and third-party components

The images contain proprietary software and firmware-adjacent components
extracted from a OnePlus 13 ColorOS 17 OTA and from Google Pixel camera and
support packages, including but not limited to:

- ColorOS / OPPO / OnePlus / Oplus framework, applications, libraries and
  configuration files (from OnePlus 13 `CPH2653_17.0.2.300(EX01)`).
- Google Pixel Camera and Pixel Camera Services APKs and supporting files
  (`com.google.android.GoogleCamera`, `com.google.android.apps.camera.services`,
  `com.google.pixel.camera.services`).
- AOSP/Android components and libraries under their respective open-source
  licenses.

These components remain the property of their respective copyright holders
and are governed by their own license terms. They are **not** open source and
are **not** relicensed by this project. You must own a compatible device and
only use these files for personal interoperability/testing where permitted by
the laws of your jurisdiction. Do not sell, redistribute commercially, or use
this package to infringe any rights holder's intellectual property. If you are
a rights holder and want content removed, contact the repository maintainer.

## Bundled Android SDK Platform Tools

The release zip bundles unmodified Android SDK Platform Tools 37.0.3
(`adb` and `fastboot` binaries for Windows, Linux x86_64 and macOS) under
`platform-tools/`, downloaded from Google's official
`dl.google.com/android/repository/platform-tools-latest-*.zip` archives.
Android SDK Platform Tools are Copyright (C) Google LLC and licensed under
the Apache License, Version 2.0. Full notices and license text from the
official archives are included in `platform-tools/windows/NOTICE.txt`,
`platform-tools/linux/NOTICE.txt` and `platform-tools/darwin/NOTICE.txt`.

## Modified files

This port modifies or replaces parts of the donor/userspace system, including
`framework.jar`, `services.jar`, `oplus-services.jar`,
`oplus-telephony-common-ext.jar`, `init.rc`, SELinux policy/CIL and file
contexts, permission XML, display/HDR configuration, `build.prop`, and adds a
small custom-signed configuration provider APK
(`com.oplus.customize.coreapp.configmanager`), a custom-signed static
Settings overlay (`com.hazeos.settings.overlay` 1.4, HazeOS branding/About
device resources), a custom-signed panoramic AOD helper
(`org.lynxport.panoramicall`), and an offline `HazeOS Updater` stub that
replaces the ColorOS OTA client (`com.oplus.ota`). `oplus-services.jar` also
contains the port's SurfaceFlinger-based HDR brightness-boost patch
(pre-split whole-panel brightness; no split SDR/HDR nit patch) and
one-time AOD/fingerprint default seeding hooks (`ColorOSPortDefaults` v4,
Full-screen AOD by default with Partial screen selectable), plus a one-time
disable of the ColorOS AudioEffectCenter boot receiver
(`com.oplus.audio.effectcenter.BootCompletedReceiver`) to stop its missing
vendor-effect retry loop at boot. The HazeOS About wordmark is a plain
bright-white, non-bold rendering using the donor ColorOS OPPO Sans font
("O Sans" regular). It removes the donor camera
app, Qualcomm
`WorkloadClassifier` (`system_ext/app/workloadclassifier` and its model
library), live wallpaper picker/assets, donor ColorOS OTA/firmware-update
components and private development ADB files, and does not include Google's
`PersistentBackgroundCameraServices` package (which is incompatible with the
ColorOS framework signature). About device customization credits
`Made with ❤️ by Dev.4ino`. Stock Pixel `vendor`, `boot`, `dtbo`, `init_boot`
and modem firmware are not included and remain subject to Google's terms.
`images/vendor_boot.img` is derived from stock Pixel Android 17
`DP11.260918.006` `vendor_boot` (Google's terms apply) with only EROFS fstab
alternatives added to the first-stage fstab files; kernel, DTB, bootconfig and
all other ramdisk entries are unchanged, and it contains no keys or debug
hooks.

## No warranty; risk of device damage

THE SOFTWARE AND IMAGES ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, TITLE AND
NON-INFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR CONTRIBUTORS BE LIABLE FOR
ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT
OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE
USE OR OTHER DEALINGS IN THE SOFTWARE.

Flashing custom firmware requires an **unlocked bootloader** and will **wipe
all user data**. It voids warranties and may trip device-integrity/attestation
checks (banking, payments, some games and streaming apps may refuse to run).
There is a risk of bricking or losing data if you flash the wrong image or
lock the bootloader. You proceed entirely at your own risk.

- Never re-lock the bootloader while running this port.
- Never flash a stock verified `vbmeta` over this port.
- Keep the device's stock Pixel Android 17 (`DP11.260918.006`) vendor and
  firmware as described in `README.md`.
- Banking/DRM/Play Integrity attestation is not guaranteed.

## No support or OTA

This release has no over-the-air update mechanism. Updates are full image
flashes. Recovery from this port requires flashing a stock Pixel 7a factory
image and wiping data.
