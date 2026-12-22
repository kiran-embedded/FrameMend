# FrameMend

FrameMend is a static Launcher3 resource overlay (RRO) that tunes launcher open/close motion on **Infinity X 4.3 / Android 17 (SDK 37)** — no LSPosed, Vector, Zygisk hook module, or runtime preferences needed.

Tested on Xiaomi Redmi Note 10 (mojito / sunny), Infinity X 4.3, Launcher3QuickStep (`com.android.launcher3`).

## What it changes

| Resource | Default | FrameMend |
|---|---|---|
| `bool/config_enableLauncherBlur` | `true` | `false` |
| `dimen/swipe_up_rect_x_stiffness` | 450 | 235 |
| `dimen/swipe_up_rect_y_stiffness` | 400 | 209 |
| `dimen/swipe_up_rect_scale_stiffness_v2` | 500 | 261 |
| `dimen/swipe_up_rect_x_damping_ratio` | 0.965 | 0.999 |
| `dimen/swipe_up_rect_y_damping_ratio` | 0.95 | 0.999 |
| `dimen/swipe_up_rect_scale_damping_ratio_v2` | 0.99 | 0.999 |
| `dimen/widget_x_stiffness` | 450 | 235 |
| `dimen/widget_y_stiffness` | 550 | 287 |
| `dimen/widget_rect_scale_stiffness` | 600 | 313 |
| `dimen/swipe_up_rect_scale_stiffness` | 200 | 104 |
| `dimen/swipe_up_rect_scale_damping_ratio` | 0.75 | 0.999 |
| `integer/config_allAppsOpenDuration` | 600 | 133 |
| `integer/config_allAppsCloseDuration` | 300 | 133 |
| `interpolator/emphasized_interpolator` | path interpolator | spring curve ω 7.2, ζ 0.97 |
| `interpolator/app_open_x` | path interpolator | spring curve ω 8.2, ζ 0.97 |

`dimen/max_shadow_radius` is already `0dp` on Infinity X, so it is not overridden.

The spring frequency scale is `0.5217` (`(350/350)² × (290/310) × 0.747²`), which gives the same icon-shrink response as a 0.747 shrink scale on the native close spring. Launcher blur is turned off and shadows stay off.

## Compatibility

- Infinity X 4.3, Android 17 (SDK 37), mojito / sunny
- `com.android.launcher3` (Launcher3QuickStep)
- Other Launcher3-based AOSP Android 16/17 builds may work if the same resource names exist in their launcher APK

## Requirements

- KernelSU / KernelSU-Next (or Magisk with native mount)
- An OverlayFS **metamodule** for KernelSU: install **Mountify v2.0.5+** (or another metamodule that mounts `/product`)
- The installer checks for a metamodule and **aborts with instructions** if none is detected

## Install

1. Install [Mountify](https://github.com/KOWX712/mountify) v2.0.5 or newer as a KernelSU metamodule and reboot.
   - Verify `/data/adb/metamodule` exists.
2. Install `FrameMend-v1.0.0.zip` in KernelSU Manager → Modules.
3. Reboot.
4. Verify:

```sh
su -c 'cmd overlay list | grep com.framemend.overlay'
su -c 'ls -lZ /product/overlay/framemend.apk'
```

The overlay should appear as `[x] com.framemend.overlay`.

## Uninstall

Uninstall **FrameMend** from KernelSU Manager and reboot. `uninstall.sh` cleans update/temp leftovers. Mountify can remain installed.

## Build

Requirements: Android SDK build-tools (`aapt2`, `apksigner`, `zipalign`), JDK `keytool`, `zip`, `unzip`.

```sh
./build.sh
```

Output: `dist/FrameMend-v1.0.0.zip`.

The script compiles the overlay APK from `overlay/`, signs it, stages `module/`, and zips the KernelSU module.

## Tuning

Edit the resources in `overlay/res/values/` and `overlay/res/interpolator/`, then run `./build.sh` and reinstall:

- `bools.xml`: launcher blur toggle
- `dimens.xml`: close-spring stiffness and damping, widget springs
- `integers.xml`: drawer open/close durations
- `interpolator/emphasized_interpolator.xml` and `app_open_x.xml`: open curves

Close-spring scale formula used by the current set:

```
frequencyRatioSq = (350 / closeDurationMs)² × (stiffness / 310) × shrinkScale²
```

With `closeDurationMs = 350`, `stiffness = 290`, `shrinkScale = 0.747` → `0.5217`. Multiply the native stiffness values by this ratio and keep damping at `0.999`.

## Limitations

FrameMend is a resource overlay only. Values compiled into the launcher DEX are not changed:

- app-open animator duration (native constant)
- swipe duration multiplier and gesture interpolator
- recents snap clamping/curve
- SystemUI shade-blur or thread-priority hooks

Changing those requires building a modified Launcher3 into the ROM or using a runtime hook.

## Credits

- Static resource overlay approach using Android OverlayFS / Overlay Manager

## License

MIT — see [LICENSE](LICENSE).
