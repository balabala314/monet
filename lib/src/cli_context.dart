import 'dart:io';

/// Shared state for every command.
final class CliContext {
  const CliContext({required this.out, required this.err, required this.color});

  /// Where normal program output is written.
  final StringSink out;

  /// Where diagnostics and errors are written.
  final StringSink err;

  /// Whether ANSI escapes and color swatches may be emitted.
  final bool color;

  /// Detects whether [sink] is a terminal that supports ANSI color.
  static bool detectColor(StringSink sink) {
    if (!identical(sink, stdout)) return false;
    if (Platform.environment.containsKey('NO_COLOR')) return false;
    try {
      return stdout.hasTerminal && stdout.supportsAnsiEscapes;
    } on Object {
      return false;
    }
  }
}
