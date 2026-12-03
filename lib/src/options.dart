import 'package:libmonet/material_color_utilities.dart';

/// Which brightness schemes a command should produce.
enum ColorMode { light, dark, both }

/// Parses a Material 3 variant name, accepting camel, kebab, snake, and spaced
/// spellings such as `tonalSpot`, `tonal-spot`, and `tonal spot`.
Variant parseVariant(String input) {
  final normalized = input.toLowerCase().replaceAll(RegExp(r'[\s_-]'), '');
  for (final variant in Variant.values) {
    if (variant.name.toLowerCase() == normalized) return variant;
  }
  throw FormatException(
    'Unknown variant "$input". Expected one of: ${variantNames.join(', ')}.',
  );
}

/// Parses a material color spec version (`2021` or `2025`).
SpecVersion parseSpecVersion(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  return switch (digits) {
    '2021' => SpecVersion.spec2021,
    '2025' => SpecVersion.spec2025,
    _ => throw FormatException('Unknown spec "$input". Expected 2021 or 2025.'),
  };
}

/// Parses a contrast level between -1 (minimum) and 1 (maximum).
double parseContrast(String input) {
  const named = <String, double>{
    'min': -1,
    'minimum': -1,
    'low': -0.5,
    'standard': 0,
    'default': 0,
    'medium': 0.5,
    'high': 1,
    'max': 1,
    'maximum': 1,
  };
  final raw = input.trim().toLowerCase();
  final value = named[raw] ?? double.tryParse(raw);
  if (value == null || value.isNaN || value < -1 || value > 1) {
    throw FormatException(
      'Contrast must be a number between -1 and 1 (got "$input").',
    );
  }
  return value;
}

/// Parses a comma-separated list of tonal palette tones.
List<int> parseTones(String input) {
  final tones = <int>[];
  for (final part in input.split(',')) {
    final value = int.tryParse(part.trim());
    if (value == null || value < 0 || value > 100) {
      throw FormatException(
        'Invalid tone "$part". Tones must be integers between 0 and 100.',
      );
    }
    tones.add(value);
  }
  if (tones.isEmpty) {
    throw const FormatException('Provide at least one tone.');
  }
  return tones;
}

/// Human-readable label for a spec version.
String specLabel(SpecVersion version) => switch (version) {
  SpecVersion.spec2021 => '2021',
  SpecVersion.spec2025 => '2025',
};

/// All variant names, suitable for help output.
final List<String> variantNames = [
  for (final variant in Variant.values) variant.name,
];

/// All palette tone steps used by default.
const defaultTones = [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100];
