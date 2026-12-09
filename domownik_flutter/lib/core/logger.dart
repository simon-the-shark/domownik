import "package:flutter/foundation.dart";
import "package:talker_flutter/talker_flutter.dart";

/// The only logger in the app. Never log personal data (emails, tokens, user content).
///
/// Plain lines, no ANSI colours and no box: Talker's default on iOS sends each log as one multi-line
/// `developer.log`, which the `serverpod start` TUI cuts to its first line (`┌───…`).
final appLogger = TalkerFlutter.init(
  logger: TalkerLogger(
    formatter: const ColoredLoggerFormatter(),
    settings: TalkerLoggerSettings(enableColors: false),
    output: _printLines,
  ),
);

// The logger's own sink: the one place allowed to print.
void _printLines(String message) => message.split("\n").forEach(debugPrint);
