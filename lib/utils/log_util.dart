import 'dart:developer';
import 'package:rpskindisease/utils/parameters.dart';

void printLog(message, [Object? stackTrace, int? level]) {
  if (Environment.enableLogs) {
    log(
      message.toString(),
      level: level ?? 0,
      stackTrace: stackTrace != null
          ? StackTrace.fromString(stackTrace.toString())
          : null,
    );
  }
}

class AppLogger {
  AppLogger._();

  static const String _reset = '\x1B[0m';
  static const String _blue = '\x1B[34m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _red = '\x1B[31m';
  static const String _cyan = '\x1B[36m';
  static const String _magenta = '\x1B[35m';

  static void info(String message) => _log('INFO', message, _blue);
  static void success(String message) => _log('SUCCESS', message, _green);
  static void warning(String message) => _log('WARNING', message, _yellow);
  static void error(String message, [Object? stackTrace]) =>
      _log('ERROR', message, _red, stackTrace: stackTrace, level: 1000);

  static void api(String message) => _log('API', message, _cyan);
  static void firestore(String message) => _log('FIRESTORE', message, _magenta);

  static void _log(
    String tag,
    String message,
    String color, {
    Object? stackTrace,
    int level = 0,
  }) {
    final String formatted = '$color[$tag] $message$_reset';
    printLog(formatted, stackTrace, level);
  }
}
