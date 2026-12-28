# HazeOS (ColorOS 17 for Pixel 7a `lynx`) — community port

An **unofficial community port** of ColorOS 17 from the OnePlus 13
(`CPH2653_17.0.2.300(EX01)`, GLO) to the Google Pixel 7a (`lynx`), running on
top of the retained stock Pixel Android 17 (`DP11.260918.006`) vendor,
firmware and kernel. The port is branded **HazeOS** in Settings/About device
and uses an offline **HazeOS Updater**.

This is a community project. It is not affiliated with, endorsed by, or
supported by Google, OPPO, OnePlus, or any carrier. See `NOTICE.md`.

## What you need

- Google Pixel 7a (`lynx`) with an **unlocked bootloader**.
- Stock Pixel Android 17 `DP11.260918.006` firmware as the **recommended
  base** (vendor, boot, dtbo, init_boot and modem are **not** replaced by
  this package; `vendor_boot` is replaced with the DP11 vendor_boot plus ONLY
  the EROFS fstab alternatives needed to mount the ColorOS system partitions).
  If your phone is on a different Pixel 7a firmware and you run into boot or
  hardware problems, flash the complete stock `DP11.260918.006` factory image
  first (using Google's `flash-all` without re-locking; Pixel 7a has no
  rollback protection), then flash this package. The flash scripts do not
  block on the vendor build fingerprint.
- A computer (Windows, Linux x86_64 or macOS), a USB data cable, and the
  release zip. **Android SDK Platform Tools 37.0.3** (`adb` + `fastboot` for
  Windows, Linux and macOS) are bundled inside the zip under
  `platform-tools/`; you do not need to install Platform Tools separately.
- **A full data wipe.** This package switches the system to ColorOS/HazeOS;
  existing stock (or older port) userdata is not compatible and must be
  wiped. A clean flash is also what activates the first-boot AOD/fingerprint
  defaults and lets Android parse the final overlay/updater versions.

> **Warning:** Flashing replaces the `system`, `system_ext`, `product`,
> `vendor_boot`, `vbmeta` and userdata (wipe) partitions. Back up anything important first.
> The bootloader must remain **unlocked** — do **not** re-lock it and do
> **not** flash a stock `vbmeta` over this port.

## Included images

| File | Partition | Notes |
| --- | --- | --- |
| `images/system.img` | `system` (dynamic) | ColorOS 17 system with Pixel hardware support, v4 AOD seeder + Audiox boot fix, pre-split HDR brightness, app-freezer fix (AOSP cached-app freezer enabled) |
| `images/system_ext.img` | `system_ext` (dynamic) | ColorOS system extensions and Oplus framework (telemetry/AI/log-collector packages removed) |
| `images/product.img` | `product` (dynamic) | ColorOS product apps, Pixel Camera, static wallpapers, ColorfulEngine effect-wallpaper service, setup wizard, HazeOS overlay 1.4 (telemetry/cloud/accessory packages and two crashing helper apps removed) |
| `images/vendor_boot.img` | `vendor_boot` | Stock DP11 `vendor_boot` with only EROFS fstab alternatives added (kernel/DTB/bootconfig unchanged; no keys or debug hooks) |
| `images/vbmeta.img` | `vbmeta` | AVB-disabled root vbmeta for this port |

All images use AVB hash footers with `NONE` algorithm (verity/verification
disabled via the included `vbmeta.img`), matching the requirement for an
unlocked Pixel 7a. `SHA256SUMS` contains the SHA-256 of every shipped file.

**Why `vendor_boot` is flashed:** the ColorOS `system`, `system_ext` and
`product` images are **EROFS**, while the stock Pixel DP11 first-stage fstab
inside `vendor_boot` lists only `ext4` for those partitions. Without the
EROFS fstab lines, first-stage init cannot mount them and the phone falls back
to the bootloader. The shipped `vendor_boot.img` is stock
`DP11.260918.006` with only three `erofs` alternative lines added to each of
`first_stage_ramdisk/system/etc/fstab.gs201` and `fstab.gs201-fips`; the
kernel, DTB, bootconfig and all other ramdisk entries are untouched, and it
contains no keys or debug/early-ADB hooks.

**Not shipped / not replaced:** `vendor`, `vendor_dlkm`, `system_dlkm`,
`boot`, `init_boot`, `dtbo`, `modem`. Those stay stock Pixel
`DP11.260918.006`.

**Custom kernels / custom recoveries / patched `init_boot` later:**
- **Root / patched `init_boot` (KernelSU, KernelSU Next, Magisk):** patch
  `init_boot.img` from the installed stock `DP11.260918.006` firmware with the
  root manager and flash `init_boot`. It does not touch `vendor_boot`, so
  HazeOS's EROFS fstab stays intact and HazeOS keeps booting.
- **Custom kernel** (for example a KernelSU Next GKI `boot.img` or blu_spark
  `boot.img`/AnyKernel3 zip): kernels live in `boot` on Pixel 7a; flashing
  `boot` does not touch `vendor_boot`, so HazeOS keeps booting as long as the
  kernel matches the Android 17 / DP11 vendor modules and KMI
  (`android14-6.1`, kernel 6.1.x). Do not flash a boot image built for an
  older security patch.
- **Custom recovery:** on Tensor Pixels recovery lives in `vendor_boot`
  (Lineage Recovery ships as `vendor_boot.img`; OrangeFox by leegarchat
  installs into `vendor_boot` on both slots). OrangeFox's AIO installer
  repacks the phone's existing `vendor_boot` and replaces only the recovery
  fragment, so installing it **on top of HazeOS's `vendor_boot`** should keep
  the EROFS fstab lines and let both OrangeFox and HazeOS boot; keep
  `images/vendor_boot.img` backed up and re-flash it if OrangeFox was installed
  over a stock/other `vendor_boot` or booting HazeOS stops. Flashing a raw
  recovery `vendor_boot.img` overwrites the EROFS fstab lines — re-flash
  `images/vendor_boot.img` (or re-apply the three EROFS fstab alternatives to
  that `vendor_boot`) before booting HazeOS again.
- Flashing a stock factory image overwrites `vendor_boot` and `vbmeta`, so
  re-flash both from this package when returning to HazeOS.

### Final image checksums (2026-12-28)

| File | Size (bytes) | SHA-256 |
| --- | --- | --- |
| `system.img` | 818,155,520 | `e8d3941bdf78a18025648e98002cb04ff3faefbbbf0924ffb9bce3de4c2fc3e6` |
| `system_ext.img` | 932,585,472 | `b1d3921bad8149c155fb43745445d8e0299e1c9479daefdeadda7ebcf077080b` |
| `product.img` | 5,056,942,080 | `059540db174b983af06ed0a152c5cf21a9c18c0ca3e189ebb3305b1a9beb1978` |
| `vendor_boot.img` | 67,108,864 | `d2c562ff3cc58af9c98f680a448697ee236b46064da62d9678ab6f6c5588b3e5` |
| `vbmeta.img` | 12,288 | `79ab56bfec08d259deafb3741e5ff3eddf6d43c9bb4037ed40de055d0d48df56` |

## What is in this release

- ColorOS 17 UI, launcher, settings, notification/status bar, static
  wallpapers and stock ColorOS apps from the OnePlus 13 GLO donor.
- Pixel 7a hardware enablement: cellular (LTE/VoLTE calls, SMS, mobile data),
  Wi-Fi, Bluetooth, audio, display/touch, sensors and charging.
- **Stock Google-signed Pixel Camera** (`GoogleCamera.apk` 9.8.102 and
  `PixelCameraServices.apk`) with its permissions, VINTF declarations and
  SELinux policy. The app is Play Store-updatable. The donor `OplusCamera`
  was removed. `PersistentBackgroundCameraServices.apk` is intentionally
  **not** included: it is signed with Google's platform key and requests
  `sharedUserId="android.uid.system"`, which causes a package-signature
  mismatch/boot loop on a non-Google-signed framework; the core Pixel Camera
  and its services work without it.
- **ColorOS native on-screen fingerprint UI** with a small framework bridge
  for the Pixel Goodix UDFPS HAL (native press/ripple animation, native
  settings and enrollment UI, lockscreen/AOD overlay).
- **AOD, Full-screen AOD and fingerprint defaults that survive data wipe
  (seeder v4):** `ColorOSPortDefaults.ensureSeeded()` in patched
  `oplus-services.jar` (called early from `system_server` through
  `OplusBatteryServiceFeature`) seeds the full-screen AOD profile and marks
  data with `coloros_port_defaults_v4=1`:
  - Fresh data (no marker) force-seeds full-screen AOD: AOD on
    (`Setting_AodSwitchEnable=1`, `Setting_AodEnable=1`,
    `Setting_AodEnableImmediate=1`), full-screen style
    (`Setting_AodState=2`, `Setting_Aod_ShowWallpaper=1`,
    `Setting_AodEnableClockOnly=0`, `panoramic_aod_enable=1`,
    `oplus_keyguard_panoramic_aod_support=1`,
    `oplus_keyguard_panoramic_aod_all_day_support=1`), energy-saving off,
    reset flag set, screen-off fingerprint enabled
    (`show_fingerprint_when_screen_off=1`,
    `oplus_customize_fingerprint_unlock_switch=1`), double-touch keys
    enabled, plus global `pixeludfps_aod_prewake_mode=1`,
    `double_tap_to_wake=1`, `ambient_touch_to_wake=1` and system
    `double_wake_status=1`.
  - Data previously seeded by v1/v3 (classic AOD) migrates once back to the
    full-screen defaults. Data already seeded by v2 keeps its existing keys
    and only fills absent keys, preserving user/runtime choices.
  - **Full-screen AOD is the default** (not classic AOD): the Always-On
    Display page shows the master switch **On** and **Full-screen AOD**
    selected with **Partial screen** available as an option. Full-screen AOD
    is wallpaper-backed, supports fingerprint while the glyph is visible and
    after fade, and screen-off fingerprint / raise-to-wake remain intact.
    A small helper (`org.lynxport.panoramicall`) asks SystemUI's
    `KeyguardStyleService` to enable panoramic AOD support at boot.
  - On-device final-build checks: after simulating fresh data (clearing v4 /
    Audiox markers and all seeded keys, re-enabling the Audiox receiver,
    rebooting) the v4 seeder wrote `Setting_AodSwitchEnable=1`,
    `Setting_AodState=2`, `Setting_Aod_ShowWallpaper=1`,
    `panoramic_aod_enable=1` and the screen-off fingerprint keys
    automatically; the Settings page showed **On / Full-screen AOD**; the
    switch stayed on; and power-key doze logged `aodStyle=全景沉浸`,
    `Panoramic-Aod-Show`, `aodEnable=true`, `isPanoramicAod=true`.
- **AudioEffectCenter boot retry fix:** the donor AudioEffectCenter app
  retried a missing ColorOS Audiox effect UUID from the Pixel audio HAL
  every ~3 s after boot forever (battery/CPU churn and log spam). Seeder v4
  disables only `com.oplus.audio.effectcenter/.BootCompletedReceiver` once
  per data partition (`coloros_port_audiox_boot_disabled_v1=1`) using
  `PackageManager.setComponentEnabledSetting(..., DONT_KILL_APP)`; if
  PackageManager is not ready yet the hook retries on later calls. The boot
  loop is gone (final fresh-seed check: receiver disabled, no Audiox boot
  logs, no running `AudioxService` during idle). **Caveat:** opening the
  Sound effect settings page binds `AudioxService` on demand and restarts
  the 3 s missing-effect retry until force-stopped or rebooted; the page
  itself is functional (OReality/Smart/Immersive/Fidelity/Equalizer).
- **True HDR panel brightness (whole-panel boost, pre-split build):**
  `oplus.software.display.hdr_enhance_brightness_support` is enabled and
  14 HDR photo/video apps are registered in ColorOS'
  `display_brightness_app_list.xml` with factor 2.0. `OplusFeatureHDR
  EnhanceBrightness` in `oplus-services.jar` is patched to detect playing
  HDR layers from SurfaceFlinger (`PixelHdrState` / `numHdrLayers`) because
  the OnePlus HDR HAL is absent on Pixel, and `applyHdrEnhance()` forces the
  HDR nit target to the panel maximum (`mMaxNit`, 800; target `10239` in
  logs). This is the reverted **pre-split** implementation: during HDR
  playback the whole panel brightens cleanly to full HBM without the visual
  glitches of the experimental SDR/HDR split-nit path. The split
  `setSdrNit` / `0x9c40` fast-ramp patch is **not** shipped.
  `OplusFeatureHDREnhanceBrightness.smali` and
  `OplusBrightnessPostProcessingManager.smali` match the verified pre-split
  reference smali exactly (the original `getSdrNit` call in the manager is a
  pre-existing donor call, not a split patch).
- **HazeOS branding and About device customization (static Settings RRO
  `com.hazeos.settings.overlay` `1.4`, versionCode `17000005`):**
  - OS name shown as **HazeOS** (`device_brand_version_name`, About device
    version label, contributor/planet strings).
  - About device hero card uses a rounded sunset/sunrise background with
    28 dp rounded corners (including during hero video playback; the
    `TextureView` is clipped by `COUICardView`) and a rounded dark root
    background.
  - Official ColorOS/OPPO Sans wordmark: **non-bold, bright pure-white
    `HazeOS`** (`OPSans-En-Regular.ttf`, family "O Sans"; `brand_logo` 672x180,
    no red/accent letters), matching the requested clean white look.
  - Credit line `Made with ❤️ by Dev.4ino` on its own line between the
    version number (`17.0.2`) and `Version up to date`.
  - Settings About device reports battery **`4385 mAh (TYP)`** (was donor
    `6000 mAh (TYP)`) and processor **`Google Tensor G2`** (was
    `Octa-core`) in `power_profile.xml`, `build.prop` and product config.
  - Hero video `ColorOS1506.mp4` generated from the new art (H.264 yuv420p,
    1080x934, 1.0 s, no audio).
  - Note: when flashing the new `product` image over retained data without
    wiping, Android's cached package metadata can keep showing the previous
    overlay version string (`1.2`) even though the new APK and all-white
    wordmark are active; a clean flash/wipe parses and registers `1.4`
    normally. A full clean-data flash with `vendor_boot.img` + `vbmeta.img` +
    the final images (plus `erase userdata` + `erase metadata`) was verified
    to boot to Android setup on Pixel 7a in ~50 s and stay up; post-setup
    ADB checks still require approving USB debugging on screen because the
    wipe clears host authorization on this secure build.
- **Offline HazeOS Updater:** the ColorOS OTA client and its update services
  are replaced by a small offline stub (`com.oplus.ota`, label
  `HazeOS Updater`, version `1.0-hazeos`, versionCode `17000005`) that
  performs no network update checks or installs; donor `UpgradeGuide`,
  `RomUpdate`, `Cota`, `cotad` and `cotad.rc` were removed.
- **Live-wallpaper picker removed, ColorfulEngine kept:** the standalone live
  wallpaper picker (`com.android.wallpaper.livepicker`), its overlay,
  `android.software.live_wallpaper.xml` and the donor's bundled live/video
  wallpaper media were deleted from the image, and a minimal configuration
  provider turns off the live/video wallpaper options in the remaining
  `com.oplus.wallpapers` app. The donor's `com.heytap.colorfulengine`
  service (ColorfulEngine) is still included because ColorOS effect
  wallpapers use it: an effect wallpaper that is already applied (for
  example PatternGlass - the test phone kept it across refresh flashes) can
  still run. In live testing the running engine was light (1.33 s CPU over
  25 minutes of foreground-service time, no CPU ticks while the launcher was
  focused during video playback, estimated drain below 1.3 mAh), though that
  was a single real-world window, not a controlled benchmark.
- **Battery/lag fixes:**
  - **App freezer fixed (ColorOS virtual freeze disabled):** `oplus-services.jar`
    (`CachedAppOptimizerExtImpl.checkFreezeProc`) used to set a ColorOS
    `virtualFreeze` flag and return `false` for normal cached apps. AOSP
    `CachedAppOptimizer` aborts freezing when that check fails, so Android's
    real cgroup freezer never froze cached apps (0 of 74-75 app cgroups on the
    previous build, even in Doze; shell `cmd activity freeze` printed
    "Freezing process ..." while `cgroup.freeze` stayed `0`). The method is
    patched to return `true`, so the normal AOSP freezer-binder/cgroup path
    works again: cached background apps freeze in Doze and unfreeze on wake.
  - **Telemetry/cloud/AI bloat removed from the images:** removed from
    `product`: HeyTap `MCS` (`com.heytap.mcs`), `MSPService`
    (`com.heytap.htms`), `CloudService` (`com.heytap.cloud`),
    `AccessoryFramework` (`com.heytap.accessory`), `MyDevices`
    (`com.heytap.mydevices`), `StdSP` (`com.oplus.stdsp`), Oplus `DRS`
    (`com.oplus.framework.network.drs`), `DCS` (`com.oplus.statistics.rom`),
    `dmp` (`com.oplus.dmp`), `Metis` (`com.oplus.metis`), `AIUnit`
    (`com.oplus.aiunit`) and `UMS` (`com.oplus.pantanal.ums`); removed from
    `system_ext`: `Olc` (`com.oplus.olc`), `DeepThinker`
    (`com.oplus.deepthinker`) and `StdID` (`com.oplus.stdid`). These were
    telemetry, analytics, cloud-sync, push and AI background services that
    kept processes/wakeups alive in Doze; `UMS`, `AIUnit`, `Olc`, `StdID` and
    `HTMS` are protected against `pm disable-user` on stock ColorOS, so they
    could only be removed from the images.
  - `oplus-services.jar`: `OplusBatteryServiceFeature` no longer retries the
    absent OnePlus charger HAL (`vendor.oplus.hardware.charger.ICharger`) on
    every battery getter; the boot-time connection attempt is made once and
    repeated binder/SELinux lookup storms are gone. It also hosts the v4 AOD
    seeder hooks and the Audiox boot-receiver disable.
  - AudioEffectCenter boot retry loop disabled (see above).
  - `oplus-telephony-common-ext.jar`: `OplusLowLatencyService` no longer
    re-posts its screen-change message every second when no ColorOS telephony
    controller exists on the Pixel telephony stack.
  - `system_ext`: removed Qualcomm `WorkloadClassifier`
    (`com.qualcomm.qti.workloadclassifier`, its native model library and
    fs_config/file_contexts entries). It crash-looped three times per boot
    with `UnsatisfiedLinkError` for the absent Qualcomm perf HAL, adding
    process churn, log spam and battery drain.
  - Smoothness spot checks (previous build, see `CHANGELOG.md` for full
    numbers): `dumpsys gfxinfo` after a scripted launcher swipe / app
    open-close / Settings-scroll sequence — launcher 444 frames, 3 janky
    (0.68%), 99th percentile 17 ms; SystemUI 52 frames, 0% janky, 99th
    percentile 9 ms. Idle on Launcher after settling: load 0.63, 781/800
    CPU idle, 0 wake locks, 0 Audiox log lines in 60 s, empty Android crash
    buffer. Full-screen-AOD doze idle: load 0.45, 779/800 CPU idle, 0
    Audiox lines in 60 s, no crashes.
  - Unplugged screen-off drain (test Pixel 7a, aged battery ~89% health /
    3,962 mAh effective vs 4,385 mAh design, 520 cycles): before the freezer
    fix the phone drew ~100 mA average in Doze (~2.5%/h; charge counter
    -32 mAh in 19.2 min). With the freezer fix (system build with the
    patched `oplus-services.jar` and runtime-disabled telemetry packages;
    42-44 of 72-75 app cgroups frozen in Doze) the charge counter went
    1,852,000 -> 1,844,000 uAh over 16.2 min (21:42:38 -> 21:58:49), i.e.
    -8 mAh, ~30 mA average, about 0.75%/h on the aged cell (charge-counter
    granularity of 4 mAh gives a roughly 0.4-1.1%/h band), battery level
    unchanged at 56%. This is a short single unplugged window, not a
    multi-hour benchmark; drain during screen-on use depends on the apps
    used and the aged battery.
- **First-boot setup wizard:** Codec2 (`debug.stagefright.ccodec=4`) is
  enabled so media/codec enumeration works on the stock Pixel vendor; the
  ColorOS setup wizard (`com.coloros.bootreg`) guide videos use H.264/AAC,
  which the available hardware/software decoders support. A full
  fresh-data setup run completes to the launcher without crashes.
- Public-release cleanup: the private bring-up ADB binary/library/init
  include and its SELinux labels were removed from `system`; no development
  keys or test helper APKs are shipped; images keep `ro.debuggable=0` and
  `ro.adb.secure=1`.

## Flashing

### Automatic (recommended)

- **Windows:** extract the complete zip, then double-click
  `flash-windows.bat` in this folder. It uses the bundled
  `platform-tools\windows\adb.exe` and `fastboot.exe` (no PATH or separate
  Platform Tools install needed) and keeps the window open on errors/success.
- **Linux (x86_64):** from a terminal in the extracted folder, run
  `bash flash-linux.sh`. It uses the bundled `platform-tools/linux/`.
- **macOS (Intel or Apple silicon):** from a terminal in the extracted
  folder, run `bash flash-macos.sh`. It uses the bundled
  `platform-tools/darwin/` and clears macOS quarantine on those tools if
  needed.

Before the `Continue` prompt, every script prints the same instructions:
back up your data, power the phone off, hold **Power + Volume Down** until the
bootloader screen appears, and connect the USB cable. Keep the phone on that
screen and answer `Y`. If USB debugging is already authorized, the script can
reboot the connected phone to the bootloader for you instead.

The scripts verify that `images/` and the bundled tools are complete, reboot a
connected phone to the bootloader (or wait for you to boot it manually),
confirm the device is `lynx` with an unlocked bootloader, flash
`vendor_boot` and `vbmeta` in the bootloader, switch to fastbootd, flash
`system`, `system_ext` and `product`, wipe data/metadata, and reboot.

### Manual

From a terminal in this folder, with the phone connected and USB debugging
enabled (or after manually booting to the bootloader with **Power + Volume
Down**):

```sh
adb reboot bootloader
fastboot getvar product          # must print: product: lynx
fastboot getvar unlocked         # must print: unlocked: yes
fastboot flash vendor_boot images/vendor_boot.img
fastboot flash vbmeta images/vbmeta.img
fastboot reboot fastboot         # enters fastbootd
fastboot getvar is-userspace     # must print: is-userspace: yes
fastboot flash system images/system.img
fastboot flash system_ext images/system_ext.img
fastboot flash product images/product.img
fastboot erase userdata          # full data wipe (required)
fastboot erase metadata
fastboot reboot
```

If you are coming from another firmware and hit problems, flash the complete
stock Pixel Android 17 `DP11.260918.006` factory image (using Google's
`flash-all` without re-locking), boot it once if needed, then follow the
steps above. You can also try flashing directly over another Pixel 7a
firmware since this package does not replace vendor/boot, but matching the
documented DP11 base is the supported configuration. Never flash a stock
`vbmeta` as part of installing this port, and always flash the included
`vendor_boot.img` (a stock DP11 `vendor_boot` cannot mount EROFS partitions).

## First boot

- The first boot after flashing/wipe can take several minutes; the setup
  wizard (`com.coloros.bootreg`) runs on fresh data. Required AOD,
  Full-screen AOD, screen-off fingerprint, raise-to-wake and Audiox
  boot-receiver defaults are seeded automatically once per fresh data, so
  they survive the wipe without manual toggling.
- After the wipe, Android's USB-debugging authorization is cleared; connect
  ADB after setup and tap **Allow USB debugging** if you want ADB access
  (the images are secure builds with `ro.adb.secure=1`).
- Do not re-lock the bootloader and do not flash stock `vbmeta`; either will
  make the device refuse to boot this port.
- To go back to stock, flash the stock Pixel factory image and wipe data.

## Known limitations

- **Live wallpapers are disabled in the picker, not fully stripped.** The
  standalone live wallpaper picker, its feature permission and bundled
  live/video media were removed, and the Wallpapers app's live/video options
  are turned off by configuration. The ColorfulEngine service remains for
  ColorOS effect wallpapers (such as PatternGlass), so a previously applied
  or otherwise triggered effect wallpaper can still run; it is not part of
  the battery-tuning target and was not benchmarked under controlled
  conditions.
- **Removed cloud/telemetry/AI extras:** HeyTap cloud backup/push (MCS, HTMS,
  CloudService, MyDevices, AccessoryFramework), Oplus network diagnostics /
  statistics (DRS, DCS) and Oplus AI/analytics/log services (UMS, DeepThinker,
  Metis, AIUnit, Olc, StdID, StdSP, dmp) are not included. HeyTap account/cloud
  features, "My Devices", Oplus AI suggestions and Oplus accessory pop-ups are
  therefore unavailable; Google services/Play Store, Pixel Camera, telephony
  and the core ColorOS UI are unaffected. Harmless log lines such as
  `Failed to find provider info for com.oplus.framework.network.drs.track` can
  appear when donor apps still query the removed DRS provider.
- **AOD:** **Full-screen AOD** (ColorOS panoramic/immersive AOD) is the
  seeded default; Partial screen (classic) remains selectable. Screen-off
  fingerprint works (verify with your own finger on the physical sensor;
  remote testing can only confirm settings, logs and the UDFPS bridge).
  ColorOS may reduce/turn off full-screen AOD after long display time to
  save battery, and hides AOD below 10% battery when unplugged; some AOD
  clock/wallpaper variants tied to OnePlus hardware may look slightly
  different on the Pixel panel.
- **AudioEffectCenter on-demand binding:** opening Settings -> Sound &
  vibration -> Sound effect starts the donor Audiox service, which retries
  a missing vendor effect UUID every ~3 s until the app is force-stopped or
  the phone is rebooted. This no longer happens at boot. The effect page is
  usable (built-in profiles/equalizer UI) but vendor OReality effects are
  not available on the Pixel HAL.
- **Incoming-call live check:** outgoing LTE/VoLTE calls (earpiece and
  loudspeaker routes, hardware volume steps) were verified on the final
  build, and the incoming-call bridge (`LynxIncomingCallBridge`) was
  verified earlier on the CN `fix6` line. A live incoming call on this final
  GLO build still needs a second phone/caller for physical confirmation;
  no remote ADB command can originate a real incoming cellular call.
- **HDR brightness:** the whole panel boosts during HDR playback (pre-split
  behavior). That is intentional (verified clean full-HBM brightness); SDR UI
  brightness is not held separate while HDR is active.
- **Lockscreen emergency label:** on a single-SIM device the disabled
  emergency-call button may read "No network coverage" even while the phone
  is registered on LTE/VoLTE; this is cosmetic.
- **Missing OnePlus hardware HALs:** logs may contain harmless denials for
  OnePlus-specific hardware (for example Oplus performance/charger/gnss
  extensions) that do not exist on a Pixel. The donor `minidumpreader`
  crash-dump helper logs a crash after the vendor `gpuflag` service exits at
  boot; this is known donor behavior, not an app crash loop.
- **Reset Protection / FRP / Google account:** normal Google sign-in and
  Play Store updates of Pixel Camera are supported; switching back to stock
  requires a stock factory image flash.
- **No OTA updates.** The ColorOS updater is replaced by an offline
  `HazeOS Updater` stub that checks nothing and installs nothing; updates
  to this port are full image flashes.
- **Overlay version string on dirty flash:** flashing over retained data
  without wiping may keep showing the previous cached overlay version
  (`1.2`) in `dumpsys package` / Settings even though the new all-white
  wordmark and resources are live; wipe data as instructed to register
  overlay `1.4`.
- This is a port, not a certified build: some ColorOS features tied to
  OnePlus hardware (for example certain camera modes, alert slider, panel
  features, ColorOS-specific quick settings) are unavailable.

## Checksums

Verify files before flashing:

```sh
sha256sum -c SHA256SUMS        # Linux
certutil -hashfile images\system.img SHA256   # Windows, per file
```

## Credits and legal

Built from the OnePlus 13 GLO ColorOS 17 donor, stock Pixel Android 17
vendor/hardware support, and Google-signed Pixel Camera components. HazeOS
branding/About customization and credit `Made with ❤️ by Dev.4ino`. See
`NOTICE.md` for licensing, proprietary-software and no-warranty terms.
