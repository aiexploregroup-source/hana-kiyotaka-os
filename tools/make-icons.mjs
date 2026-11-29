// Rasterizes the supplied logo PNG into every launcher/web icon size.
// `assets/icons/logo.png` is the canonical square logo: regenerate it from
// `logo-source.png` with ImageMagick if the source artwork changes:
//   magick -background none assets/icons/logo-source.png -trim +repage \
//     -resize 512x512 -gravity center -extent 512x512 assets/icons/logo.png
// Then run: node tools/make-icons.mjs
// Requires ImageMagick 7 (`magick`).
import { execFileSync } from 'node:child_process';
import { copyFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('..', import.meta.url));
const icons = join(root, 'assets', 'icons');
const web = join(root, 'web');
const webIcons = join(web, 'icons');
const android = join(root, 'android', 'app', 'src', 'main', 'res');
const windows = join(root, 'windows', 'runner', 'resources');

for (const dir of [icons, webIcons, windows]) mkdirSync(dir, { recursive: true });

function render(src, size, dest) {
  mkdirSync(dirname(dest), { recursive: true });
  execFileSync(
    'magick',
    ['-background', 'none', src, '-resize', `${size}x${size}`, `PNG32:${dest}`],
    { stdio: 'inherit' },
  );
  console.log('wrote', dest);
}

const logo = join(icons, 'logo.png');
const maskable = join(icons, 'logo-maskable.png');

// App icon sources referenced by pubspec.yaml / flutter_launcher_icons.
render(logo, 192, join(icons, 'icon-192.png'));
render(logo, 512, join(icons, 'icon-512.png'));
render(logo, 180, join(icons, 'apple-touch-icon.png'));
render(logo, 64, join(icons, 'favicon-64.png'));
render(maskable, 512, join(icons, 'maskable-512.png'));

// Web app: PNG favicon plus raster fallbacks.
copyFileSync(logo, join(webIcons, 'logo.png'));
render(logo, 192, join(webIcons, 'Icon-192.png'));
render(logo, 512, join(webIcons, 'Icon-512.png'));
render(logo, 16, join(web, 'favicon.png'));
render(maskable, 192, join(webIcons, 'Icon-maskable-192.png'));
render(maskable, 512, join(webIcons, 'Icon-maskable-512.png'));

// Android legacy launcher icons (adaptive icons use icon-foreground.png).
for (const [folder, size] of [
  ['mipmap-mdpi', 48],
  ['mipmap-hdpi', 72],
  ['mipmap-xhdpi', 96],
  ['mipmap-xxhdpi', 144],
  ['mipmap-xxxhdpi', 192],
]) {
  render(logo, size, join(android, folder, 'ic_launcher.png'));
}

// Windows app icon: all frames come from the same PNG.
execFileSync(
  'magick',
  [
    '-background', 'none',
    logo,
    '-resize', '256x256',
    '-define', 'icon:auto-resize=256,48,32,16',
    join(windows, 'app_icon.ico'),
  ],
  { stdio: 'inherit' },
);
console.log('wrote', join(windows, 'app_icon.ico'));
