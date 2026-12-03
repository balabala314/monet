import 'dart:convert';

import 'package:args/command_runner.dart';
import 'package:libmonet/material_color_utilities.dart';

import '../color.dart';
import 'base_command.dart';

/// Shows hex, RGB, HCT, and contrast information for a color.
final class InfoCommand extends MonetCommand {
  InfoCommand(super.cli) {
    addCommonOptions(noSwatches: true);
    argParser.addOption(
      'format',
      abbr: 'f',
      defaultsTo: 'table',
      allowed: ['table', 'json'],
      help: 'Output format.',
    );
  }

  @override
  String get name => 'info';

  @override
  String get invocation => 'monet info <color> [options]';

  @override
  String get description =>
      'Show hex, RGB, HCT, and contrast information for a color.\n'
      '\n'
      'Examples:\n'
      "  monet info '#6750A4'\n"
      '  monet info purple\n'
      "  monet info 'rgb(103, 80, 164)' --format json";

  @override
  Future<int> run() async {
    final input = singleArgument('color');
    final argb = parseUsage(() => parseColor(input));
    final hct = Hct.fromInt(argb);
    final whiteContrast = _round(Contrast.ratioOfTones(hct.tone, 100));
    final blackContrast = _round(Contrast.ratioOfTones(hct.tone, 0));

    final text = switch (argResults!.option('format')) {
      'table' => _table(argb, hct, whiteContrast, blackContrast),
      'json' => _json(argb, hct, whiteContrast, blackContrast),
      final format => throw UsageException(
        'Unsupported format "$format".',
        usage,
      ),
    };

    return finish(text);
  }

  String _table(int argb, Hct hct, double whiteContrast, double blackContrast) {
    final swatch = useColor ? '  ${ansiSwatch(argb)}' : '';
    return [
      '${'hex'.padRight(11)}${colorToHex(argb)}$swatch',
      '${'argb'.padRight(11)}${colorToArgbLiteral(argb)}',
      '${'rgb'.padRight(11)}${colorToRgb(argb)}',
      '${'hue'.padRight(11)}${hct.hue.toStringAsFixed(2)}°',
      '${'chroma'.padRight(11)}${hct.chroma.toStringAsFixed(2)}',
      '${'tone'.padRight(11)}${hct.tone.toStringAsFixed(2)}',
      '${'lstar'.padRight(11)}${ColorUtils.lstarFromArgb(argb).toStringAsFixed(2)}',
      '${'contrast'.padRight(11)}'
          'white ${whiteContrast.toStringAsFixed(2)}:1 (${_wcag(whiteContrast)}) · '
          'black ${blackContrast.toStringAsFixed(2)}:1 (${_wcag(blackContrast)})',
    ].join('\n');
  }

  String _json(int argb, Hct hct, double whiteContrast, double blackContrast) =>
      const JsonEncoder.withIndent('  ').convert({
        'hex': colorToHex(argb),
        'argb': colorToArgbLiteral(argb),
        'rgb': {
          'red': ColorUtils.redFromArgb(argb),
          'green': ColorUtils.greenFromArgb(argb),
          'blue': ColorUtils.blueFromArgb(argb),
          'alpha': ColorUtils.alphaFromArgb(argb),
        },
        'hct': colorToHctJson(argb),
        'lstar': _round(ColorUtils.lstarFromArgb(argb)),
        'contrast': {
          'white': {'ratio': whiteContrast, 'wcag': _wcag(whiteContrast)},
          'black': {'ratio': blackContrast, 'wcag': _wcag(blackContrast)},
        },
      });
}

String _wcag(double ratio) {
  if (ratio >= 7) return 'AAA';
  if (ratio >= 4.5) return 'AA';
  if (ratio >= 3) return 'AA large';
  return 'fail';
}

double _round(double value) => double.parse(value.toStringAsFixed(2));
