import 'package:args/command_runner.dart';
import 'package:libmonet/material_color_utilities.dart';

import '../color.dart';
import '../options.dart';
import '../renderers.dart';
import '../scheme_builder.dart';
import 'base_command.dart';

/// Prints the tonal palettes behind a Material 3 scheme.
final class PaletteCommand extends MonetCommand {
  PaletteCommand(super.cli) {
    addCommonOptions(noSwatches: true);
    argParser
      ..addOption(
        'tones',
        abbr: 't',
        defaultsTo: defaultTones.join(','),
        valueHelp: 'list',
        help: 'Comma-separated tones between 0 and 100.',
      )
      ..addOption(
        'variant',
        abbr: 'v',
        defaultsTo: 'tonalSpot',
        valueHelp: 'name',
        help: 'Theme variant. One of: ${variantNames.join(', ')}.',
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
        allowed: ['table', 'json', 'css'],
        help: 'Output format.',
      );
  }

  @override
  String get name => 'palette';

  @override
  String get invocation => 'monet palette <seed> [options]';

  @override
  String get description =>
      'Print the tonal palettes behind a Material 3 scheme.\n'
      '\n'
      'Examples:\n'
      "  monet palette '#6750A4'\n"
      "  monet palette '#6750A4' --tones 0,20,40,60,80,100\n"
      "  monet palette '#6750A4' --format css --output palette.css";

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
    final tones = parseUsage(() => parseTones(argResults!.option('tones')!));

    final text = switch (argResults!.option('format')) {
      'table' => renderPaletteTable(
        options: options,
        tones: tones,
        color: useColor,
      ),
      'json' => renderPaletteJson(options: options, tones: tones),
      'css' => renderPaletteCss(options: options, tones: tones),
      final format => throw UsageException(
        'Unsupported format "$format".',
        usage,
      ),
    };

    return finish(text);
  }
}
