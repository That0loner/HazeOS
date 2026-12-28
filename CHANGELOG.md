# Changelog — HazeOS (ColorOS 17 for Pixel 7a `lynx`)

## Remove two crashing helper packages (2026-12-28, release refresh 3)

### Root causes found during live use
- **`com.oplus.aimemory` (`my_stock/app/AIMemory`, v17.3.304)** crashed three
  times after refresh 2 removed `com.oplus.pantanal.ums` (UMS):
  `TaxiRegistSettingsObserver` inside `AiMemoryApp.onCreate` threw
  `SecurityException: Failed to find provider com.oplus.pantanal.ums.statictis
  for user 0` while registering a content observer, and the app was restarted
  as a foreground service each time (importance 125). This was a regression
  from the UMS removal in refresh 2.
- **`com.android.providers.partnerbookmarks` (`my_stock/app/ChromePartnerProvider`)**
  crashed on every Chrome launch with a `NullPointerException` in
  `PartnerBookmarksProvider.onCreate` (`OplusOperatorManager.getConfigMap()`
  called on a null object). The crash buffer/logcat recorded bursts of 38
  crashes in ~55 s at 23:34:51 and 6 at 23:55:16, spawning a fresh crashing
  provider process roughly once per second. This was a pre-existing port
  issue, not caused by refresh 2.

### Changes
- `/mnt/work/rom/haze-product-excludes.json` now also excludes
  `my_stock/app/AIMemory` and `my_stock/app/ChromePartnerProvider` (17 excluded
  paths; product file count 8,459 -> 8,436). Both packages were first disabled
  at runtime with `pm disable-user` on the test phone and normal operation
  continued.
- `images/product.img`: 5,056,942,080 bytes, sha256
  `059540db174b983af06ed0a152c5cf21a9c18c0ca3e189ebb3305b1a9beb1978` (raw
  5,056,872,448 bytes sha256
  `4b46dfeef65e38a0b76f850625b775a16c5515c632d5c1ac5724e0651ccc68db`, 8,436
  files, fsck full decode passed, AVB `NONE` footer verified).
- `images/system.img`, `images/system_ext.img`, `images/vendor_boot.img` and
  `images/vbmeta.img` are unchanged from refresh 2.
- Total userspace bytes 6,807,683,072 against budget 7,609,061,376 (801,378,304
  free, 734,269,440 above the 64 MiB minimum reserve).
- Timestamps preserve the release build epoch `1798357022`, so APK mtimes of
  kept packages are unchanged.

### Verified
- On the VM, `fsck.erofs` full decode passed, the AVB `NONE` footer verified,
  and `dump.erofs` confirmed that both removed directories are absent while
  ColorfulEngine, Wallpapers, OppoLauncher, PhoneManager, SystemUI,
  GoogleCamera and KeKeThemeSpace are still present.
- Release refresh 2 live-use findings (test phone, 1h52m on battery, 1,080 mAh
  discharged): screen-on was 1h19m and 988 mAh (~748 mA average). Top consumers
  were Facebook (134 mAh, including video/audio), Android system (80 mAh),
  Instagram (26 mAh), SystemUI (14.5 mAh), YouTube (10.4 mAh), Launcher
  (8.9 mAh) and WhatsApp (8.3 mAh). The live-wallpaper engine
  (`com.heytap.colorfulengine`) used only 1.33 s of CPU over 25 minutes of
  foreground-service time (estimated drain below 1.3 mAh) and showed no CPU
  ticks while the launcher was focused during playback, so it was not the
  active drain source then. Battery temperature reached 40-41 C during heavy
  video use, the Chrome crash loop and charging (plugged in at 23:59); the
  wallpaper-picker session itself lasted about 65 s. This was a single
  real-world use window, not a controlled benchmark.
- Flashed on the test Pixel 7a on 2026-12-28 (dirty fastbootd flash of
  `product` only, user data kept). Post-flash checks: `pm path` for
  `com.oplus.aimemory` and `com.android.providers.partnerbookmarks` is empty,
  the 15 packages removed in refresh 2 are still absent, core/OEM/Google apps
  are present (Camera 9.8.102.738511538.14), AOD settings are unchanged
  (`Setting_AodState=2`), the screen-off gesture service is running,
  LTE/VoLTE (slot 1) is IN_SERVICE, Wi-Fi is connected, the PatternGlass live
  wallpaper is still set, and the freezer is active while dozing. After boot
  the crash buffer contains no app crashes (only the known boot-only `init`
  SIGABRT + `minidumpreader` SIGSEGV seen on every boot); there are zero
  AIMemory or partner-bookmarks crashes.
- Live-use drain check on the refreshed build: after an overnight full charge,
  a ~1 h session with the screen on 58 of 62 minutes (Facebook foreground for
  53 minutes, including ~45 minutes of video playback) used 580 mAh on the
  charge counter = 557 mA average, 14.1%/h of the learned 3,962 mAh capacity,
  and battery temperature rose from 27.5 C to 41.0 C while on battery. This is
  sustained screen/video load on the aged test battery, not background drain;
  a quiet unplugged screen-off standby measurement on this refreshed image is
  still to be recorded (the earlier pre-refresh build measured ~30 mA / about
  0.75%/h in a 16-minute Doze window, see above).
- Documentation correction: README previously said live wallpapers were
  removed and "only static wallpapers are available". The separate
  live-wallpaper picker, its overlay/feature permission and bundled live
  media are removed and the Wallpapers app's live/video options are
  configured off, but `com.heytap.colorfulengine` (ColorfulEngine, which
  provides effect wallpapers such as PatternGlass) is still shipped and was
  active on the test phone. README now describes this accurately. No image
  changed for this correction.

## App-freezer fix + background bloat removal (2026-12-27, release refresh 2)

### Root causes
- **ColorOS "virtual freeze" disabled the AOSP app freezer.** In the previous
  `oplus-services.jar`, `CachedAppOptimizerExtImpl.checkFreezeProc(ProcessRecord)`
  set ColorOS `pendingFreeze`/`virtualFreeze` flags and returned `false` for
  normal cached apps. AOSP `CachedAppOptimizer.freezeAppAsyncInternalLSP()`
  returns immediately when that check fails (both the pending and normal freeze
  paths), so the kernel cgroup freezer never froze cached apps. On the previous
  build, Doze showed **0 frozen app cgroups out of 74-75**, and even
  `cmd activity freeze <pkg>` printed "Freezing process ... sticky=false" while
  `cgroup.freeze` stayed `0`. Background apps (social apps, Oplus daemons, etc.)
  kept running in Doze, causing CPU/wakelock drain and lag.
- **Telemetry/cloud/AI background services:** HeyTap MCS/HTMS/CloudService/
  MyDevices/AccessoryFramework and Oplus DRS, DCS, dmp, Metis, AIUnit, StdSP,
  UMS (pantanal), Olc, StdID and DeepThinker kept processes/wakeups alive in
  Doze. `UMS`, `AIUnit`, `Olc`, `StdID` and `HTMS` are protected by
  `OplusForbidHideOrDisableManager` (`Cannot disable protect app ...`) and
  could not be disabled with `pm disable-user`.
- Meta apps (Instagram/Facebook/Messenger) were also repeatedly killed and
  push-restarted; the test phone battery is aged (~89% health, 3,962 mAh
  effective vs 4,385 mAh design, 520 cycles) and the first day after setup ran
  Play Store update/dexopt bursts, which explains part of the perceived heat
  and drain.

### Changes
- `oplus-services.jar` (`system/framework/oplus-services.jar`) sha256
  `2f66e3548fc6b503480c2e41d7a9cbab74fbe41089c5fd4d60e35c7a4010912b` (was
  `edbc984a...d9d4`): patched
  `CachedAppOptimizerExtImpl.checkFreezeProc(Lcom/android/server/am/ProcessRecord;)Z`
  to a constant `return true` (`.registers 3` -> `const/4 v0, 0x1` -> `return v0`).
  `checkUnfreezeProc` already returned `true`. All other `oplus-services.jar`
  patches (v4 AOD seeder, Audiox, HDR pre-split, OplusBatteryServiceFeature,
  ...) are unchanged; classes.dex 12,357,356 bytes.
- `images/system.img`: 818,155,520 bytes, sha256
  `e8d3941bdf78a18025648e98002cb04ff3faefbbbf0924ffb9bce3de4c2fc3e6`
  (raw 818,085,888 bytes sha256
  `1be4d3ea25017c210c5887148ee87c4b4905c4d5d67bdbb4688c057a6155b0d0`,
  fsck full decode passed, AVB `NONE` footer verified).
- `images/product.img`: 5,135,835,136 bytes, sha256
  `a30d49ec453657924aea0954f8073ac6ef52ef4e34d17ff667ecc43e35a25663`
  (raw 5,135,765,504 bytes sha256
  `f9158bf4da0270be9ea704ba72ce783ca453696c7c474c5b9b9440a6dba78da6`,
  8,459 files, fsck full decode passed, AVB `NONE` footer verified). Excludes
  `my_stock/app/{CloudService,MCS,MSPService,StdSP}` and
  `my_stock/priv-app/{AccessoryFramework,AIUnit,DCS,dmp,DRS,Metis,MyDevices,UMS}`
  (in addition to the previous `del-app*` exclusions).
- `images/system_ext.img`: 932,585,472 bytes, sha256
  `b1d3921bad8149c155fb43745445d8e0299e1c9479daefdeadda7ebcf077080b`
  (raw 932,515,840 bytes sha256
  `ffc3ba99b6ab1a36c5eb90952458846545b8cf3aba44a553f8e50e135ea3037d`,
  fsck full decode passed, AVB `NONE` footer verified). Excludes `app/Olc`,
  `priv-app/DeepThinker` and `priv-app/StdID`.
- `images/vendor_boot.img` and `images/vbmeta.img` unchanged.
- Total userspace bytes 6,886,576,128 against budget 7,609,061,376
  (722,485,248 free, 655,376,384 above the 64 MiB minimum reserve).
- Timestamps preserve the release build epoch `1798357022`, so APK mtimes of
  kept packages are unchanged.

### Verified on the test Pixel 7a
- All three images: `fsck.erofs` full decode passed; `avbtool verify_image`
  verified the AVB `NONE` footer and image hash.
- Dirty flash of the new `product` + `system_ext` (no wipe, data kept) over
  the freezer-fixed `system` build via fastbootd completed OK, and the phone
  booted to Android userspace on the first attempt (~58 s uptime at
  `sys.boot_completed=1`).
- App freezer (verified on the freezer-fixed `system` build, before the
  `product`/`system_ext` refresh): in Doze, `dumpsys activity processes` and
  the kernel cgroup freezer showed **42-44 frozen app cgroups out of 72-75**
  (`isFrozen=true`, `virtualFreeze=0`); frozen apps unfroze on wake. Shell
  `cmd activity freeze` was no longer vetoed.
- Unplugged screen-off drain with the freezer fix (freezer-fixed `system`
  build with the 10 runtime-disabled telemetry packages; test phone aged
  battery ~89% health, 3,962 mAh effective): charge counter
  1,852,000 -> 1,844,000 uAh over 16.2 min (21:42:38 -> 21:58:49, Doze,
  42-44 frozen cgroups), i.e. -8 mAh, ~30 mA average, about 0.75%/h on the
  aged cell (charge-counter granularity 4 mAh gives a roughly 0.4-1.1%/h
  band); battery level unchanged at 56%. Before the fix the same phone drew
  ~100 mA average in Doze (~2.5%/h; -32 mAh in 19.2 min). This is a short
  single unplugged window, not a multi-hour benchmark.
- Re-check after the final `product`/`system_ext` refresh (removed packages
  absent, crash buffer, telephony/Wi-Fi/AOD defaults, freezer and a longer
  drain window on the final images) is scheduled while the test phone is in
  daily use; results will be appended here.

## Clean-flash boot fix (2026-12-27, release refresh)

- **Fixed: phone returned to the bootloader after flashing this package on a
  clean stock Pixel Android 17 `DP11.260918.006` install.** The `system`,
  `system_ext` and `product` images are **EROFS**, but the stock DP11
  `vendor_boot` first-stage fstab (`first_stage_ramdisk/system/etc/fstab.gs201`
  and `fstab.gs201-fips`) lists only `ext4` for those partitions. First-stage
  init therefore could not mount the ColorOS partitions and the phone fell
  back to the bootloader. Earlier on-device verification had run while a
  development `vendor_boot` with EROFS fstab alternatives was still flashed;
  the previous public package did not ship that `vendor_boot` and expected
  stock, so clean stock DP11 flashing failed.
- **Fix:** the package now ships `images/vendor_boot.img` (67,108,864 bytes,
  sha256 `d2c562ff3cc58af9c98f680a448697ee236b46064da62d9678ab6f6c5588b3e5`).
  It is stock DP11 `vendor_boot` (`67f3e8ff...a6b0b3`) with only three `erofs`
  alternative lines added to each of those two first-stage fstab files.
  Kernel, DTB, bootconfig and all other 528 ramdisk entries are unchanged;
  there are no ADB keys, early-ADB/debug files or init hooks (verified by
  rebuilding from the factory image and scanning the image).
- `flash-windows.bat`, `flash-linux.sh` and `flash-macos.sh` now verify and
  flash `images/vendor_boot.img` in the bootloader immediately before
  `images/vbmeta.img`. README, NOTICE and SHA256SUMS updated.
  `system`, `system_ext`, `product` and `vbmeta` images are unchanged.
- **Verified on the test Pixel 7a:** with `vendor_boot` + `vbmeta` + the final
  `system`/`system_ext`/`product` flashed from stock-restored DP11 and
  `erase userdata` + `erase metadata` run, the phone reached Android userspace
  in ~50 s on fresh data (`adb` showed `unauthorized`, expected for the secure
  build until on-screen USB-debugging authorization) and stayed up without
  returning to fastboot. The previous failure was reproduced with stock
  `vendor_boot` and resolved by the included `vendor_boot.img`.
- Custom kernels flashed to `boot` and patched `init_boot` (for example
  Magisk/KernelSU/KernelSU Next) do not touch `vendor_boot` and remain
  compatible. A custom recovery/kernel package that replaces `vendor_boot`
  overwrites the EROFS fstab lines; re-flash `images/vendor_boot.img` (or
  re-apply the same EROFS fstab alternatives to that `vendor_boot`) before
  booting HazeOS. OrangeFox's Tensor AIO installer replaces only the recovery
  fragment of the phone's existing `vendor_boot`, so installing it on top of
  HazeOS's `vendor_boot` preserves the EROFS fstab lines.

## Final public release (2026-12-27, final images)

### Highlights

- **Package renamed:** removed the internal donor build label from the
  package name, folder, zip, scripts and docs. The release is now distributed
  as `ColorOS17-Pixel7a-lynx.zip` (folder `ColorOS17-Pixel7a-lynx/`).
- **Pre-prompt bootloader instructions:** `flash-windows.bat`,
  `flash-linux.sh` and `flash-macos.sh` now print step-by-step instructions
  (back up, power off, hold Power + Volume Down, connect USB) before the
  `Continue` prompt, instead of only after it.
- **HazeOS wordmark finalized:** static Settings overlay `com.hazeos.settings.overlay`
  **1.4** (`versionCode 17000005`) with an official ColorOS/OPPO Sans
  **non-bold, pure-white `HazeOS`** wordmark (`OPSans-En-Regular.ttf`, family
  "O Sans"; `brand_logo.png` 672x180, 12,326 bytes, no red/accent letters).
  Rounded sunset hero card, hero video, credit line
  `Made with ❤️ by Dev.4ino` between `17.0.2` and `Version up to date`,
  battery `4385 mAh (TYP)` and processor `Google Tensor G2`.
- **Full-screen AOD is the default again (seeder v4):**
  `ColorOSPortDefaults.ensureSeeded()` in patched `oplus-services.jar` seeds
  the full-screen (panoramic) AOD profile and screen-off fingerprint defaults
  on fresh data (`coloros_port_defaults_v4=1`). Full-screen AOD is selected
  and the master switch is on; Partial screen remains selectable.
- **AudioEffectCenter boot retry fixed:** the ColorOS Audiox
  `BootCompletedReceiver` is disabled once per data partition
  (`coloros_port_audiox_boot_disabled_v1=1`), eliminating the persistent
  boot-time 3-second missing-effect retry loop and its battery/log churn.
  The service still binds on demand from Settings Sound effect.
- **HDR brightness uses the verified pre-split whole-panel build:**
  `OplusFeatureHDREnhanceBrightness` / `OplusBrightnessPostProcessingManager`
  in `oplus-services.jar` match the pre-split reference smali; HDR playback
  drives the panel to full HBM cleanly. The experimental SDR/HDR split-nit
  (`setSdrNit` / `0x9c40` fast-ramp) patch is not shipped.
- **Final verified images:**
  - `images/system.img` — 818,155,520 bytes, sha256
    `ab32f396a614743531784497ebbcb0aecaf16024cd3aa753c1f838d33f8076a8`
    (raw 818,085,888 bytes sha256
    `d1096d42b258e92b35709228ada0a248d42e2293e479058a8f67dfcbc397f3fc`,
    fsck full decode passed, AVB `NONE` footer verified).
  - `images/system_ext.img` — 948,928,512 bytes, sha256
    `7486d31ed2b41e2bba59e8bb3b01069f52db4f0075574adf57a44aeee9deb79f`
    (unchanged; raw 948,858,880 bytes sha256
    `cb5587a3f00a1511aadbe0eb4ec935916488b03b49223ad0da92b93b630ed255`).
  - `images/product.img` — 5,536,722,944 bytes, sha256
    `3ef7518f8959a8f6d065fdea07a137f5139d911c39f0a6a9080ab01a188a3162`
    (raw 5,536,653,312 bytes sha256
    `f87f76c10b1bd76517e7c5f72909bb81b175787a8f748a8780411a6c8090eb20`,
    8,525 files, fsck full decode passed, AVB `NONE` footer verified).
  - `images/vbmeta.img` — 12,288 bytes, sha256
    `79ab56bfec08d259deafb3741e5ff3eddf6d43c9bb4037ed40de055d0d48df56`
    (unchanged AVB-disabled root vbmeta).
  - Total userspace bytes 7,303,806,976 against budget 7,609,061,376
    (305,254,400 free, 238,145,536 above the 64 MiB minimum reserve).
- `oplus-services.jar` (`system/framework/oplus-services.jar`) sha256
  `edbc984a91a9d442b558610ebcfd4deafa572fc92186199b596fe45e5dadd9d4`
  (31,291,587 bytes; assembled dex sha256
  `b425f1eb64ef2fcc7894bb0142a34290e09ad44e323bf897ba7df13ce4e7be15`).
- Overlay `HazeSettingsOverlay.apk` sha256
  `6fcf54a08dd3b7976215b5440cf90f93859e843377a2917795ee217145256764`
  (2,896,663 bytes, versionCode `17000005` / versionName `1.4`); white
  wordmark `brand_logo.png` sha256
  `1aaee87b1b2e6e7f68edd9a61fc5251cdef21623648f6fe877a7db39e7bbb2ae`;
  hero `ColorOS1506.mp4` sha256
  `4a9d25bebce1fa932618cc27c5ae80a4dd9c7f97d89208596ba578908ccfaecc`.
- Offline updater stub `com.oplus.ota` `1.0-hazeos` (versionCode
  `17000005`) retained; donor `UpgradeGuide`, `RomUpdate`, `Cota`, `cotad`
  and `cotad.rc` removed.
- **Bundled Platform Tools and hardened flash scripts:** the zip now ships
  unmodified Android SDK Platform Tools 37.0.3 for Windows (`platform-tools/windows/`: `adb.exe`, `fastboot.exe`, WinUSB DLLs),
  Linux x86_64 (`platform-tools/linux/`: `adb`, `fastboot`, `lib64/libc++.so`)
  and macOS (`platform-tools/darwin/`: `adb`, `fastboot`, `lib64/libc++.dylib`),
  with Google's `NOTICE.txt`/`source.properties` and a README. `flash-windows.bat`
  uses only the bundled `platform-tools\windows\` tools (no PATH or installed
  SDK lookup), uses a `ping`-based wait loop instead of `timeout`, prints
  manual Power + Volume Down bootloader instructions when ADB is unauthorized,
  and pauses on errors/success so the window stays open. `flash-linux.sh` and
  the new `flash-macos.sh` use the bundled Linux/macOS tools, set execute
  bits (and clear macOS quarantine), validate that the bundled tools run,
  and share the same prompts, checks and flash sequence. Flash logic is
  otherwise unchanged.

### Added / changed in detail
- **`ColorOSPortDefaults` v4** (inside `oplus-services.jar`):
  - Fresh data (no marker) force-seeds the full-screen AOD profile:
    `Setting_AodSwitchEnable=1`, `Setting_AodEnable=1`,
    `Setting_AodEnableImmediate=1`, `Setting_AodEnableClockOnly=0`,
    `Setting_AodUserEnergySavingSet=0`, `Setting_AodOldDataHasBeenReset=1`,
    `Setting_Aod_ShowWallpaper=1`, `Setting_AodState=2`,
    `oplus_keyguard_panoramic_aod_support=1`,
    `oplus_keyguard_panoramic_aod_all_day_support=1`,
    `panoramic_aod_enable=1`, `show_fingerprint_when_screen_off=1`,
    `oplus_customize_fingerprint_unlock_switch=1`,
    `oplus_customize_gesture_double_touch=1`,
    `oplus_customize_gesture_double_touch_off_launcher=1`; global
    `pixeludfps_aod_prewake_mode=1`, `double_tap_to_wake=1`,
    `ambient_touch_to_wake=1`; system `double_wake_status=1`. Also updates
    `Setting_AodState_Local=2` when present during v1/v3 migration.
  - Data marked v1 or v3 (previous classic AOD defaults) migrates once back
    to full-screen defaults. Data marked v2 preserves existing keys and only
    fills absent keys. The new marker is `coloros_port_defaults_v4=1`.
  - Runs early from `system_server` via `OplusBatteryServiceFeature`; if
    PackageManager is unavailable for the Audiox step the hook retries on
    later invocations rather than marking itself done.
- **AudioEffectCenter fix:** `disableAudioxBootReceiver()` calls
  `PackageManager.setComponentEnabledSetting(new ComponentName(
  "com.oplus.audio.effectcenter", "com.oplus.audio.effectcenter.BootCompletedReceiver"),
  COMPONENT_ENABLED_STATE_DISABLED, DONT_KILL_APP)` once per data partition
  and records `coloros_port_audiox_boot_disabled_v1=1`. The `AudioxService`
  itself remains in the APK for on-demand Settings binding; binding the
  Sound effect page restarts its 3-second missing-effect retry until
  force-stop/reboot (known limitation, not a boot loop).
- **HDR revert:** `OplusFeatureHDREnhanceBrightness.smali` (sha256
  `e9579f9b24d5de0e299b0109f8d39403e8ce0cb1f230f06be337397196cb304b`) and
  `OplusBrightnessPostProcessingManager.smali` (sha256
  `4b918dab27f88d37e978b0489666949a105ef123710ea08b843c2b715d7c49ba`)
  are byte-identical to `/tmp/presep_smali` — the pre-split whole-panel
  brightness build. The split SDR/HDR nit patch (`setSdrNit`, `0x9c40` rate)
  is not present.
- **HazeOS overlay 1.4:** earlier 1.2 hero layout/rounded card/credit/processor
  and battery changes remain; the wordmark was first changed to non-bold OPPO
  Sans with red `OS` in 1.3, then simplified to all-white bright `HazeOS`
  (`brand_logo_regular.png` / `brand_logo.png`, 12,326 bytes, sha256
  `1aaee87b...`). `aapt2 dump badging` reports versionCode `17000005`,
  versionName `1.4`.
- **Stability base retained:** `gesture5` framework (`framework.jar` sha256
  `d72f25cd63aacf01f478a6daf1a94a986d8c4b819861a10ade954664a9efe42f`),
  doze-screen touch states 2..6, transparent SystemUI touch window, native
  ColorOS UDFPS bridge. Gesture6 polling and gesture7 anti-flash /
  temporary-brightness experiments were not shipped.

### Verified on the final images
- **Flash/boot:** final `system` (v4) and `product` (overlay 1.4) flashed on
  Pixel 7a `lynx` slot `_a`; boot completed with `ro.build.version.release=17`,
  `ro.debuggable=0`, `ro.adb.secure=1`, `ro.product.cpuinfo=Google Tensor G2`.
  On-device `/product/overlay/HazeSettingsOverlay.apk` sha256 matches
  `6fcf54a0...`; `cmd overlay dump` maps its resources to Settings.
- **About device visual check:** screenshot shows rounded sunset hero, clean
  non-bold all-white `HazeOS` wordmark, `17.0.2`, `Made with ❤️ by
  Dev.4ino`, `Version up to date`, `Pixel 7a`, `Google Tensor G2`,
  `4385 mAh (TYP)`.
  - Dirty-flash caveat: when only `product` is flashed over retained data,
    `dumpsys package` may still report cached `versionCode=17000003 / 1.2`
    while the live resources (all-white wordmark) are already from the new
    APK; a clean data wipe is expected to parse/register `1.4`. A full
    clean-data wipe boot was not separately run on the final images because
    wiping data clears ADB authorization on this secure build; the
    fresh-seed path was exercised by clearing markers/keys on-device.
- **Fresh-seed simulation on final images:** deleted v4/Audiox markers and
  all seeded Secure/Global/System keys, re-enabled
  `com.oplus.audio.effectcenter/.BootCompletedReceiver`, rebooted. Result:
  marker `coloros_port_defaults_v4=1`, Audiox marker `1`, receiver listed
  under `disabledComponents`, no `AudioxService` bound, 0 Audiox retry log
  lines; `Setting_AodState=2`, `Setting_AodSwitchEnable=1`,
  `Setting_Aod_ShowWallpaper=1`, `panoramic_aod_enable=1`,
  `show_fingerprint_when_screen_off=1`, `oplus_customize_fingerprint_unlock_switch=1`,
  global `pixeludfps_aod_prewake_mode=1`, `double_tap_to_wake=1`,
  `ambient_touch_to_wake=1`, system `double_wake_status=1`. After >1 minute
  the switch remained `1`; Settings Always-On Display screenshot shows master
  switch **On**, **Full-screen AOD** selected, Partial screen available.
- **Full-screen AOD in doze:** power-key doze with switch on logs
  `aodEnable=true`, `aodStyle=全景沉浸`, `isPanoramicAod=true`,
  `AODVirtualDozeClient{reason=Panoramic-Aod-Show}`; wallpaper-backed
  full-screen AOD screenshot captured; wake/unlock works.
- **Cellular / audio / connectivity:** SIM1 `GrameenPhone` (`47001`) LTE
  `mVoiceRegState=0(IN_SERVICE)`, `mDataRegState=0(IN_SERVICE)`,
  `availableServices=[VOICE,SMS,VIDEO]` and `[DATA,MMS]`, VoPS supported;
  `getprop gsm.operator.alpha=GrameenPhone`, `gsm.network.type=LTE`.
  Outgoing call via `am start -a android.intent.action.CALL -d tel:121`
  reached Telecom `TC@1 state=ACTIVE` / `mCallState=2` / `MODE_IN_CALL`;
  `STREAM_VOICE_CALL` routed to `earpiece(1)` (volume index 6/9, raised to 7,
  lowered to 5) and switched to `speaker(2)` (volume raised to 8/9) with the
  Dialer Speaker button, then back to earpiece; call ended cleanly
  (`mCallState=0`, audio `MODE_NORMAL`).
  - Remote testing cannot physically hear the earpiece/loudspeaker; audible
    loudness/quality still needs a human call. A live incoming cellular call
    on this final GLO build also still needs a second phone/caller; the
    incoming bridge was verified on CN `fix6`.
- **Wi-Fi / camera / packages:** Wi-Fi connected (`Deva 5G`, 5805 MHz,
  192.168.1.100); stock Google-signed Pixel Camera at
  `/product/priv-app/GoogleCamera/GoogleCamera.apk` and
  `/product/priv-app/PixelCameraServices/PixelCameraServices.apk`; updater
  `com.oplus.ota` `versionCode=17000005` / `1.0-hazeos`; private debug ADB
  paths and `PersistentBackgroundCameraServices` absent.
- **Smoothness (`dumpsys gfxinfo`, same scripted sequence as earlier check):**
  launcher 444 frames, 3 janky (0.68%), 50th 7 ms, 90th 13 ms, 95th 14 ms,
  99th 17 ms, 1 missed vsync, 3 slow UI thread, 0 slow bitmap uploads,
  1 slow issue draw commands; SystemUI 52 frames, 0 janky (0.00%), 99th 9 ms.
  Earlier v2 check was launcher 478 frames, 2.09% janky, 99th 31 ms;
  SystemUI 40 frames, 0% janky, 99th 13 ms.
- **Idle resource use (final build, spot checks):**
  - Screen on, Launcher, after 190 s settle then 60 s logcat: `top` 7% user /
    11% sys / 781% idle (800% CPUs); load 0.63 / 1.93 / 1.80; 3-minute
    `dumpsys cpuinfo` system_server 7.9%, sensors HAL 2.6%, GMS 2.3%, HWC
    2.2%, SystemUI 1.0%, launcher 0.2%, surfaceflinger 0.9%, googleapp 0.1%;
    777 logcat lines in 60 s; 0 Audiox retry lines; wake locks size=0;
    crash buffer empty. Battery 100% (USB powered), voltage 4250 mV,
    temperature 34.2 °C, charge counter 3,434,000 µAh.
  - Full-screen-AOD doze idle, after 190 s settle then 60 s logcat: wakefulness
    `Dozing`; `top` 3% user / 17% sys / 779% idle; load 0.45 / 0.92 / 1.38;
    3-minute cpuinfo system_server 3.8%, SystemUI 1.3%, GMS 0.7%,
    servicemanager 1.0%, surfaceflinger 0.5%; 2,235 logcat lines in 60 s
    (doze/AOD transitions and background services); 0 Audiox lines; one
    expected `DOZE_WAKE_LOCK 'dream:doze'`; crash buffer only the known donor
    `minidumpreader` crash-dump tombstone.
  - Pre-fix reference (`work/temp/v2_diag/perf_now.txt`, v2 system before the
    Audiox boot fix, screen-on): load 1.29 / 1.60 / 2.37; `top` 74% user /
    30% sys / 689% idle; cpuinfo system_server 7.5%, SystemUI 5.2%,
    googleapp 4.5%, GMS 0.7%; earlier 3-minute logcat had 33,214 lines
    including repeated Audiox/AudioxService retries. Windows/state differ, so
    treat these as directional rather than a lab-grade benchmark; no
    unplugged multi-hour drain percentage was measured (device on USB power).

### Known issues / limitations
- Live wallpapers are not available (intentional).
- Lockscreen emergency label can show "No network coverage" on single-SIM
  while registered; cosmetic.
- Full-screen AOD is the default; ColorOS may dim/turn off full-screen AOD
  after long display time and hides AOD below 10% battery while unplugged.
  Partial screen AOD remains selectable.
- AudioEffectCenter: opening Settings Sound effect starts the Audiox service
  and its 3 s missing-effect retry until force-stop/reboot; boot is clean.
- Incoming call and audible earpiece/loudspeaker quality need a physical
  second phone / human ear for final confirmation.
- HDR uses whole-panel brightness boost (pre-split); SDR UI is not kept at a
  separate brightness during HDR playback.
- Overlay version string can look stale after a dirty flash over retained
  data; clean data wipe is expected to register `1.4` (verified by fresh-seed
  marker/key reset and APK/resource checks, not a full wipe boot).
- `PersistentBackgroundCameraServices` is not included; Pixel Camera and
  Pixel Camera Services work and remain Play Store-updatable.
- Harmless SELinux/log noise for absent OnePlus hardware HALs; donor
  `minidumpreader` tombstone at boot is known donor behavior.
- No OTA updates: the updater is an offline HazeOS Updater stub; reflash
  full images to update.

---

## Initial public release candidate (2026-12-26)

### Added
- Stock Google-signed Pixel Camera stack baked into `product`:
  `GoogleCamera.apk` 9.8.102.738511538.14 and `PixelCameraServices.apk`
  4.0.974261091.12, with Pixel camera permissions, sysconfig, VINTF entries,
  seapp/service contexts and SELinux policy. `OplusCamera` and its overlay
  and app-list entries were removed. `PersistentBackgroundCameraServices.apk`
  is deliberately **not** shipped: its Google platform signature conflicts
  with `sharedUserId="android.uid.system"` on the ColorOS framework and
  caused a boot loop; its APK, VINTF manifest and fs_config/file_contexts
  entries were removed.
- HDR brightness enhancement enabled in ColorOS display config:
  `oplus.software.display.hdr_enhance_brightness_support` plus the
  14-app `<hdr_enhance_method id="0">` list (factor 2.0, threshold 45.0).
  `OplusFeatureHDREnhanceBrightness.checkIsPlayingHDR()` in
  `oplus-services.jar` was patched to read playing HDR layers from
  SurfaceFlinger (`PixelHdrState` helper, `numHdrLayers`), replacing the
  absent OnePlus HDR HAL detection.
- Minimal `AppFeatureProvider`
  (`com.oplus.customize.coreapp.configmanager`) staged in `system_ext` to
  disable live/video wallpaper features in `com.oplus.wallpapers`.
- `NOTICE.md`, `README.md`, `SHA256SUMS`, `flash-windows.bat` and
  `flash-linux.sh` for public distribution.

### Changed
- Live wallpaper removal: deleted `WallpaperChooser`
  (`com.android.wallpaper.livepicker`), its product overlay,
  `android.software.live_wallpaper.xml` and the donor's
  `decouping_wallpaper/default/liveWallpaper` assets; dropped their
  fs_config/file_contexts entries and the livepicker privapp-permissions
  block. Static wallpapers were kept.
- Battery: patched `oplus-services.jar` (`OplusBatteryServiceFeature`) so
  the absent OnePlus charger HAL is attempted once at boot and never
  re-queried by battery getters (`ensureConnect` retry removed, connection
  loop single-attempt).
- Battery: patched `oplus-telephony-common-ext.jar`
  (`OplusLowLatencyService$MyHandler`) to stop the 1 Hz message-805 retry
  loop when `OplusTelephonyController` is null on the Pixel telephony stack.
- Public-release cleanup: removed private early-ADB files
  (`pixel_debug_adbd`, `pdadbld`, `lib64/hw/pixel_debug_adb/*`,
  `init/pixel-debug-usb.inc`, the `init.rc` import) plus their
  fs_config/file_contexts and SELinux label/property entries.
- Image set rebuilt: `system`, `system_ext` and `product`
  EROFS images with AVB `NONE` footers and a fresh AVB-disabled `vbmeta`.

### Fixed / verified in this line
- ColorOS native on-screen fingerprint bridge (native animation, native
  settings/enrollment UI, AOD/lockscreen overlay, real-finger unlock).
- Cellular on LTE/VoLTE (calls, SMS, data), Wi-Fi, Bluetooth and audio.
- Codec2 media support (`debug.stagefright.ccodec=4`) so media codecs
  enumerate and play on the stock Pixel vendor, including the setup wizard's
  H.264/AAC guide videos.

### Known issues
- Live wallpapers are not available (intentional).
- Lockscreen emergency button can show "No network coverage" on single-SIM
  while registered; cosmetic.
- Classic AOD and panoramic full-screen AOD depend on seeded AOD settings;
  final behavior is superseded by the final-release section above.
- `PersistentBackgroundCameraServices` is not included; Pixel Camera and
  Pixel Camera Services work and remain Play Store-updatable.
- Harmless SELinux/log noise for absent OnePlus hardware HALs.
- No OTA updates; reflash full images to update.
