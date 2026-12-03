import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:io/io.dart';

import '../cli_context.dart';

/// Base class for commands that write to the shared CLI context.
abstract class MonetCommand extends Command<int> {
  MonetCommand(this.cli);

  final CliContext cli;

  /// Whether table output may include ANSI escapes and swatches.
  bool get useColor {
    final results = argResults;
    if (results == null) return cli.color;
    if (results.options.contains('no-color') && results.flag('no-color')) {
      return false;
    }
    if (results.options.contains('no-swatches') &&
        results.flag('no-swatches')) {
      return false;
    }
    return cli.color;
  }

  /// Adds options shared by most commands.
  void addCommonOptions({bool output = true, bool noSwatches = false}) {
    argParser.addFlag(
      'no-color',
      negatable: false,
      help: 'Disable ANSI colors.',
    );
    if (noSwatches) {
      argParser.addFlag(
        'no-swatches',
        negatable: false,
        help: 'Hide color swatches in table output.',
      );
    }
    if (output) {
      argParser.addOption(
        'output',
        abbr: 'o',
        valueHelp: 'file',
        help: 'Write output to FILE instead of stdout.',
      );
    }
  }

  /// Returns the single positional argument, or throws a usage error.
  String singleArgument(String label) {
    final rest = argResults!.rest;
    if (rest.length != 1) {
      throw UsageException('Expected exactly one $label argument.', usage);
    }
    return rest.single;
  }

  /// Runs [action], converting [FormatException] into a usage error.
  T parseUsage<T>(T Function() action) {
    try {
      return action();
    } on FormatException catch (error) {
      throw UsageException(error.message, usage);
    }
  }

  /// Writes [content] to stdout or the `--output` file.
  ///
  /// Returns an exit code on failure, or `null` on success.
  int? emitResult(String content) {
    final path = argResults!.option('output');
    final text = content.endsWith('\n') ? content : '$content\n';

    if (path == null) {
      cli.out.write(text);
      return null;
    }

    try {
      final file = File(path);
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      file.writeAsStringSync(text);
      return null;
    } on FileSystemException catch (error) {
      cli.err.writeln('Cannot write "$path": ${error.message}');
      return ExitCode.cantCreate.code;
    }
  }

  /// Writes [content] to stdout or file and returns a process exit code.
  int finish(String content) => emitResult(content) ?? ExitCode.success.code;
}
