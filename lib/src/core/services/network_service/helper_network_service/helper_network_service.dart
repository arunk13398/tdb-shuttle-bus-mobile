import '../../../flavors/build_config.dart';

enum BaseURLType { main,}

String getBaseUrl(BaseURLType type) {
  switch (type) {
    case BaseURLType.main:
      return BuildConfig.instance.config.baseUrl;
    default:
      return BuildConfig.instance.config.baseUrl;
  }
}
