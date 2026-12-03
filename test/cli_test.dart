import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:monet/src/cli.dart';
import 'package:test/test.dart';

typedef CliResult = ({int code, String out, String err});

Future<CliResult> run(List<String> args) async {
  final out = StringBuffer();
  final err = StringBuffer();
  final code = await runCli(args, out: out, err: err, color: false);
  return (code: code, out: out.toString(), err: err.toString());
}

void main() {
  group('scheme', () {
    test('renders JSON with light and dark schemes', () async {
      final result = await run([
        'scheme',
        '#6750A4',
        '--mode',
        'both',
        '--format',
        'json',
      ]);

      expect(result.code, 0);
      expect(result.err, isEmpty);

      final data = jsonDecode(result.out) as Map<String, dynamic>;
      expect(data['variant'], 'tonalSpot');
      expect(data['spec'], '2021');
      expect(data['platform'], 'phone');

      final schemes = data['schemes'] as Map<String, dynamic>;
      expect(schemes.keys, containsAll(['light', 'dark']));

      final light = schemes['light'] as Map<String, dynamic>;
      expect(light, hasLength(68));
      expect(light['primary'], matches(RegExp(r'^#[0-9A-F]{6}$')));
      expect(light['inverseOnSurface'], isNotNull);
    });

    test('renders Flutter ColorScheme code', () async {
      final result = await run(['scheme', '#6750A4', '--format', 'dart']);

      expect(result.code, 0);
      expect(
        result.out,
        contains('const ColorScheme colorScheme = ColorScheme('),
      );
      expect(result.out, contains('brightness: Brightness.light,'));
      expect(result.out, contains('onInverseSurface: Color(0x'));
      expect(result.out, contains('// seed: #6750A4 · variant: tonalSpot'));
    });

    test('renders CSS custom properties', () async {
      final result = await run([
        'scheme',
        'purple',
        '--mode',
        'both',
        '--format',
        'css',
      ]);

      expect(result.code, 0);
      expect(result.out, contains(':root {'));
      expect(result.out, contains('@media (prefers-color-scheme: dark)'));
      expect(result.out, contains('--md-sys-color-on-primary-container: #'));
    });

    test('rejects invalid colors with a usage error', () async {
      final result = await run(['scheme', 'not-a-color']);

      expect(result.code, 64);
      expect(result.out, isEmpty);
      expect(result.err, contains('Invalid color'));
    });

    test('rejects unknown variants', () async {
      final result = await run(['scheme', '#6750A4', '--variant', 'nope']);

      expect(result.code, 64);
      expect(result.err, contains('Unknown variant'));
    });

    test('writes output to a file', () async {
      final temp = Directory.systemTemp.createTempSync('monet_output_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File('${temp.path}/theme.css');

      final result = await run([
        'scheme',
        '#6750A4',
        '--format',
        'css',
        '--output',
        file.path,
      ]);

      expect(result.code, 0);
      expect(result.out, isEmpty);
      expect(file.readAsStringSync(), contains(':root {'));
    });
  });

  group('palette', () {
    test('renders palette JSON', () async {
      final result = await run([
        'palette',
        '#6750A4',
        '--tones',
        '0,50,100',
        '--format',
        'json',
      ]);

      expect(result.code, 0);
      final data = jsonDecode(result.out) as Map<String, dynamic>;
      final palettes = data['palettes'] as Map<String, dynamic>;

      expect(
        palettes.keys,
        containsAll([
          'primary',
          'secondary',
          'tertiary',
          'neutral',
          'neutralVariant',
          'error',
        ]),
      );
      final primary = palettes['primary'] as Map<String, dynamic>;
      final tones = primary['tones'] as Map<String, dynamic>;
      expect(tones.keys, ['0', '50', '100']);
      expect(tones['0'], '#000000');
      expect(tones['100'], '#FFFFFF');
    });

    test('renders a table by default', () async {
      final result = await run(['palette', '#6750A4']);

      expect(result.code, 0);
      expect(result.out, contains('tone'));
      expect(result.out, contains('neutral-var'));
      expect(result.out, contains('#6750A4'));
    });
  });

  group('info', () {
    test('reports HCT and contrast for a color', () async {
      final result = await run(['info', 'red', '--format', 'json']);

      expect(result.code, 0);
      final data = jsonDecode(result.out) as Map<String, dynamic>;
      expect(data['hex'], '#FF0000');
      expect(data['rgb'], {'red': 255, 'green': 0, 'blue': 0, 'alpha': 255});
      final hct = data['hct'] as Map<String, dynamic>;
      expect(hct['hue'] as num, closeTo(27.4, 1));
      expect(data['contrast'], isA<Map<String, dynamic>>());
    });
  });

  group('image', () {
    late Directory temp;
    late File imageFile;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('monet_test_');
      final image = img.Image(width: 16, height: 16);
      img.fill(image, color: img.ColorRgb8(80, 120, 200));
      imageFile = File('${temp.path}/solid.png')
        ..writeAsBytesSync(img.encodePng(image));
    });

    tearDown(() {
      temp.deleteSync(recursive: true);
    });

    test('extracts a seed color from an image', () async {
      final result = await run(['image', imageFile.path, '--format', 'json']);

      expect(result.code, 0);
      final data = jsonDecode(result.out) as Map<String, dynamic>;
      expect(data['file'], 'solid.png');
      expect(data['sampledPixels'], 256);

      final seeds = data['seeds'] as List<dynamic>;
      expect(seeds, isNotEmpty);
      expect(
        (seeds.first as Map<String, dynamic>)['hex'],
        matches(RegExp(r'^#[0-9A-F]{6}$')),
      );
    });

    test('--seed-only prints one hex color', () async {
      final result = await run(['image', imageFile.path, '--seed-only']);

      expect(result.code, 0);
      expect(result.out.trim(), matches(RegExp(r'^#[0-9A-F]{6}$')));
    });

    test('missing files report a no-input exit code', () async {
      final result = await run(['image', '${temp.path}/missing.png']);

      expect(result.code, 66);
      expect(result.err, contains('File not found'));
    });
  });

  test('--version prints the package version', () async {
    final result = await run(['--version']);

    expect(result.code, 0);
    expect(result.out, matches(RegExp(r'^monet \d+\.\d+\.\d+\n$')));
  });
}
