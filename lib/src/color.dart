import 'package:libmonet/material_color_utilities.dart';

/// CSS/Material color names supported by [parseColor].
const _namedColors = <String, int>{
  'black': 0xFF000000,
  'white': 0xFFFFFFFF,
  'silver': 0xFFC0C0C0,
  'gray': 0xFF808080,
  'grey': 0xFF808080,
  'red': 0xFFFF0000,
  'maroon': 0xFF800000,
  'orange': 0xFFFFA500,
  'gold': 0xFFFFD700,
  'yellow': 0xFFFFFF00,
  'olive': 0xFF808000,
  'lime': 0xFF00FF00,
  'green': 0xFF008000,
  'teal': 0xFF008080,
  'cyan': 0xFF00FFFF,
  'aqua': 0xFF00FFFF,
  'blue': 0xFF0000FF,
  'navy': 0xFF000080,
  'indigo': 0xFF4B0082,
  'purple': 0xFF800080,
  'violet': 0xFFEE82EE,
  'magenta': 0xFFFF00FF,
  'fuchsia': 0xFFFF00FF,
  'pink': 0xFFFFC0CB,
  'brown': 0xFFA52A2A,
  'coral': 0xFFFF7F50,
  'tomato': 0xFFFF6347,
  'salmon': 0xFFFA8072,
  'crimson': 0xFFDC143C,
  'deeppurple': 0xFF673AB7,
  'deeporange': 0xFFFF5722,
  'lightblue': 0xFF03A9F4,
  'lightgreen': 0xFF8BC34A,
};

final _rgbPattern = RegExp(
  r'^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$',
);
final _rgbaPattern = RegExp(
  r'^rgba\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})'
  r'\s*,\s*[\d.]+\s*\)$',
);
final _hexPattern = RegExp(r'^[0-9a-f]+$');

/// Parses a color from a hex string, `rgb(...)` function, or a common name.
///
/// Accepted forms include `#RRGGBB`, `RRGGBB`, `#RGB`, `#AARRGGBB`, `0xAARRGGBB`,
/// `rgb(255, 0, 0)`, `rgba(255, 0, 0, 0.5)`, and names such as `purple`.
int parseColor(String input) {
  final raw = input.trim();
  if (raw.isEmpty) {
    throw const FormatException('Color must not be empty.');
  }

  final normalizedName = raw.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  final named = _namedColors[normalizedName];
  if (named != null) return named;

  final rgb =
      _rgbPattern.firstMatch(raw.toLowerCase()) ??
      _rgbaPattern.firstMatch(raw.toLowerCase());
  if (rgb != null) {
    final red = int.parse(rgb.group(1)!);
    final green = int.parse(rgb.group(2)!);
    final blue = int.parse(rgb.group(3)!);
    if (red > 255 || green > 255 || blue > 255) {
      throw FormatException(
        'RGB channels must be between 0 and 255 (got "$input").',
      );
    }
    return ColorUtils.argbFromRgb(red, green, blue);
  }

  var hex = raw.toLowerCase();
  if (hex.startsWith('0x')) {
    hex = hex.substring(2);
  } else if (hex.startsWith('#')) {
    hex = hex.substring(1);
  }

  if (!_hexPattern.hasMatch(hex)) {
    throw FormatException(
      'Invalid color "$input". Use #RRGGBB, #RGB, rgb(r,g,b), or a color name.',
    );
  }

  if (hex.length == 3) {
    hex = hex.split('').map((char) => '$char$char').join();
  }
  if (hex.length == 6) {
    hex = 'ff$hex';
  }
  if (hex.length != 8) {
    throw FormatException(
      'Invalid color "$input". Expected 3, 6, or 8 hex digits.',
    );
  }

  final argb = int.tryParse(hex, radix: 16);
  if (argb == null) {
    throw FormatException('Invalid color "$input".');
  }
  return argb;
}

/// Returns the color as `#RRGGBB`.
String colorToHex(int argb) => StringUtils.hexFromArgb(argb);

/// Returns the color as an ARGB literal, e.g. `0xFF6750A4`.
String colorToArgbLiteral(int argb) =>
    '0x${(argb & 0xFFFFFFFF).toRadixString(16).toUpperCase().padLeft(8, '0')}';

/// Returns the color as `rgb(r, g, b)`.
String colorToRgb(int argb) {
  final red = ColorUtils.redFromArgb(argb);
  final green = ColorUtils.greenFromArgb(argb);
  final blue = ColorUtils.blueFromArgb(argb);
  return 'rgb($red, $green, $blue)';
}

/// Returns the color's HCT coordinates in a compact form.
String colorToHct(int argb) {
  final hct = Hct.fromInt(argb);
  return 'HCT(${hct.hue.round()}, ${hct.chroma.round()}, '
      '${hct.tone.round()})';
}

/// A JSON-friendly representation of a color's HCT coordinates.
Map<String, num> colorToHctJson(int argb) {
  final hct = Hct.fromInt(argb);
  return {
    'hue': _round(hct.hue),
    'chroma': _round(hct.chroma),
    'tone': _round(hct.tone),
  };
}

/// ANSI background swatch using 24-bit color.
String ansiSwatch(int argb) {
  final hct = Hct.fromInt(argb);
  final foreground = hct.tone > 60 ? 30 : 97;
  final red = ColorUtils.redFromArgb(argb);
  final green = ColorUtils.greenFromArgb(argb);
  final blue = ColorUtils.blueFromArgb(argb);
  return '\x1b[48;2;$red;$green;${blue}m\x1b[${foreground}m  \x1b[0m';
}

/// ANSI-colored text rendered on a colored background.
String ansiColorText(int argb, String text) {
  final hct = Hct.fromInt(argb);
  final foreground = hct.tone > 60 ? 30 : 97;
  final red = ColorUtils.redFromArgb(argb);
  final green = ColorUtils.greenFromArgb(argb);
  final blue = ColorUtils.blueFromArgb(argb);
  return '\x1b[48;2;$red;$green;${blue}m\x1b[${foreground}m$text\x1b[0m';
}

/// Rounds a double to two decimal places for stable JSON output.
double _round(double value) => double.parse(value.toStringAsFixed(2));
