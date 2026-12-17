# Patches

Documentation for VSCodium patches applied on top of VS Code.

---

## fix-policies

**Replace `@vscode/policy-watcher` with `@vscodium/policy-watcher`**

VS Code uses `@vscode/policy-watcher` to enforce Group Policy Objects (GPOs) on
Windows. That package reads from:

```
HKLM\SOFTWARE\Policies\Microsoft\<productName>
```

VSCodium forks this into `@vscodium/policy-watcher`, which takes a separate
`vendorName` argument. The `createWatcher()` call becomes:

```ts
createWatcher('VSCodium', this.productName, ...)
```

Because VSCodium sets `product.nameLong = 'VSCodium'` (via `prepare_vscode.sh`),
`this.productName` resolves to `'VSCodium'` at runtime. Therefore, the final
Windows registry key that VSCodium reads policies from is:

```
HKLM\SOFTWARE\Policies\VSCodium\VSCodium\<PolicyName>
```

(or `HKCU\SOFTWARE\Policies\VSCodium\VSCodium\<PolicyName>` for per-user policies)

This differs from VS Code's path (`Microsoft\VSCode`) and is the root cause of
[issue #2714](https://github.com/VSCodium/vscodium/issues/2714) where users mirror
VS Code's registry structure and find their GPOs ignored. Enterprise admins must
use the VSCodium-specific registry path.

### References

- [VSCodium issue #2714](https://github.com/VSCodium/vscodium/issues/2714)
- [VSCodium/policy-watcher — RegistryPolicy.hh](https://github.com/VSCodium/policy-watcher/blob/main/src/windows/RegistryPolicy.hh)

---

## fix-xterm-webgl-font

**Trim the canvas font strings built by `@xterm/addon-webgl`**

With `terminal.integrated.gpuAcceleration` on, the WebGL renderer of the
integrated terminal draws each glyph on a 2D canvas with:

```ts
ctx.font = `${italic ? 'italic' : ''} ${fontWeight} ${fontSize}px ${fontFamily}`;
```

For non-italic text the value starts with a space. Electron 43.8 and later
ignore a `font` value with leading whitespace and keep the canvas default
`10px sans-serif`, so the terminal shows tiny, non-bold sans-serif glyphs in
normal-sized cells. Electron 43.7.7, which VSCodium 1.143 bundles, accepts it,
so the problem shows up when VSCodium runs on a newer system Electron (for
example the AUR `vscodium-electron-bin` package) and will show up for every
build once VS Code moves to a newer Electron.

xterm.js already trims the same string in its DOM renderer (`WidthCache.ts`).
`build/fix_xterm_webgl_font.mjs`, run by `prepare_vscode.sh` after `npm ci`,
appends `.trim()` to the two font strings in the WebGL addon's bundles
(`TextureAtlas` and `BaseRenderLayer._getFont`), in `node_modules` and
`remote/web/node_modules`. It fails the build if the addon changes shape, so
the step can be removed once the fix lands in xterm.js.

### References

- [VSCodium issue #3118](https://github.com/VSCodium/vscodium/issues/3118)
- [xterm.js — `TextureAtlas.ts`](https://github.com/xtermjs/xterm.js/blob/master/addons/addon-webgl/src/TextureAtlas.ts)
- [xterm.js — `WidthCache.ts`](https://github.com/xtermjs/xterm.js/blob/master/src/browser/renderer/dom/WidthCache.ts)
