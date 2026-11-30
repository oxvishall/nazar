# Promo video

`nazar-promo-1080p.mp4`: a 40-second, 1920×1080 launch video for the X/Twitter thread. It has no music;
add a track in your editor if you want one.

## Storyboard

| Time | Scene | On screen |
| --- | --- | --- |
| 0–5 s | The problem | "₹20 chai." The usual form (amount, category, date) gets struck out. "For every chai? Nope." |
| 5–9.5 s | Reveal | The eye logo blinks, then *nazar · Every rupee, noticed.* "Not another expense tracker. One that tracks itself." |
| 9.5–16.5 s | How it works | A bank SMS arrives, a mint scan reads it, and amount, payee, category and date fly into the phone as a new row. |
| 16.5–21.5 s | Privacy | "No servers. No login. No bank access." "Your data never leaves your phone." |
| 21.5–27 s | Nazar noticed | The Heads up, Nice and Tip tiles from the app. |
| 27–31 s | Export | Excel and PDF reports. "For taxes, or splitting rent with roommates." |
| 31–34 s | Teaser | "One more thing." A locked, blurred card. "Coming soon." |
| 34–40 s | End card | Logo, tagline, github.com/oxvishall/nazar, "Star it on GitHub". |

## Design

It uses the app's own design system: Poppins (from `assets/fonts`), Mint `#A8E6CF`, Deep Mint `#17785A`,
Forest `#0F3D2E`, the pastel tiles, the eye logo, the glass cards, the money in/out arrows and the
Nazar noticed tile gradients.

## Edit and re-render

- `src/promo.html` is the whole video. Each frame is a pure function of `?t=<seconds>`.
- Open `src/promo.html?play` in Chrome to watch it in real time, or `?t=12.5` to see one frame.
- Copy and timings live in the `render()` function, one block per scene.
- Render with `promo/video/render.sh [fps=30] [jobs=8]`. It needs Google Chrome and ffmpeg and takes a few
  minutes.
