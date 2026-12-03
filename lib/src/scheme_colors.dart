import 'package:libmonet/material_color_utilities.dart';

/// One named color role in a [DynamicScheme].
final class SchemeColor {
  const SchemeColor(this.name, this.group, this.getter);

  final String name;
  final String group;
  final int Function(DynamicScheme scheme) getter;
}

/// Every dynamic color exposed by [DynamicScheme], in a stable display order.
final List<SchemeColor> allSchemeColors = [
  // Palette keys.
  SchemeColor(
    'primaryPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.primaryPaletteKeyColor,
  ),
  SchemeColor(
    'secondaryPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.secondaryPaletteKeyColor,
  ),
  SchemeColor(
    'tertiaryPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.tertiaryPaletteKeyColor,
  ),
  SchemeColor(
    'neutralPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.neutralPaletteKeyColor,
  ),
  SchemeColor(
    'neutralVariantPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.neutralVariantPaletteKeyColor,
  ),
  SchemeColor(
    'errorPaletteKeyColor',
    'Palette keys',
    (scheme) => scheme.errorPaletteKeyColor,
  ),

  // Surfaces.
  SchemeColor('background', 'Surfaces', (scheme) => scheme.background),
  SchemeColor('onBackground', 'Surfaces', (scheme) => scheme.onBackground),
  SchemeColor('surface', 'Surfaces', (scheme) => scheme.surface),
  SchemeColor('surfaceDim', 'Surfaces', (scheme) => scheme.surfaceDim),
  SchemeColor('surfaceBright', 'Surfaces', (scheme) => scheme.surfaceBright),
  SchemeColor(
    'surfaceContainerLowest',
    'Surfaces',
    (scheme) => scheme.surfaceContainerLowest,
  ),
  SchemeColor(
    'surfaceContainerLow',
    'Surfaces',
    (scheme) => scheme.surfaceContainerLow,
  ),
  SchemeColor(
    'surfaceContainer',
    'Surfaces',
    (scheme) => scheme.surfaceContainer,
  ),
  SchemeColor(
    'surfaceContainerHigh',
    'Surfaces',
    (scheme) => scheme.surfaceContainerHigh,
  ),
  SchemeColor(
    'surfaceContainerHighest',
    'Surfaces',
    (scheme) => scheme.surfaceContainerHighest,
  ),
  SchemeColor('onSurface', 'Surfaces', (scheme) => scheme.onSurface),
  SchemeColor('surfaceVariant', 'Surfaces', (scheme) => scheme.surfaceVariant),
  SchemeColor(
    'onSurfaceVariant',
    'Surfaces',
    (scheme) => scheme.onSurfaceVariant,
  ),
  SchemeColor('outline', 'Surfaces', (scheme) => scheme.outline),
  SchemeColor('outlineVariant', 'Surfaces', (scheme) => scheme.outlineVariant),
  SchemeColor('inverseSurface', 'Surfaces', (scheme) => scheme.inverseSurface),
  SchemeColor(
    'inverseOnSurface',
    'Surfaces',
    (scheme) => scheme.inverseOnSurface,
  ),
  SchemeColor('shadow', 'Surfaces', (scheme) => scheme.shadow),
  SchemeColor('scrim', 'Surfaces', (scheme) => scheme.scrim),
  SchemeColor('surfaceTint', 'Surfaces', (scheme) => scheme.surfaceTint),

  // Primary.
  SchemeColor('primary', 'Primary', (scheme) => scheme.primary),
  SchemeColor('primaryDim', 'Primary', (scheme) => scheme.primaryDim),
  SchemeColor('onPrimary', 'Primary', (scheme) => scheme.onPrimary),
  SchemeColor(
    'primaryContainer',
    'Primary',
    (scheme) => scheme.primaryContainer,
  ),
  SchemeColor(
    'onPrimaryContainer',
    'Primary',
    (scheme) => scheme.onPrimaryContainer,
  ),
  SchemeColor('primaryFixed', 'Primary', (scheme) => scheme.primaryFixed),
  SchemeColor('primaryFixedDim', 'Primary', (scheme) => scheme.primaryFixedDim),
  SchemeColor('onPrimaryFixed', 'Primary', (scheme) => scheme.onPrimaryFixed),
  SchemeColor(
    'onPrimaryFixedVariant',
    'Primary',
    (scheme) => scheme.onPrimaryFixedVariant,
  ),
  SchemeColor('inversePrimary', 'Primary', (scheme) => scheme.inversePrimary),

  // Secondary.
  SchemeColor('secondary', 'Secondary', (scheme) => scheme.secondary),
  SchemeColor('secondaryDim', 'Secondary', (scheme) => scheme.secondaryDim),
  SchemeColor('onSecondary', 'Secondary', (scheme) => scheme.onSecondary),
  SchemeColor(
    'secondaryContainer',
    'Secondary',
    (scheme) => scheme.secondaryContainer,
  ),
  SchemeColor(
    'onSecondaryContainer',
    'Secondary',
    (scheme) => scheme.onSecondaryContainer,
  ),
  SchemeColor('secondaryFixed', 'Secondary', (scheme) => scheme.secondaryFixed),
  SchemeColor(
    'secondaryFixedDim',
    'Secondary',
    (scheme) => scheme.secondaryFixedDim,
  ),
  SchemeColor(
    'onSecondaryFixed',
    'Secondary',
    (scheme) => scheme.onSecondaryFixed,
  ),
  SchemeColor(
    'onSecondaryFixedVariant',
    'Secondary',
    (scheme) => scheme.onSecondaryFixedVariant,
  ),

  // Tertiary.
  SchemeColor('tertiary', 'Tertiary', (scheme) => scheme.tertiary),
  SchemeColor('tertiaryDim', 'Tertiary', (scheme) => scheme.tertiaryDim),
  SchemeColor('onTertiary', 'Tertiary', (scheme) => scheme.onTertiary),
  SchemeColor(
    'tertiaryContainer',
    'Tertiary',
    (scheme) => scheme.tertiaryContainer,
  ),
  SchemeColor(
    'onTertiaryContainer',
    'Tertiary',
    (scheme) => scheme.onTertiaryContainer,
  ),
  SchemeColor('tertiaryFixed', 'Tertiary', (scheme) => scheme.tertiaryFixed),
  SchemeColor(
    'tertiaryFixedDim',
    'Tertiary',
    (scheme) => scheme.tertiaryFixedDim,
  ),
  SchemeColor(
    'onTertiaryFixed',
    'Tertiary',
    (scheme) => scheme.onTertiaryFixed,
  ),
  SchemeColor(
    'onTertiaryFixedVariant',
    'Tertiary',
    (scheme) => scheme.onTertiaryFixedVariant,
  ),

  // Error.
  SchemeColor('error', 'Error', (scheme) => scheme.error),
  SchemeColor('errorDim', 'Error', (scheme) => scheme.errorDim),
  SchemeColor('onError', 'Error', (scheme) => scheme.onError),
  SchemeColor('errorContainer', 'Error', (scheme) => scheme.errorContainer),
  SchemeColor('onErrorContainer', 'Error', (scheme) => scheme.onErrorContainer),

  // Utilities.
  SchemeColor(
    'controlActivated',
    'Utilities',
    (scheme) => scheme.controlActivated,
  ),
  SchemeColor('controlNormal', 'Utilities', (scheme) => scheme.controlNormal),
  SchemeColor(
    'controlHighlight',
    'Utilities',
    (scheme) => scheme.controlHighlight,
  ),
  SchemeColor(
    'textPrimaryInverse',
    'Utilities',
    (scheme) => scheme.textPrimaryInverse,
  ),
  SchemeColor(
    'textSecondaryAndTertiaryInverse',
    'Utilities',
    (scheme) => scheme.textSecondaryAndTertiaryInverse,
  ),
  SchemeColor(
    'textPrimaryInverseDisableOnly',
    'Utilities',
    (scheme) => scheme.textPrimaryInverseDisableOnly,
  ),
  SchemeColor(
    'textSecondaryAndTertiaryInverseDisabled',
    'Utilities',
    (scheme) => scheme.textSecondaryAndTertiaryInverseDisabled,
  ),
  SchemeColor(
    'textHintInverse',
    'Utilities',
    (scheme) => scheme.textHintInverse,
  ),
];

/// Scheme color names keyed to their getters.
final Map<String, int Function(DynamicScheme)> schemeColorGetters = {
  for (final color in allSchemeColors) color.name: color.getter,
};

/// Scheme groups in display order.
final List<String> schemeGroups = {
  for (final color in allSchemeColors) color.group,
}.toList();

/// Tonal palette names keyed to their getters.
final Map<String, TonalPalette Function(DynamicScheme)> paletteGetters = {
  'primary': (scheme) => scheme.primaryPalette,
  'secondary': (scheme) => scheme.secondaryPalette,
  'tertiary': (scheme) => scheme.tertiaryPalette,
  'neutral': (scheme) => scheme.neutralPalette,
  'neutralVariant': (scheme) => scheme.neutralVariantPalette,
  'error': (scheme) => scheme.errorPalette,
};

/// Flutter [ColorScheme] fields mapped to dynamic scheme color names.
const dartColorSchemeFields = <String, String>{
  'primary': 'primary',
  'onPrimary': 'onPrimary',
  'primaryContainer': 'primaryContainer',
  'onPrimaryContainer': 'onPrimaryContainer',
  'secondary': 'secondary',
  'onSecondary': 'onSecondary',
  'secondaryContainer': 'secondaryContainer',
  'onSecondaryContainer': 'onSecondaryContainer',
  'tertiary': 'tertiary',
  'onTertiary': 'onTertiary',
  'tertiaryContainer': 'tertiaryContainer',
  'onTertiaryContainer': 'onTertiaryContainer',
  'error': 'error',
  'onError': 'onError',
  'errorContainer': 'errorContainer',
  'onErrorContainer': 'onErrorContainer',
  'surface': 'surface',
  'onSurface': 'onSurface',
  'surfaceDim': 'surfaceDim',
  'surfaceBright': 'surfaceBright',
  'surfaceContainerLowest': 'surfaceContainerLowest',
  'surfaceContainerLow': 'surfaceContainerLow',
  'surfaceContainer': 'surfaceContainer',
  'surfaceContainerHigh': 'surfaceContainerHigh',
  'surfaceContainerHighest': 'surfaceContainerHighest',
  'onSurfaceVariant': 'onSurfaceVariant',
  'outline': 'outline',
  'outlineVariant': 'outlineVariant',
  'shadow': 'shadow',
  'scrim': 'scrim',
  'inverseSurface': 'inverseSurface',
  'onInverseSurface': 'inverseOnSurface',
  'inversePrimary': 'inversePrimary',
  'surfaceTint': 'surfaceTint',
  'primaryFixed': 'primaryFixed',
  'primaryFixedDim': 'primaryFixedDim',
  'onPrimaryFixed': 'onPrimaryFixed',
  'onPrimaryFixedVariant': 'onPrimaryFixedVariant',
  'secondaryFixed': 'secondaryFixed',
  'secondaryFixedDim': 'secondaryFixedDim',
  'onSecondaryFixed': 'onSecondaryFixed',
  'onSecondaryFixedVariant': 'onSecondaryFixedVariant',
  'tertiaryFixed': 'tertiaryFixed',
  'tertiaryFixedDim': 'tertiaryFixedDim',
  'onTertiaryFixed': 'onTertiaryFixed',
  'onTertiaryFixedVariant': 'onTertiaryFixedVariant',
};

/// Converts `onPrimaryContainer` to `on-primary-container`.
String kebabCase(String camelCase) => camelCase.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '-${match.group(0)!.toLowerCase()}',
);
