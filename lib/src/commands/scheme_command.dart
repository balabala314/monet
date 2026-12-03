import 'package:args/command_runner.dart';
import 'package:libmonet/material_color_utilities.dart';

import '../color.dart';
import '../options.dart';
import '../renderers.dart';
import '../scheme_builder.dart';
import 'base_command.dart';

/// Generates a Material 3 color scheme from a seed color.
final class SchemeCommand extends MonetCommand {
  SchemeCommand(super.cli) {
    addCommonOptions(noSwatches: true);
    argParser
      ..addOption(
        'variant',
        abbr: 'v',
        defaultsTo: 'tonalSpot',
        valueHelp: 'name',
        help: 'Theme variant. One of: ${variantNames.join(', ')}.',
      )
      ..addOption(
        'mode',
        abbr: 'm',
        defaultsTo: 'light',
        allowed: ['light', 'dark', 'both'],
        help: 'Which brightness to generate.',
      )
      ..addOption(
        'contrast',
        abbr: 'c',
        defaultsTo: '0',
        valueHelp: 'level',
        help: 'Contrast level from -1 (minimum) to 1 (maximum).',
      )
      ..addOption(
        'spec',
        abbr: 's',
        defaultsTo: '2021',
        valueHelp: 'year',
        help: 'Material color spec: 2021 or 2025.',
      )
      ..addOption(
        'platform',
        abbr: 'p',
        defaultsTo: 'phone',
        allowed: ['phone', 'watch'],
        help: 'Target platform.',
      )
      ..addOption(
        'format',
        abbr: 'f',
        defaultsTo: 'table',
        allowed: ['table', 'json', 'dart', 'css'],
        help: 'Output format.',
      )
      ..addOption(
        'prefix',
        defaultsTo: 'md-sys-color',
        valueHelp: 'prefix',
        help: 'CSS custom property prefix (used by --format css).',
      );
  }

  @override
  String get name => 'scheme';

  @override
  String get invocation => 'monet scheme <seed> [options]';

  @override
  String get description =>
      'Generate a Material 3 color scheme from a seed color.\n'
      '\n'
      'Examples:\n'
      "  monet scheme '#6750A4'\n"
      "  monet scheme purple --mode both\n"
      "  monet scheme '#6750A4' --variant vibrant --format dart\n"
      "  monet scheme '#6750A4' --format css --output theme.css";

  @override
  Future<int> run() async {
    final seedInput = singleArgument('seed color');
    final options = parseUsage(
      () => SchemeOptions(
        seed: parseColor(seedInput),
        variant: parseVariant(argResults!.option('variant')!),
        contrastLevel: parseContrast(argResults!.option('contrast')!),
        specVersion: parseSpecVersion(argResults!.option('spec')!),
        platform: Platform.values.byName(argResults!.option('platform')!),
      ),
    );
    final mode = ColorMode.values.byName(argResults!.option('mode')!);
    final snapshots = buildSnapshots(options, mode);

    final text = switch (argResults!.option('format')) {
      'table' => renderSchemeTable(
        options: options,
        snapshots: snapshots,
        color: useColor,
      ),
      'json' => renderSchemeJson(options: options, snapshots: snapshots),
      'dart' => renderSchemeDart(options: options, snapshots: snapshots),
      'css' => renderSchemeCss(
        options: options,
        snapshots: snapshots,
        prefix: argResults!.option('prefix')!,
      ),
      final format => throw UsageException(
        'Unsupported format "$format".',
        usage,
      ),
    };

    return finish(text);
  }
}
