# Changelog

## v1.0.2

- Balanced 60 Hz open/close spring stiffness (faster than v1.0.0 without overshoot or icon snap)
  - `swipe_up_rect_x_stiffness`: 235 → 310
  - `swipe_up_rect_y_stiffness`: 209 → 295
  - `swipe_up_rect_scale_stiffness_v2`: 261 → 340
  - `swipe_up_rect_scale_stiffness`: 104 → 240
  - `widget_x_stiffness`: 235 → 310
  - `widget_y_stiffness`: 287 → 350
  - `widget_rect_scale_stiffness`: 313 → 380
- Kept critical damping at `0.999` for zero overshoot and clean icon landing
- Retuned `emphasized_interpolator` and `app_open_x` curves for smooth 60 Hz takeoff
- Kept `config_enableLauncherBlur = false` and `133 ms` drawer open/close durations
- Clean overlay packaging (no stray `.idsig` files in `/product/overlay/`)

## v1.0.0

- Initial release for Infinity X 4.3 / Android 17 (SDK 37), Launcher3QuickStep
- Static RRO module for launcher motion resources:
  - close spring stiffness and damping tuning
  - icon-shrink response scaling
  - open transition curves (Y and X)
  - drawer open/close duration
  - launcher blur disabled
  - widget launch spring scaling
- KernelSU / Magisk installer with metamodule detection and abort instructions
- Clean uninstall script
- Reproducible build script (`./build.sh`)
