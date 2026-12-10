#!/usr/bin/env node
// Trim the canvas font strings built by @xterm/addon-webgl.
//
// The WebGL renderer of the integrated terminal draws each glyph on a 2D canvas with
//   ctx.font = `${italic ? 'italic' : ''} ${fontWeight} ${fontSize}px ${fontFamily}`
// For non-italic text the value starts with a space. Electron 43.8 and later ignore a
// `font` value with leading whitespace and keep the default `10px sans-serif`, so with
// `terminal.integrated.gpuAcceleration` on, the terminal shows tiny, non-bold sans-serif
// glyphs in normal-sized cells (https://github.com/VSCodium/vscodium/issues/3118).
//
// xterm.js already trims the same string in its DOM renderer (WidthCache.ts); this applies
// the same `.trim()` to the WebGL renderer until the fix lands upstream.
//
// Usage: node fix_xterm_webgl_font.mjs [root]   (root defaults to the current directory)

import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(process.argv[2] ?? '.');

const FILES = [
  'node_modules/@xterm/addon-webgl/lib/addon-webgl.mjs',
  'node_modules/@xterm/addon-webgl/lib/addon-webgl.js',
  'remote/web/node_modules/@xterm/addon-webgl/lib/addon-webgl.mjs',
  'remote/web/node_modules/@xterm/addon-webgl/lib/addon-webgl.js',
];

// A template literal ending in `px ${....fontFamily}` that isn't already trimmed, such as
// `${X} ${Y} ${this._config.fontSize*this._config.devicePixelRatio}px ${this._config.fontFamily}`
const FONT_TEMPLATE = /`\$\{[^`]*?\}px \$\{[^`]*?\.fontFamily\}`(?!\.trim\(\))/g;
const TRIMMED_TEMPLATE = /`\$\{[^`]*?\}px \$\{[^`]*?\.fontFamily\}`\.trim\(\)/g;

let found = 0;
let failed = false;

for (const file of FILES) {
  const fullPath = path.join(root, file);
  if (!fs.existsSync(fullPath)) {
    continue;
  }
  found++;

  const source = fs.readFileSync(fullPath, 'utf8');
  let count = 0;
  const patched = source.replace(FONT_TEMPLATE, (match) => {
    count++;
    return `${match}.trim()`;
  });

  if (count > 0) {
    fs.writeFileSync(fullPath, patched);
    console.log(`fix_xterm_webgl_font: trimmed ${count} font string(s) in ${file}`);
  } else if (TRIMMED_TEMPLATE.test(source)) {
    console.log(`fix_xterm_webgl_font: ${file} is already trimmed`);
  } else {
    console.error(`fix_xterm_webgl_font: no font string found in ${file}; check whether @xterm/addon-webgl changed`);
    failed = true;
  }
  TRIMMED_TEMPLATE.lastIndex = 0;
}

if (found === 0) {
  console.error(`fix_xterm_webgl_font: @xterm/addon-webgl not found under ${root}`);
  failed = true;
}

process.exit(failed ? 1 : 0);
