# 🪔 GAM · App Icon (Aangan)

Marigold-saffron radial ground with a faint kolam ring pattern and the white
hexagon **ગ** mark at center.

## Files

| File | Size | Use |
|---|---|---|
| `gam_icon_1024.png` | 1024² | **App Store / Play Store** master |
| `gam_icon_512.png` | 512² | Play Store listing / web |
| `gam_icon_192.png` | 192² | PWA / web manifest |
| `gam_icon_180.png` | 180² | iOS home screen (@3x) |
| `gam_icon_120.png` | 120² | iOS home screen (@2x) |
| `gam_icon_maskable_1024.png` | 1024² | PWA **maskable** (safe-zone padded) |
| `android_adaptive_foreground_1024.png` | 1024² | Android adaptive **foreground** (transparent) |
| `android_adaptive_foreground_432.png` | 432² | Android adaptive foreground (legacy size) |
| `android_adaptive_background_1024.png` | 1024² | Android adaptive **background** |

---

## Easiest path — `flutter_launcher_icons`

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  image_path: "app_icon/gam_icon_1024.png"
  android: true
  ios: true
  remove_alpha_ios: true
  web:
    generated: true
    image_path: "app_icon/gam_icon_1024.png"
  windows:
    generated: true
  # Android 8+ adaptive icon
  adaptive_icon_background: "app_icon/android_adaptive_background_1024.png"
  adaptive_icon_foreground: "app_icon/android_adaptive_foreground_1024.png"
```

Then run:

```bash
flutter pub get
dart run flutter_launcher_icons
```

That regenerates every mipmap / AppIcon asset for you — no manual resizing.

---

## Manual placement (if you prefer)

- **iOS** → drag `gam_icon_1024.png` into `Runner/Assets.xcassets/AppIcon.appiconset`
  (Xcode 14+ accepts a single 1024 and auto-derives sizes).
- **Android** → put adaptive foreground/background in
  `android/app/src/main/res/mipmap-*` and reference them in
  `ic_launcher.xml`.
- **Web** → replace `web/icons/Icon-192.png`, `Icon-512.png`, and the
  maskable variants in `web/manifest.json`.

---

## Colors used
- Marigold gradient: `#F4BC6E → #E07A1B → #C2580E → #9C420C`
- Glyph: saffron `#E07A1B` on white hex tile
