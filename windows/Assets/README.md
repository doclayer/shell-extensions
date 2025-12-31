# Doclayer Shell Extension Assets

This folder contains icon assets for the Windows shell extension.

## Required Icons

| File | Size | Description |
|------|------|-------------|
| `doclayer-icon.ico` | 256x256 | Main Doclayer icon |
| `badge-processing.ico` | 16x16, 32x32 | Spinning/processing indicator |
| `badge-completed.ico` | 16x16, 32x32 | Green checkmark |
| `badge-failed.ico` | 16x16, 32x32 | Red warning triangle |

## Creating Icons

1. Create SVG or PNG source files
2. Convert to ICO using tools like:
   - [ImageMagick](https://imagemagick.org/): `convert icon.png -define icon:auto-resize=256,128,64,48,32,16 icon.ico`
   - [IcoMoon](https://icomoon.io/app/)
   - [RealFaviconGenerator](https://realfavicongenerator.net/)

## Icon Overlay Guidelines

Windows limits icon overlays to 15 total across all applications. The installer prefixes overlay names with a space to ensure higher priority (alphabetical order).

For best visibility:
- Use high contrast colors
- Keep badge icons simple (1-2 colors max)
- Include transparency
- Test at 16x16 size (smallest overlay size)
