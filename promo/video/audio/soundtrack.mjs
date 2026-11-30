// Original soundtrack and sound effects for the Nazar promo, synthesised from
// scratch (no samples, no stock music, so nothing to license).
//
//   node promo/video/audio/soundtrack.mjs out.wav
//
// Writes 40 s of 48 kHz stereo 16-bit WAV. SFX times mirror the animation in
// src/promo.html; change both together.

import { writeFileSync } from 'node:fs';

const SR = 48000;
const DUR = 40;
const N = SR * DUR;
const L = new Float32Array(N), R = new Float32Array(N);       // dry
const RL = new Float32Array(N), RR = new Float32Array(N);     // reverb send

const TAU = Math.PI * 2;
const hz = (midi) => 440 * Math.pow(2, (midi - 69) / 12);
let seed = 7;
const rnd = () => ((seed = (seed * 1664525 + 1013904223) >>> 0) / 4294967296) * 2 - 1;

/** Writes one sample with equal-power pan and an optional reverb send. */
function out(i, v, pan = 0, send = 0) {
  if (i < 0 || i >= N) return;
  const a = (pan + 1) * Math.PI / 4;
  const l = v * Math.cos(a), r = v * Math.sin(a);
  L[i] += l; R[i] += r;
  if (send) { RL[i] += l * send; RR[i] += r * send; }
}

/** Attack / exponential-decay envelope with a release tail. */
function env(t, dur, attack, release) {
  if (t < 0) return 0;
  if (t < attack) return t / attack;
  if (t < dur) return 1;
  const k = (t - dur) / release;
  return k >= 1 ? 0 : 1 - k;
}

// ---- Instruments -------------------------------------------------------------

/** Warm pad: band-limited saw (6 harmonics), two detuned voices, slow filter. */
function pad(t0, dur, notes, amp, { attack = .7, release = 1.2, bright = .5 } = {}) {
  const s0 = Math.floor(t0 * SR), len = Math.floor((dur + release) * SR);
  for (const m of notes) {
    const f = hz(m);
    for (const det of [-0.006, 0.006]) {
      const ff = f * (1 + det);
      const pan = det < 0 ? -.35 : .35;
      let lp = 0;
      for (let k = 0; k < len; k++) {
        const t = k / SR;
        let v = 0;
        for (let h = 1; h <= 6; h++) v += Math.sin(TAU * ff * h * t) / h;
        const cut = .04 + bright * .1 * (1 + Math.sin(TAU * .07 * (t0 + t)));
        lp += cut * (v - lp);
        out(s0 + k, lp * amp * env(t, dur, attack, release) / notes.length, pan, .55);
      }
    }
  }
}

/** Soft plucked note (sine + 2nd/3rd harmonics, fast decay). */
function pluck(t0, m, amp, { decay = 4, pan = 0, send = .45 } = {}) {
  const f = hz(m), s0 = Math.floor(t0 * SR), len = Math.floor(1.4 * SR);
  for (let k = 0; k < len; k++) {
    const t = k / SR;
    const e = Math.exp(-decay * t) * Math.min(1, t / .004);
    const v = Math.sin(TAU * f * t) + .35 * Math.sin(TAU * 2 * f * t) * Math.exp(-8 * t)
      + .12 * Math.sin(TAU * 3 * f * t) * Math.exp(-14 * t);
    out(s0 + k, v * e * amp, pan, send);
  }
}

/** Bell: inharmonic partials, long ring. */
function bell(t0, m, amp, { pan = 0, send = .7, ring = 1.6 } = {}) {
  const f = hz(m), s0 = Math.floor(t0 * SR), len = Math.floor(ring * 2.5 * SR);
  const parts = [[1, 1, 1], [2.01, .45, 1.6], [2.76, .3, 2.4], [5.4, .12, 4]];
  for (let k = 0; k < len; k++) {
    const t = k / SR;
    let v = 0;
    for (const [p, a, d] of parts) v += a * Math.sin(TAU * f * p * t) * Math.exp(-d * t / ring);
    out(s0 + k, v * amp * Math.min(1, t / .002), pan, send);
  }
}

/** Sub bass: sine + a touch of 2nd harmonic. */
function bass(t0, dur, m, amp) {
  const f = hz(m), s0 = Math.floor(t0 * SR), len = Math.floor((dur + .15) * SR);
  for (let k = 0; k < len; k++) {
    const t = k / SR;
    const v = Math.sin(TAU * f * t) + .18 * Math.sin(TAU * 2 * f * t);
    out(s0 + k, v * amp * env(t, dur, .01, .15), 0, 0);
  }
}

/** Kick: sine with a fast pitch drop. */
function kick(t0, amp = .9) {
  const s0 = Math.floor(t0 * SR), len = Math.floor(.45 * SR);
  let ph = 0;
  for (let k = 0; k < len; k++) {
    const t = k / SR;
    const f = 48 + 90 * Math.exp(-t * 32);
    ph += TAU * f / SR;
    out(s0 + k, Math.sin(ph) * Math.exp(-t * 7) * amp, 0, 0);
  }
}

/** Filtered noise burst: hats, snaps, swishes, whooshes, shimmers. */
function noise(t0, dur, amp, { lo = 0, hi = 1, sweep = null, attack = .002, pan = 0, send = .2, shape = 'exp' } = {}) {
  const s0 = Math.floor(t0 * SR), len = Math.floor(dur * SR);
  let lp1 = 0, lp2 = 0;
  for (let k = 0; k < len; k++) {
    const t = k / SR, x = k / len;
    const [a, b] = sweep ? [sweep[0] + (sweep[1] - sweep[0]) * x, sweep[2] + (sweep[3] - sweep[2]) * x] : [lo, hi];
    const n = rnd();
    lp1 += b * (n - lp1);           // low-pass at b
    lp2 += a * (lp1 - lp2);         // subtract a lower low-pass = band-pass
    const v = a > 0 ? lp1 - lp2 : lp1;
    const e = shape === 'exp' ? Math.exp(-6 * x) : Math.sin(Math.PI * x);
    out(s0 + k, v * amp * e * Math.min(1, t / attack), pan, send);
  }
}

/** Short pitched blip (UI pop). */
function pop(t0, f, amp = .35, { pan = 0, up = 1.6 } = {}) {
  const s0 = Math.floor(t0 * SR), len = Math.floor(.16 * SR);
  let ph = 0;
  for (let k = 0; k < len; k++) {
    const t = k / SR;
    ph += TAU * f * (1 + (up - 1) * Math.min(1, t / .03)) / SR;
    out(s0 + k, Math.sin(ph) * Math.exp(-t * 28) * Math.min(1, t / .002) * amp, pan, .35);
  }
}

/** Soft UI tick. */
const tick = (t0, amp = .25, pan = 0) => noise(t0, .03, amp, { lo: .2, hi: .9, pan, send: .1 });

/** Rising whoosh into a scene change (ends at t1). */
const whoosh = (t1, dur = .55, amp = .5) =>
  noise(t1 - dur, dur, amp, { sweep: [.004, .03, .05, .5], shape: 'sin', send: .35 });

/** Falling whoosh out of a scene. */
const swoosh = (t0, dur = .5, amp = .45) =>
  noise(t0, dur, amp, { sweep: [.03, .004, .5, .06], shape: 'sin', send: .35 });

/** Strike-through swish. */
const swish = (t0, pan = 0) => noise(t0, .22, .42, { sweep: [.08, .02, .7, .25], shape: 'sin', pan, send: .15 });

/** Low warm impact. */
function boom(t0, amp = .7) {
  kick(t0, amp);
  noise(t0, 1.2, amp * .25, { lo: .0005, hi: .02, send: .6 });
}

// ---- Music -------------------------------------------------------------------

const BEAT = .6;                       // 100 BPM
const BAR = BEAT * 4;
const CHORDS = [
  { pad: [62, 66, 69, 73], bass: 38 },   // Dmaj7
  { pad: [59, 62, 66, 69], bass: 35 },   // Bm7
  { pad: [55, 59, 62, 66], bass: 31 },   // Gmaj7
  { pad: [57, 61, 64, 71], bass: 33 },   // A add9
];
const DARK = [
  { pad: [59, 62, 66, 69], bass: 35 },   // Bm7
  { pad: [55, 59, 62, 67], bass: 31 },   // G
];

/** Pad + bass + arpeggio + drums between t0 and t1, on the global grid. */
function groove(t0, t1, { chords = CHORDS, drums = true, arp = true, bassOn = true, padAmp = .11, arpAmp = .07 } = {}) {
  const firstBar = Math.ceil(t0 / BAR - 1e-6);
  // Pickup: hold the first chord from t0 to the first bar line.
  const start = Math.floor(t0 / BAR);
  for (let b = start; b * BAR < t1; b++) {
    const bs = Math.max(b * BAR, t0), be = Math.min((b + 1) * BAR, t1);
    if (be - bs < .05) continue;
    const c = chords[((b - firstBar) % chords.length + chords.length) % chords.length];
    pad(bs, be - bs, c.pad, padAmp, { attack: bs === t0 ? .9 : .25, release: .6 });
    if (bassOn) {
      for (const [beat, len] of [[0, 1.4], [1.5, .9], [2.5, 1.4]]) {
        const t = b * BAR + beat * BEAT;
        if (t >= t0 && t < t1) bass(t, Math.min(len * BEAT, t1 - t), c.bass + 12, .14);
      }
    }
    for (let e = 0; e < 8; e++) {
      const t = b * BAR + e * BEAT / 2;
      if (t < t0 || t >= t1) continue;
      if (arp) {
        const order = [0, 2, 1, 3, 2, 1, 3, 2];
        pluck(t, c.pad[order[e]] + 12, arpAmp, { decay: 5, pan: e % 2 ? .3 : -.3 });
      }
      if (drums) {
        if (e === 0 || e === 5) kick(t, .42);
        if (e === 2 || e === 6) noise(t, .12, .16, { lo: .08, hi: .6, send: .25 });   // snap
        noise(t + (e % 2 ? .02 : 0), .05, e % 2 ? .07 : .045, { lo: .45, hi: .98, pan: .2, send: .05 }); // hat
      }
    }
  }
}

// 1 · The problem (0 – 5): sparse, muted arpeggio, no drums.
groove(0, 4.9, { drums: false, bassOn: false, padAmp: .09, arpAmp: .07 });
tick(.15, .3);
[.7, .98, 1.26].forEach((t, i) => pop(t, 520 + i * 60, .18, { pan: -.2 }));
[2.35, 2.6, 2.85].forEach((t, i) => swish(t, -.3 + i * .3));
tick(3.15, .3);
boom(3.75, .55); pop(3.75, 300, .3, { up: .7 });
whoosh(5.0, .7, .55);

// 2 · Reveal (5 – 9.6): logo bell, then the groove drops in.
bell(5.1, 74, .22); bell(5.28, 78, .16, { pan: .3 }); bell(5.46, 81, .14, { pan: -.3 });
pad(5.05, 2.2, CHORDS[0].pad, .12, { attack: .4, release: .6 });
pop(6.12, 1800, .08, { up: .9 });           // blink
boom(7.2, .55);
groove(7.2, 16.25);
pop(7.95, 880, .14, { up: 1.2 });

// 3 · How it works (9.6 – 16.6)
whoosh(9.45, .5, .4);
swoosh(9.7, .6, .25);                        // phone slides in
bell(10.65, 88, .13, { ring: .5, pan: .4 }); bell(10.8, 95, .11, { ring: .5, pan: .4 });  // notification
noise(11.35, .75, .22, { sweep: [.2, .3, .7, .95], shape: 'sin', pan: .3, send: .5 });     // scan shimmer
for (let k = 0; k < 6; k++) pluck(11.4 + k * .11, 86 + [0, 3, 5, 7, 10, 12][k], .04, { decay: 9, pan: .3, send: .6 });
[12.15, 12.3, 12.45, 12.6].forEach((t, i) => {
  pop(t, [659, 784, 880, 988][i], .2, { pan: .1 * i });
  swoosh(t + .55, .55, .12);
});
bell(13.55, 81, .12, { ring: .7, pan: .5 }); bell(13.68, 86, .12, { ring: .8, pan: .5 }); // logged
[13.7, 13.86, 14.02].forEach((t, i) => pop(t, 1047 + i * 130, .12, { pan: -.4 }));
pop(14.6, 700, .08);

// 4 · Privacy (16.6 – 21.6): dark, minimal, heartbeat pulse.
swoosh(16.2, .6, .45);
noise(16.7, .9, .12, { sweep: [.002, .01, .03, .12], shape: 'sin', send: .6 });           // shield draws
groove(16.6, 21.3, { chords: DARK, drums: false, arp: false, padAmp: .12 });
for (let t = 16.6; t < 21.2; t += BEAT * 2) { kick(t, .28); kick(t + .22, .16); }
[17.3, 17.62, 17.94].forEach((t) => tick(t, .25));
[18.55, 18.75, 18.95].forEach((t, i) => swish(t, -.3 + i * .3));
boom(19.45, .5); bell(19.47, 69, .12, { ring: 1.2 });

// 5 · Nazar noticed (21.6 – 27.1): groove returns.
whoosh(21.55, .6, .45);
groove(21.6, 30.7, { arpAmp: .08 });
[22.55, 22.85, 23.15].forEach((t, i) => { pop(t, 523 + i * 131, .2, { pan: -.4 + i * .4 }); pluck(t, 74 + i * 4, .06, { pan: -.4 + i * .4 }); });

// 6 · Export (27.1 – 31)
whoosh(27.05, .5, .4);
noise(27.5, .4, .18, { sweep: [.05, .02, .5, .2], shape: 'sin', pan: .2, send: .2 });    // paper slide
noise(27.85, .4, .18, { sweep: [.05, .02, .5, .2], shape: 'sin', pan: .45, send: .2 });

// 7 · Teaser (31 – 34.3): cut to a low drone.
swoosh(30.6, .5, .5);
boom(31.15, .6);
bass(31.15, 3.1, 38, .14); pad(31.15, 3.0, [50, 57], .08, { attack: .8, release: .5, bright: .2 });
noise(32.4, 1.0, .14, { sweep: [.3, .4, .8, .98], shape: 'sin', send: .6 });             // shine
for (let k = 0; k < 5; k++) pluck(32.5 + k * .16, 93 + [0, 2, 4, 7, 9][k], .03, { decay: 8, send: .8 });
noise(33.4, .9, .35, { sweep: [.003, .05, .05, .7], shape: 'sin', send: .4 });           // riser

// 8 · End card (34.3 – 40): resolve and ring out.
boom(34.4, .7);
pad(34.4, 4.2, [50, 62, 66, 69, 73, 76], .15, { attack: .3, release: 1.4, bright: .7 });
bass(34.4, 4.0, 50, .16);
bell(34.45, 74, .2); bell(34.65, 78, .15, { pan: .3 }); bell(34.85, 81, .14, { pan: -.3 }); bell(35.05, 86, .12);
pop(35.2, 784, .14); pop(35.6, 988, .08);
pop(36.22, 1800, .07, { up: .9 });          // blink

// ---- Reverb (Schroeder) and master --------------------------------------------

function reverb(inp) {
  const combs = [1557, 1617, 1491, 1422].map((d) => ({ d: Math.floor(d * SR / 44100), buf: new Float32Array(Math.floor(d * SR / 44100)), i: 0, lp: 0 }));
  const aps = [225, 556, 441].map((d) => ({ d: Math.floor(d * SR / 44100), buf: new Float32Array(Math.floor(d * SR / 44100)), i: 0 }));
  const o = new Float32Array(N);
  for (let n = 0; n < N; n++) {
    let s = 0;
    for (const c of combs) {
      const y = c.buf[c.i];
      c.lp = y * .7 + c.lp * .3;
      c.buf[c.i] = inp[n] + c.lp * .84;
      c.i = (c.i + 1) % c.d;
      s += y;
    }
    s *= .25;
    for (const a of aps) {
      const b = a.buf[a.i];
      const y = -s + b;
      a.buf[a.i] = s + b * .5;
      a.i = (a.i + 1) % a.d;
      s = y;
    }
    o[n] = s;
  }
  return o;
}
const wl = reverb(RL), wr = reverb(RR);

let peak = 0;
for (let n = 0; n < N; n++) {
  const t = n / SR;
  const fade = Math.min(1, t / .05) * Math.min(1, (DUR - t) / 1.5);
  L[n] = Math.tanh((L[n] + wl[n] * .5) * .85) * fade;
  R[n] = Math.tanh((R[n] + wr[n] * .5) * .85) * fade;
  peak = Math.max(peak, Math.abs(L[n]), Math.abs(R[n]));
}
const gain = .89 / peak;                     // about -1 dBFS

const buf = Buffer.alloc(44 + N * 4);
buf.write('RIFF', 0); buf.writeUInt32LE(36 + N * 4, 4); buf.write('WAVE', 8);
buf.write('fmt ', 12); buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(2, 22);
buf.writeUInt32LE(SR, 24); buf.writeUInt32LE(SR * 4, 28); buf.writeUInt16LE(4, 32); buf.writeUInt16LE(16, 34);
buf.write('data', 36); buf.writeUInt32LE(N * 4, 40);
for (let n = 0; n < N; n++) {
  buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, L[n] * gain)) * 32767), 44 + n * 4);
  buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, R[n] * gain)) * 32767), 46 + n * 4);
}
writeFileSync(process.argv[2] || 'soundtrack.wav', buf);
console.log(`wrote ${process.argv[2] || 'soundtrack.wav'} (${DUR}s, ${SR} Hz stereo)`);
