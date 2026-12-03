import 'package:libmonet/material_color_utilities.dart';

import 'options.dart';

/// All inputs needed to build one or more dynamic schemes.
final class SchemeOptions {
  const SchemeOptions({
    required this.seed,
    required this.variant,
    required this.contrastLevel,
    required this.specVersion,
    required this.platform,
  });

  final int seed;
  final Variant variant;
  final double contrastLevel;
  final SpecVersion specVersion;
  final Platform platform;

  /// Builds a scheme for the requested brightness.
  DynamicScheme build({required bool isDark}) =>
      DynamicScheme.fromPalettesOrKeyColors(
        sourceColorHct: Hct.fromInt(seed),
        isDark: isDark,
        variant: variant,
        contrastLevel: contrastLevel,
        specVersion: specVersion,
        platform: platform,
      );
}

/// A built scheme plus the brightness it represents.
final class SchemeSnapshot {
  const SchemeSnapshot({required this.scheme, required this.isDark});

  final DynamicScheme scheme;
  final bool isDark;
}

/// Builds the requested light and/or dark schemes.
List<SchemeSnapshot> buildSnapshots(SchemeOptions options, ColorMode mode) {
  SchemeSnapshot light() =>
      SchemeSnapshot(scheme: options.build(isDark: false), isDark: false);
  SchemeSnapshot dark() =>
      SchemeSnapshot(scheme: options.build(isDark: true), isDark: true);
  return switch (mode) {
    ColorMode.light => [light()],
    ColorMode.dark => [dark()],
    ColorMode.both => [light(), dark()],
  };
}
