# Nazar branding

Source brand board: [Nazar brand board](https://claude.ai/artifact/RZ7o5JQJSV5ZxG3q2wc3da).

![Cover](export/cover-1200x630.png)

## The mark

An almond eye, "nazar" (नज़र) being Hindi and Urdu for "watchful eye". Deep Mint rim and iris, a small
glint up and to the right.

| File | Use |
| --- | --- |
| `logo/nazar-mark.svg` | Default: on white or light grey |
| `logo/nazar-mark-on-mint.svg` | On mint (the app icon): white eye |
| `logo/nazar-mark-dark.svg` | On Ink / dark backgrounds |
| `logo/nazar-mark-mono.svg` | One colour (`currentColor`): themed Android icon, stamps |
| `export/logo-lockup.png`, `export/logo-lockup-dark.png` | Mark + "nazar" wordmark |

Wordmark: "nazar", lowercase, Inter ExtraBold (800), tight tracking (−3%).

**Clear space:** keep at least the iris diameter free around the mark. **Minimum size:** 20 px tall.
**Don't:** recolour outside the palette, add gradients, stretch, or put pastel text on white.

## Palette

| Name | Hex | Role |
| --- | --- | --- |
| Mint | `#A8E6CF` | Brand fill, icon, highlights |
| Deep Mint | `#17785A` | Text, buttons, the mark |
| Forest | `#0F3D2E` | Headlines on mint |
| Ink | `#1C1C1E` | Text, dark icon |
| Peach / Lavender / Sky / Butter | `#FFD6BA` `#CDB4F6` `#BFE3FF` `#FFF1B8` | Category tiles, decoration |

## Exports (`export/`)

| File | Size | Where |
| --- | --- | --- |
| `app-icon-1024.png` | 1024² | App Store, Play Store listing icon (resize to 512²) |
| `app-icon-rounded-1024.png` | 1024² | Docs, website, social avatars |
| `cover-1200x630.png` | 1200×630 | README header, Open Graph / link previews |
| `github-social-1280x640.png` | 1280×640 | GitHub → Settings → Social preview |
| `play-feature-1024x500.png` | 1024×500 | Google Play feature graphic |
| `poster-1080x1920.png` | 1080×1920 | Portrait poster: stories, launch posts, Play promo |
| `logo-animated.gif`, `logo-animated-dark.gif` | 480², looping | Animated logo (same motion as the in-app launch intro) |

## Regenerating

Everything in `export/` is rendered from the HTML in `src/` with headless Chrome:

```sh
branding/render.sh
```

Rendering takes about 2 minutes (the GIFs are 60 frames each, encoded with ffmpeg).
Edit `src/*.html` (shared styles in `src/brand.css`, the phone mockup in `src/phone.js`), then re-run.
App icons in `android/` and `ios/` are generated from `export/app-icon-1024.png` (see `tool/make_icons.sh`).
