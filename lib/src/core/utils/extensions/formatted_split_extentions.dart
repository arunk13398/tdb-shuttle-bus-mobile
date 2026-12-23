import 'package:flex_color_scheme/flex_color_scheme.dart';

extension StringExtension on String {
  String toBetterString() {
    return split('.')
        .last
        .replaceAllMapped(
          RegExp(r'([A-Z])'),
          (match) => ' ${match.group(1)}',
        )
        .trim().capitalize;
  }
}
