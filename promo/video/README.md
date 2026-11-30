# Promo video

`nazar-promo-1080p.mp4`: a 40-second, 1920×1080 launch video for the X/Twitter thread, with an original
soundtrack and sound effects (H.264 + AAC stereo, about -16 LUFS).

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

## Sound

All audio is synthesised from scratch in `audio/soundtrack.mjs`, with no samples or stock music, so there is
nothing to license. It's a trailer-style mix of pop and orchestral music at 125 BPM, built on the anthem
progression Bm → G → D → A.

| Time | Music |
| --- | --- |
| 0–5 s | A ticking string ostinato and timpani build. Brass stabs land on each strike-through, then a big orchestral hit on "Nope." and a riser. |
| 5 s | **First drop on the logo.** Four-on-the-floor kick, claps, sidechain-pumping supersaw chords, offbeat bass and a synth lead hook. |
| 16.5–21.5 s | **Orchestral breakdown for privacy.** Strings, timpani and brass swells, with a big hit on "Your data never leaves your phone", then a riser. |
| 21.6 s | **Second drop on Nazar noticed.** The hook goes up an octave at the end. |
| 31–34 s | **Teaser.** The music cuts to a heartbeat and a climbing tremolo string, then the last riser. |
| 34.4 s | **Final drop on the end card**, ending on a big brass and supersaw chord. |

The SFX are all tonal, with no noise sweeps:
- clean ticks
- brass stabs and orchestral hits
- reverse-swell chords into transitions
- a two-note SMS ding, a sparkle for the scan, rising pops for the chips and a chime when the payment is logged

The mix is normalised to -14 LUFS / -1 dBTP.

## Design

It uses the app's own design system: Poppins (from `assets/fonts`), Mint `#A8E6CF`, Deep Mint `#17785A`,
Forest `#0F3D2E`, the pastel tiles, the eye logo, the glass cards, the money in/out arrows and the
Nazar noticed tile gradients.

## Edit and re-render

- `src/promo.html` is the whole video. Each frame is a pure function of `?t=<seconds>`.
- Open `src/promo.html?play` in Chrome to watch it in real time, or `?t=12.5` to see one frame.
- Copy and timings live in the `render()` function, one block per scene.
- Render with `promo/video/render.sh [fps=30] [jobs=8]`. It needs Google Chrome, Node and ffmpeg and takes
  about 9 minutes. It writes the silent video to `build/` and then runs `mux.sh`.
- If you only changed the sound, edit `audio/soundtrack.mjs` and run `promo/video/mux.sh` (a few seconds).
  SFX times mirror the scene times in `src/promo.html`, so change both together.
