# monet

A command-line tool for generating [Material 3](https://m3.material.io/) color
schemes from seed colors and images. Color science and theme generation are
powered by [`libmonet`](https://pub.dev/packages/libmonet), a maintained Dart
port of Material Color Utilities.

```console
$ monet scheme '#6750A4'
seed       #6750A4  HCT(299, 48, 40)
variant    tonalSpot
mode       light
contrast   0.0
spec       2021
platform   phone

LIGHT SCHEME

Primary
  primary                        #65558F  rgb(101, 85, 143)   HCT(299, 36, 40)
  onPrimary                      #FFFFFF  rgb(255, 255, 255)  HCT(209, 3, 100)
  primaryContainer               #E9DDFF  rgb(233, 221, 255)  HCT(300, 20, 90)
  ...
```

## Requirements

- Dart 3.14 or newer.

## Run it

```console
dart pub get

# Run from the project
dart run monet scheme '#6750A4'

# Or run the entrypoint directly
dart run bin/monet.dart scheme '#6750A4'
```

Compile a standalone native binary:

```console
dart compile exe bin/monet.dart -o monet
./monet scheme '#6750A4'
```

Install it on your `PATH` with the Dart CLI:

```console
dart install 'monet@{path: .}'
```

## Commands

### `scheme`

Generate a Material 3 scheme from a seed color.

```console
monet scheme <seed> [options]
```

| Option                                  | Description                                                 |
| --------------------------------------- | ----------------------------------------------------------- |
| `-v, --variant <name>`                  | Theme variant. Default `tonalSpot`.                         |
| `-m, --mode <light\|dark\|both>`        | Brightness to generate. Default `light`.                    |
| `-c, --contrast <level>`                | Contrast from `-1` (minimum) to `1` (maximum). Default `0`. |
| `-s, --spec <2021\|2025>`               | Material color spec version. Default `2021`.                |
| `-p, --platform <phone\|watch>`         | Target platform. Default `phone`.                           |
| `-f, --format <table\|json\|dart\|css>` | Output format. Default `table`.                             |
| `--prefix <prefix>`                     | CSS custom property prefix. Default `md-sys-color`.         |
| `-o, --output <file>`                   | Write output to a file.                                     |
| `--no-color`, `--no-swatches`           | Disable ANSI colors / swatches.                             |

Variants: `monochrome`, `neutral`, `tonalSpot`, `vibrant`, `expressive`,
`fidelity`, `content`, `rainbow`, `fruitSalad`.

Examples:

```console
# Both light and dark schemes as JSON
monet scheme '#6750A4' --mode both --format json

# Flutter ColorScheme code
monet scheme '#6750A4' --variant vibrant --format dart > theme.dart

# CSS custom properties with a custom prefix
monet scheme '#6750A4' --mode both --format css --prefix app-color

# Maximum contrast, Material 2025 spec
monet scheme '#6750A4' --contrast 1 --spec 2025
```

### `palette`

Print the tonal palettes behind a scheme.

```console
monet palette <seed> [options]
```

```console
monet palette '#6750A4'
monet palette '#6750A4' --tones 0,20,40,60,80,100
monet palette '#6750A4' --format css --output palette.css
```

Options include `--tones`, `--variant`, `--contrast`, `--spec`, `--platform`,
and `--format <table|json|css>`.

### `info`

Inspect a color in hex, RGB, HCT, and WCAG contrast terms.

```console
monet info '#6750A4'
monet info purple
monet info 'rgb(103, 80, 164)' --format json
```

### `image`

Extract suitable seed colors from an image using quantization and Material's
color scoring.

```console
monet image wallpaper.png
monet image wallpaper.png --format json
monet image wallpaper.png --count 8
```

Use `--seed-only` for shell pipelines:

```console
monet scheme "$(monet image wallpaper.png --seed-only)"
```

## Color inputs

The `scheme`, `palette`, and `info` commands accept:

- `#RRGGBB`, `RRGGBB`, `#RGB`, `#AARRGGBB`, `0xAARRGGBB`
- `rgb(103, 80, 164)` and `rgba(103, 80, 164, 0.5)`
- Common names such as `purple`, `teal`, `deep-orange`

## Output formats

- `table` — human-readable, with ANSI 24-bit swatches when the terminal supports
  them. Respects [`NO_COLOR`](https://no-color.org/).
- `json` — machine-readable data for scripts and tooling.
- `dart` — a Flutter `ColorScheme` declaration.
- `css` — Material Design CSS custom properties.

## Library usage

The same building blocks are exported from `package:monet/monet.dart`:

```dart
import 'package:monet/monet.dart';

void main() {
  final options = SchemeOptions(
    seed: parseColor('#6750A4'),
    variant: Variant.tonalSpot,
    contrastLevel: 0,
    specVersion: SpecVersion.spec2021,
    platform: Platform.phone,
  );

  final scheme = options.build(isDark: false);
  print(colorToHex(scheme.primary)); // #65558F
}
```

## Project layout

```text
bin/monet.dart               Thin CLI entrypoint
lib/monet.dart               Public library exports
lib/src/cli.dart             Command runner and exit-code handling
lib/src/color.dart           Color parsing, HCT, hex/RGB, ANSI swatches
lib/src/options.dart         Variant/spec/contrast/tone parsers
lib/src/scheme_builder.dart  DynamicScheme construction
lib/src/scheme_colors.dart   Color role metadata and Flutter field mapping
lib/src/renderers.dart       Table, JSON, Dart, and CSS renderers
lib/src/commands/            Subcommand implementations
test/                        Unit and in-memory CLI tests
```

## Development

```console
dart analyze
dart test
dart format --output=none --set-exit-if-changed .
```
