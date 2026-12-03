import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:args/command_runner.dart';
import 'package:image/image.dart' as img;
import 'package:io/io.dart';
import 'package:libmonet/material_color_utilities.dart';
import 'package:path/path.dart' as p;

import '../color.dart';
import 'base_command.dart';

/// Extracts suitable seed colors from an image.
final class ImageCommand extends MonetCommand {
  ImageCommand(super.cli) {
    addCommonOptions(noSwatches: true);
    argParser
      ..addOption(
        'count',
        abbr: 'n',
        defaultsTo: '6',
        valueHelp: 'n',
        help: 'Number of seed colors to extract (1-32).',
      )
      ..addOption(
        'format',
        abbr: 'f',
        defaultsTo: 'table',
        allowed: ['table', 'json'],
        help: 'Output format.',
      )
      ..addFlag(
        'seed-only',
        negatable: false,
        help: 'Print only the best seed color as #RRGGBB.',
      )
      ..addOption(
        'max-colors',
        defaultsTo: '128',
        valueHelp: 'n',
        help: 'Maximum colors used during quantization (2-256).',
      )
      ..addOption(
        'max-samples',
        defaultsTo: '10000',
        valueHelp: 'n',
        help: 'Maximum pixels sampled from the image.',
      );
  }

  @override
  String get name => 'image';

  @override
  String get invocation => 'monet image <file> [options]';

  @override
  String get description =>
      'Extract suitable seed colors from an image.\n'
      '\n'
      'Examples:\n'
      '  monet image wallpaper.png\n'
      '  monet image wallpaper.png --format json\n'
      '  monet scheme "\$(monet image wallpaper.png --seed-only)"';

  @override
  Future<int> run() async {
    final path = singleArgument('image file');
    final file = File(path);
    if (!file.existsSync()) {
      cli.err.writeln('File not found: $path');
      return ExitCode.noInput.code;
    }

    final count = parseUsage(() => _intInRange('count', 1, 32));
    final maxColors = parseUsage(() => _intInRange('max-colors', 2, 256));
    final maxSamples = parseUsage(
      () => _intInRange('max-samples', 100, 1000000),
    );

    final bytes = _read(file);
    if (bytes == null) return ExitCode.ioError.code;

    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      cli.err.writeln('Could not decode image: $path');
      return ExitCode.data.code;
    }

    final pixels = _samplePixels(decoded, maxSamples);
    if (pixels.isEmpty) {
      cli.err.writeln('Image contains no visible pixels: $path');
      return ExitCode.data.code;
    }

    final quantized = const QuantizerCelebi().quantize(pixels, maxColors);
    final seeds = Score.score(quantized.colorToCount, count);

    if (argResults!.flag('seed-only')) {
      return finish(colorToHex(seeds.first));
    }

    final text = switch (argResults!.option('format')) {
      'table' => _table(path, decoded, pixels.length, seeds),
      'json' => _json(path, decoded, pixels.length, seeds),
      final format => throw UsageException(
        'Unsupported format "$format".',
        usage,
      ),
    };
    return finish(text);
  }

  Uint8List? _read(File file) {
    try {
      return file.readAsBytesSync();
    } on FileSystemException catch (error) {
      cli.err.writeln('Cannot read "${file.path}": ${error.message}');
      return null;
    }
  }

  String _table(
    String path,
    img.Image image,
    int sampleCount,
    List<int> seeds,
  ) {
    final buffer = StringBuffer()
      ..writeln('${'file'.padRight(11)}${p.basename(path)}')
      ..writeln('${'size'.padRight(11)}${image.width}×${image.height}')
      ..writeln('${'sampled'.padRight(11)}$sampleCount pixels')
      ..writeln('${'colors'.padRight(11)}${seeds.length}')
      ..writeln();

    for (var index = 0; index < seeds.length; index++) {
      final argb = seeds[index];
      buffer.writeln(
        '${(index + 1).toString().padLeft(2)}  '
        '${colorToHex(argb)}  '
        '${colorToHct(argb)}'
        '${useColor ? '  ${ansiSwatch(argb)}' : ''}',
      );
    }
    return buffer.toString().trimRight();
  }

  String _json(
    String path,
    img.Image image,
    int sampleCount,
    List<int> seeds,
  ) => const JsonEncoder.withIndent('  ').convert({
    'file': p.basename(path),
    'width': image.width,
    'height': image.height,
    'sampledPixels': sampleCount,
    'seeds': [
      for (final argb in seeds)
        {
          'hex': colorToHex(argb),
          'argb': colorToArgbLiteral(argb),
          'hct': colorToHctJson(argb),
        },
    ],
  });

  int _intInRange(String option, int minimum, int maximum) {
    final input = argResults!.option(option)!;
    final value = int.tryParse(input);
    if (value == null || value < minimum || value > maximum) {
      throw FormatException(
        '--$option must be an integer between $minimum and $maximum '
        '(got "$input").',
      );
    }
    return value;
  }

  List<int> _samplePixels(img.Image image, int maxSamples) {
    final width = image.width;
    final total = width * image.height;
    if (total == 0) return const [];
    final step = total <= maxSamples ? 1 : (total / maxSamples).ceil();
    final pixels = <int>[];
    for (var index = 0; index < total; index += step) {
      final pixel = image.getPixel(index % width, index ~/ width);
      if (pixel.a.toInt() >= 128) {
        pixels.add(
          ColorUtils.argbFromRgb(
            pixel.r.toInt().clamp(0, 255),
            pixel.g.toInt().clamp(0, 255),
            pixel.b.toInt().clamp(0, 255),
          ),
        );
      }
    }
    return pixels;
  }
}
