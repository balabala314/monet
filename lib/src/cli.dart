import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:io/io.dart';

import 'cli_context.dart';
import 'commands/image_command.dart';
import 'commands/info_command.dart';
import 'commands/palette_command.dart';
import 'commands/scheme_command.dart';
import 'version.dart';

/// Runs the `monet` command line interface.
///
/// [out] and [err] default to stdout and stderr. Supplying [color] forces
/// ANSI output on or off; otherwise it is detected from [out].
Future<int> runCli(
  List<String> args, {
  StringSink? out,
  StringSink? err,
  bool? color,
}) async {
  final outSink = out ?? stdout;
  final errSink = err ?? stderr;
  final context = CliContext(
    out: outSink,
    err: errSink,
    color: color ?? CliContext.detectColor(outSink),
  );

  final runner =
      CommandRunner<int>(
          'monet',
          'Generate Material 3 color schemes from seed colors and images.',
        )
        ..argParser.addFlag(
          'version',
          abbr: 'V',
          negatable: false,
          help: 'Print the monet version.',
        )
        ..addCommand(SchemeCommand(context))
        ..addCommand(PaletteCommand(context))
        ..addCommand(InfoCommand(context))
        ..addCommand(ImageCommand(context));

  if (args.length == 1 && (args.single == '--version' || args.single == '-V')) {
    outSink.writeln('monet $packageVersion');
    return ExitCode.success.code;
  }

  try {
    final result = await runner.run(args);
    return result ?? ExitCode.success.code;
  } on UsageException catch (error) {
    errSink
      ..writeln(error.message)
      ..writeln(error.usage);
    return ExitCode.usage.code;
  }
}
