import 'env_config.dart';

enum Environment { dev, beta, production }

extension TargetExtension on Environment {
  EnvConfig get buildConfig {
    switch (this) {
      case Environment.dev:
        return EnvConfig(
            environment: Environment.dev,
            appName: 'Shuttle Bus',
            baseUrl: 'baseUrl Dev',);
      case Environment.beta:
        return EnvConfig(
            environment: Environment.beta,
            appName: 'Shuttle Bus [Beta]',
            baseUrl: 'baseUrl Beta',);
      case Environment.production:
        return EnvConfig(
          environment: Environment.production,
          appName: 'Shuttle Bus',
          baseUrl: 'baseUrl Prod',
        );
    }
  }
}
