import 'package:logger/logger.dart';

import 'environment.dart';

class EnvConfig {
  final String appName;
  final String baseUrl;
  late final Environment environment;
  late final Logger logger;

  EnvConfig({
    required this.appName,
    required this.baseUrl,
    required this.environment,
  }) {
    logger = Logger(
      printer: PrettyPrinter(
          methodCount: 1,
          errorMethodCount: 2,
          lineLength: 3,
          colors: true,
          printEmojis: true,
          printTime: false),
    );
  }
}
