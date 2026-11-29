// Generates the Hana Kiyotaka Study OS app icons with zero dependencies.
import { deflateSync } from 'node:zlib';
import { mkdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const root = fileURLToPath(new URL('..', import.meta.url));
const outDir = join(root, 'assets', 'icons');
mkdirSync(outDir, { recursive: true });

const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const lerp = (a, b, t) => a + (b - a) * t;
const mix = (c1, c2, t) => [lerp(c1[0], c2[0], t), lerp(c1[1], c2[1], t), lerp(c1[2], c2[2], t)];

const VIOLET = [139, 124, 255];
const CYAN = [94, 234, 212];
const PINK = [232, 121, 249];

function roundedRectInside(x, y, size, radius) {
  const r = radius;
  const cx = clamp(x, r, size - r);
  const cy = clamp(y, r, size - r);
  const dx = x - cx;
  const dy = y - cy;
  return dx * dx + dy * dy <= r * r;
}

// Returns [r,g,b,a] 0..255 for a point, or null when transparent.
function renderPoint(x, y, size, { maskable }) {
  const pad = maskable ? 0.16 : 0;
  const s = size;
  if (!maskable && !roundedRectInside(x, y, s, s * 0.225)) return null;

  // Background: deep plum radial glow, top-left biased.
  const u = x / s;
  const v = y / s;
  const gx = (u - 0.26) / 0.78;
  const gy = (v - 0.16) / 0.9;
  const glow = clamp(1 - Math.sqrt(gx * gx + gy * gy) * 1.05, 0, 1);
  let bg = mix([7, 7, 12], [30, 22, 44], Math.pow(glow, 1.35));
  // Soft cool corner light.
  const cx2 = (u - 0.9) / 0.5;
  const cy2 = (v - 0.92) / 0.5;
  const cool = clamp(1 - Math.sqrt(cx2 * cx2 + cy2 * cy2), 0, 1) * 0.16;
  bg = mix(bg, [24, 42, 46], cool);
  let col = bg;

  // Mark geometry (inside optional maskable padding).
  const inner = s * (1 - pad * 2);
  const mx = x - s * pad;
  const my = y - s * pad;
  const c = inner / 2;
  const px = mx - c;
  const py = my - c;
  const dist = Math.sqrt(px * px + py * py);
  const angle = Math.atan2(py, px); // -PI..PI, 0 = right
  const deg = (((angle * 180) / Math.PI) + 360) % 360;

  const ringR = inner * 0.285;
  const ringW = inner * 0.072;
  const gap = 34; // degrees half-gap on the right
  const arcStart = gap; // 34
  const arcEnd = 360 - gap; // 326
  const inArcAngle = deg >= arcStart && deg <= arcEnd;

  // Gradient along the arc: violet -> pink -> cyan
  const t = clamp((deg - arcStart) / (arcEnd - arcStart));
  let arcColor;
  if (t < 0.55) arcColor = mix(VIOLET, PINK, t / 0.55);
  else arcColor = mix(PINK, CYAN, (t - 0.55) / 0.45);

  const ringDist = Math.abs(dist - ringR);
  const edge = 1.6; // AA feather in device pixels
  let ringA = 0;
  if (inArcAngle) {
    ringA = clamp((ringW / 2 + edge - ringDist) / (edge * 2));
  }
  // Rounded caps: circles at arc ends.
  const capR = ringW / 2;
  for (const capDeg of [arcStart, arcEnd]) {
    const a = (capDeg * Math.PI) / 180;
    const ex = c + Math.cos(a) * ringR;
    const ey = c + Math.sin(a) * ringR;
    const dd = Math.hypot(mx - ex, my - ey);
    ringA = Math.max(ringA, clamp((capR + edge - dd) / (edge * 2)));
  }

  if (ringA > 0) {
    // Glow behind the ring.
    const glowA = clamp(1 - ringDist / (ringW * 1.9), 0, 1) * 0.35;
    col = mix(col, arcColor, glowA);
    col = mix(col, arcColor, ringA);
  }

  // Subtle inner vignette at the bottom.
  col = mix(col, [5, 5, 9], clamp((v - 0.6) * 0.35, 0, 0.18));

  return [Math.round(col[0]), Math.round(col[1]), Math.round(col[2]), 255];
}

function render(size, opts = {}) {
  const ss = 3;
  const buf = Buffer.alloc(size * size * 4);
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      let r = 0, g = 0, b = 0, a = 0;
      for (let sy = 0; sy < ss; sy++) {
        for (let sx = 0; sx < ss; sx++) {
          const px = x + (sx + 0.5) / ss;
          const py = y + (sy + 0.5) / ss;
          const c = renderPoint(px, py, size, opts);
          if (c) { r += c[0]; g += c[1]; b += c[2]; a += 255; }
        }
      }
      const n = ss * ss;
      const i = (y * size + x) * 4;
      const alpha = a / n;
      if (alpha > 0) {
        buf[i] = Math.round(r / (a / 255));
        buf[i + 1] = Math.round(g / (a / 255));
        buf[i + 2] = Math.round(b / (a / 255));
      }
      buf[i + 3] = Math.round(alpha);
    }
  }
  return buf;
}

const crcTable = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();
function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = crcTable[(c ^ buf[i]) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const body = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(body));
  return Buffer.concat([len, body, crc]);
}
function encodePng(size, rgba) {
  const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0);
  ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  const raw = Buffer.alloc((size * 4 + 1) * size);
  for (let y = 0; y < size; y++) {
    raw[y * (size * 4 + 1)] = 0;
    rgba.copy(raw, y * (size * 4 + 1) + 1, y * size * 4, (y + 1) * size * 4);
  }
  return Buffer.concat([sig, chunk('IHDR', ihdr), chunk('IDAT', deflateSync(raw, { level: 9 })), chunk('IEND', Buffer.alloc(0))]);
}

const targets = [
  { file: 'icon-192.png', size: 192, opts: {} },
  { file: 'icon-512.png', size: 512, opts: {} },
  { file: 'maskable-512.png', size: 512, opts: { maskable: true } },
  { file: 'apple-touch-icon.png', size: 180, opts: {} },
  { file: 'favicon-64.png', size: 64, opts: {} },
];
for (const t of targets) {
  const png = encodePng(t.size, render(t.size, t.opts));
  writeFileSync(join(outDir, t.file), png);
  console.log('wrote', t.file, png.length + ' bytes');
}
