import 'package:shuttle_bus/src/core/utils/size_utils.dart';
import 'package:shuttle_bus/src/theme/theme_helper.dart';
import 'package:flutter/material.dart';

class CustomTextStyles {
  // Body text style
  static get bodyLargeGray600 => theme.textTheme.bodyLarge!.copyWith(
        color: appTheme.gray600,
      );
  static get bodyLargeGray70001 => theme.textTheme.bodyLarge!.copyWith(
        color: appTheme.gray70001,
      );
  static get bodyLargeGray800 => theme.textTheme.bodyLarge!.copyWith(
        color: appTheme.gray800,
      );
  static get bodyLargeOnPrimary => theme.textTheme.bodyLarge!.copyWith(
        color: theme.colorScheme.onPrimary,
      );
  static get bodyLargeOnPrimaryContainer => theme.textTheme.bodyLarge!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get bodyLargeff404040 => theme.textTheme.bodyLarge!.copyWith(
        color: const Color(0XFF404040),
      );
  static get bodyLargeff555555 => theme.textTheme.bodyLarge!.copyWith(
        color: const Color(0XFF555555),
      );
  static get bodyMediumGray100 => theme.textTheme.bodyMedium!.copyWith(
        color: appTheme.gray100,
      );
  static get bodyMediumGray600 => theme.textTheme.bodyMedium!.copyWith(
        color: appTheme.gray600,
      );
  static get bodyMediumGray70001 => theme.textTheme.bodyMedium!.copyWith(
        color: appTheme.gray70001,
      );
  static get bodyMediumGray800 => theme.textTheme.bodyMedium!.copyWith(
        color: appTheme.gray800,
      );
  static get bodyMediumHelveticaGray800 =>
      theme.textTheme.bodyMedium!.helvetica.copyWith(
        color: appTheme.gray800,
        fontWeight: FontWeight.w300,
      );
  static get bodyMediumOnError => theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onError,
      );
  static get bodyMediumOnErrorContainer => theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onErrorContainer,
      );
  static get bodyMediumff151515 => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF151515),
      );
  static get bodyMediumff171717 => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF171717),
      );
  static get bodyMediumff2fce4c => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF2FCE4C),
      );
  static get bodyMediumff404040 => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF404040),
      );
  static get bodyMediumff44444f => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF44444F),
      );
  static get bodyMediumff555555 => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF555555),
      );
  static get bodyMediumff808080 => theme.textTheme.bodyMedium!.copyWith(
        color: const Color(0XFF808080),
      );
  // Headline text style
  static get headlineSmallGray800 => theme.textTheme.headlineSmall!.copyWith(
        color: appTheme.gray800,
      );
  static get headlineSmallPrimary => theme.textTheme.headlineSmall!.copyWith(
        color: theme.colorScheme.primary,
      );
  // Label text style
  static get labelLargeGray100 => theme.textTheme.labelLarge!.copyWith(
        color: appTheme.gray100,
      );
  static get labelLargeGray700 =>
      theme.textTheme.labelLarge!.copyWith(color: appTheme.gray700);
  static get labelLargeGray70001 => theme.textTheme.labelLarge!.copyWith(
        color: appTheme.gray70001,
      );
  static get labelLargeOnPrimary => theme.textTheme.labelLarge!.copyWith(
        color: theme.colorScheme.onPrimary,
        fontWeight: FontWeight.w700,
      );
  static get labelLargeOnPrimaryContainer =>
      theme.textTheme.labelLarge!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get labelLargeOnPrimaryContainerBold =>
      theme.textTheme.labelLarge!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      );
  static get labelLargePrimary => theme.textTheme.labelLarge!.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w700,
      );
  static get labelLargeRed600 => theme.textTheme.labelLarge!.copyWith(
        color: appTheme.red600,
        fontWeight: FontWeight.w700,
      );
  static get labelLargeTealA700 => theme.textTheme.labelLarge!.copyWith(
        color: appTheme.tealA700,
        fontWeight: FontWeight.w700,
      );
  static get labelLargeff0fc1b8 => theme.textTheme.labelLarge!.copyWith(
        color: const Color(0XFF0FC1B8),
      );
  static get labelLargeff555555 => theme.textTheme.labelLarge!.copyWith(
        color: const Color(0XFF555555),
      );
  static get labelMediumBold => theme.textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w700,
      );
  static get labelMediumGray500 => theme.textTheme.labelMedium!.copyWith(
        color: appTheme.gray500,
      );
  static get labelMediumGray700 => theme.textTheme.labelMedium!.copyWith(
        color: appTheme.gray700,
      );
  static get labelMediumOnPrimary => theme.textTheme.labelMedium!.copyWith(
        color: theme.colorScheme.onPrimary,
      );
  static get labelMediumOnPrimaryContainer =>
      theme.textTheme.labelMedium!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get labelDisplayMediumOnPrimaryContainer =>
      theme.textTheme.displayMedium!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get labelMediumPrimary => theme.textTheme.labelMedium!.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w700,
      );
  static get labelMediumSecondaryContainer =>
      theme.textTheme.labelMedium!.copyWith(
        color: theme.colorScheme.secondaryContainer,
      );
  static get labelMediumff6a6a6a => theme.textTheme.labelMedium!.copyWith(
        color: const Color(0XFF6A6A6A),
      );
  static get labelMediumff6a6a6aBold => theme.textTheme.labelMedium!.copyWith(
        color: const Color(0XFF6A6A6A),
        fontWeight: FontWeight.w700,
      );
  // Title text style
  static get titleMedium18 => theme.textTheme.titleMedium!.copyWith(
        fontSize: 18.fSize,
      );
  static get titleMediumGray100 => theme.textTheme.titleMedium!.copyWith(
        color: appTheme.gray100,
      );
  static get titleMediumGray700 => theme.textTheme.titleMedium!.copyWith(
        color: appTheme.gray700,
      );
  static get titleMediumGray800 => theme.textTheme.titleMedium!.copyWith(
        color: appTheme.gray800,
        fontSize: 18.fSize,
      );
  static get titleMediumOnPrimaryContainer =>
      theme.textTheme.titleMedium!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
        fontSize: 18.fSize,
      );
  static get titleMediumOnPrimaryContainer_1 =>
      theme.textTheme.titleMedium!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get titleMediumOnPrimaryContainer_2 =>
      theme.textTheme.titleMedium!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get titleMediumPrimary => theme.textTheme.titleMedium!.copyWith(
        color: theme.colorScheme.primary,
      );
  static get titleMediumff404040 => theme.textTheme.titleMedium!.copyWith(
        color: const Color(0XFF404040),
      );
  static get titleMediumff555555 => theme.textTheme.titleMedium!.copyWith(
        color: const Color(0XFF555555),
      );
  static get titleSmallGray100 => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.gray100,
      );
  static get titleSmallGray700 => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.gray700,
      );
  static get titleSmallGray800 => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.gray800,
      );
  static get titleSmallGray800_1 => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.gray800,
      );
  static get titleSmallOnPrimaryContainer =>
      theme.textTheme.titleSmall!.copyWith(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static get titleSmallPrimary => theme.textTheme.titleSmall!.copyWith(
        color: theme.colorScheme.primary,
      );
  static get titleMediumTealA700 => theme.textTheme.titleMedium!.copyWith(
        color: appTheme.tealA700,
      );
  static get titleSmallTealA700 => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.tealA700,
      );
  static get titleSmall_1 => theme.textTheme.titleSmall!;
  static get titleSmallff15a19a => theme.textTheme.titleSmall!.copyWith(
        color: const Color(0XFF15A19A),
        fontWeight: FontWeight.w500,
      );
  static get titleSmallff171717 => theme.textTheme.titleSmall!.copyWith(
        color: const Color(0XFF171717),
      );
  static get titleSmallff1a50ff => theme.textTheme.titleSmall!.copyWith(
        color: const Color(0XFF1A50FF),
      );
  static get titleSmallff2fce4c => theme.textTheme.titleSmall!.copyWith(
        color: appTheme.tealA70001,
      );
  static get titleSmallff44444f => theme.textTheme.titleSmall!.copyWith(
        color: const Color(0XFF44444F),
      );
}

extension on TextStyle {
  TextStyle get satoshi {
    return copyWith(
      fontFamily: 'Satoshi',
    );
  }

  TextStyle get helvetica {
    return copyWith(
      fontFamily: 'Helvetica',
    );
  }
}
