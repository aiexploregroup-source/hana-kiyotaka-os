// Transparent adaptive-icon foreground (the Hana Kiyotaka Study OS ring mark).
import { deflateSync } from 'node:zlib';
import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';

const root = fileURLToPath(new URL('..', import.meta.url));
const size = 512;
const ss = 3;
const ringR = size * 0.265;
const ringW = size * 0.072;
const arcStart = 34;
const arcEnd = 326;
const capR = ringW / 2;
const c = size / 2;

const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const lerp = (a, b, t) => a + (b - a) * t;
const mix = (a, b, t) => [lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t)];
const VIOLET = [139, 124, 255];
const PINK = [232, 121, 249];
const CYAN = [94, 234, 212];

function pixel(x, y) {
  const px = x - c;
  const py = y - c;
  const dist = Math.hypot(px, py);
  const deg = ((Math.atan2(py, px) * 180) / Math.PI + 360) % 360;
  const t = clamp((deg - arcStart) / (arcEnd - arcStart));
  const color = t < 0.55 ? mix(VIOLET, PINK, t / 0.55) : mix(PINK, CYAN, (t - 0.55) / 0.45);
  let a = 0;
  if (deg >= arcStart && deg <= arcEnd) {
    a = clamp((ringW / 2 + 1 - Math.abs(dist - ringR)) / 2);
  }
  for (const cap of [arcStart, arcEnd]) {
    const rad = (cap * Math.PI) / 180;
    const ex = c + Math.cos(rad) * ringR;
    const ey = c + Math.sin(rad) * ringR;
    const dd = Math.hypot(x - ex, y - ey);
    a = Math.max(a, clamp((capR + 1 - dd) / 2));
  }
  return [...color, a * 255];
}

const buf = Buffer.alloc(size * size * 4);
for (let y = 0; y < size; y++) {
  for (let x = 0; x < size; x++) {
    let r = 0, g = 0, b = 0, a = 0;
    for (let sy = 0; sy < ss; sy++) {
      for (let sx = 0; sx < ss; sx++) {
        const [pr, pg, pb, pa] = pixel(x + (sx + 0.5) / ss, y + (sy + 0.5) / ss);
        r += pr * pa; g += pg * pa; b += pb * pa; a += pa;
      }
    }
    const i = (y * size + x) * 4;
    if (a > 0) {
      buf[i] = Math.round(r / a);
      buf[i + 1] = Math.round(g / a);
      buf[i + 2] = Math.round(b / a);
    }
    buf[i + 3] = Math.round(a / (ss * ss));
  }
}

const crcTable = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let v = n;
    for (let k = 0; k < 8; k++) v = v & 1 ? 0xedb88320 ^ (v >>> 1) : v >>> 1;
    t[n] = v >>> 0;
  }
  return t;
})();
function crc32(data) {
  let v = 0xffffffff;
  for (const byte of data) v = crcTable[(v ^ byte) & 0xff] ^ (v >>> 8);
  return (v ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
  const body = Buffer.concat([Buffer.from(type), data]);
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(body));
  return Buffer.concat([len, body, crc]);
}
const ihdr = Buffer.alloc(13);
ihdr.writeUInt32BE(size, 0); ihdr.writeUInt32BE(size, 4);
ihdr[8] = 8; ihdr[9] = 6;
const raw = Buffer.alloc((size * 4 + 1) * size);
for (let y = 0; y < size; y++) {
  raw[y * (size * 4 + 1)] = 0;
  buf.copy(raw, y * (size * 4 + 1) + 1, y * size * 4, (y + 1) * size * 4);
}
const png = Buffer.concat([
  Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
  chunk('IHDR', ihdr),
  chunk('IDAT', deflateSync(raw, { level: 9 })),
  chunk('IEND', Buffer.alloc(0)),
]);
writeFileSync(join(root, 'assets', 'icons', 'icon-foreground.png'), png);
console.log('wrote icon-foreground.png', png.length, 'bytes');
