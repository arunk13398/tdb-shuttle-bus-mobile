import 'package:shuttle_bus/src/core/utils/size_utils.dart';
import 'package:shuttle_bus/src/theme/theme_helper.dart';
import 'package:flutter/material.dart';


class AppDecoration {
  // Fill decorations
  static BoxDecoration get fillErrorContainer => BoxDecoration(
        color: theme.colorScheme.errorContainer,
      );
  static BoxDecoration get fillGray => BoxDecoration(
        color: appTheme.gray100,
      );
  static BoxDecoration get fillGray200 => BoxDecoration(
        color: appTheme.gray200,
      );
  static BoxDecoration get fillGreen => BoxDecoration(
        color: appTheme.green50,
      );
  static BoxDecoration get fillOnPrimary => BoxDecoration(
        color: theme.colorScheme.onPrimary,
      );
  static BoxDecoration get fillOnPrimaryContainer => BoxDecoration(
        color: theme.colorScheme.onPrimaryContainer,
      );
  static BoxDecoration get fillRed => BoxDecoration(
        color: appTheme.red600,
      );

  // Gradient decorations
  static BoxDecoration get gradientIndigoAToPurpleA => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.indigoA700.withOpacity(0.2),
            appTheme.purpleA100.withOpacity(0.2),
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToPurpleA100 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.indigoA700.withOpacity(0.24),
            appTheme.purpleA100.withOpacity(0.24),
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToPurpleA1001 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.indigoA700,
            appTheme.purpleA100,
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToTealA => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.06, 1),
          end: const Alignment(1, 0.04),
          colors: [
            appTheme.indigoA700,
            appTheme.tealA400,
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToTealA400 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.06, 1),
          end: const Alignment(1, 0.04),
          colors: [
            appTheme.indigoA700.withOpacity(0.2),
            appTheme.tealA400.withOpacity(0.2),
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToTealA4001 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.indigoA700.withOpacity(0.24),
            appTheme.tealA400.withOpacity(0.24),
          ],
        ),
      );
  static BoxDecoration get gradientIndigoAToTealA4002 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.indigoA700.withOpacity(0.08),
            appTheme.tealA400.withOpacity(0.08),
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryContainerToAmber => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primaryContainer.withOpacity(1),
            appTheme.amber300,
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryContainerToAmber300 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primaryContainer.withOpacity(0.08),
            appTheme.amber300.withOpacity(0.08),
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryContainerToAmber3001 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primaryContainer,
            appTheme.amber300.withOpacity(0.24),
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryToTealA => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(1, 0),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primary,
            appTheme.tealA70001,
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryToTealA70001 => BoxDecoration(
        border: Border.all(
          color: appTheme.gray100,
          width: 2.h,
          strokeAlign: strokeAlignCenter,
        ),
        gradient: LinearGradient(
          begin: const Alignment(1, 0),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primary,
            appTheme.tealA70001,
          ],
        ),
      );
  static BoxDecoration get gradientGreenZ100ToTealA70001 => BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20.h)),
        gradient: LinearGradient(
          begin: const Alignment(1, 0),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.greenZ100,
            appTheme.tealA70001,
          ],
        ),
      );

  static BoxDecoration get gradientPrimaryToTealA700011 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primary,
            appTheme.tealA70001,
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryToTealA700012 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primary.withOpacity(0.08),
            appTheme.tealA70001.withOpacity(0.08),
          ],
        ),
      );
  static BoxDecoration get gradientPrimaryToTealA700013 => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            theme.colorScheme.primary.withOpacity(0.24),
            appTheme.tealA70001.withOpacity(0.24),
          ],
        ),
      );
  static BoxDecoration get gradientRedToAmber => BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(0.92, 0.08),
          end: const Alignment(0.08, 0.92),
          colors: [
            appTheme.red60001,
            appTheme.amber300,
          ],
        ),
      );

  // Outline decorations
  static BoxDecoration get outline => BoxDecoration(
        color: appTheme.cyan50,
      );
  static BoxDecoration get outlineGray => BoxDecoration(
        color: theme.colorScheme.onPrimaryContainer,
        border: Border.all(
          color: appTheme.gray200,
          width: 1.h,
        ),
      );
  static BoxDecoration get outlineGray200 => BoxDecoration(
        border: Border.all(
          color: appTheme.gray200,
          width: 1.h,
        ),
      );
  static BoxDecoration get outlineGray2001 => BoxDecoration(
        color: theme.colorScheme.onPrimaryContainer,
        border: Border.all(
          color: appTheme.gray200,
          width: 1.h,
        ),
        boxShadow: [
          BoxShadow(
            color: appTheme.teal40011,
            spreadRadius: 2.h,
            blurRadius: 2.h,
            offset: const Offset(
              0,
              4,
            ),
          ),
        ],
      );
  static BoxDecoration get outlineGreenA => BoxDecoration(
        color: appTheme.teal100,
        border: Border.all(
          color: appTheme.greenA100,
          width: 1.h,
        ),
      );
  static BoxDecoration get outlineTeal => const BoxDecoration();
  static BoxDecoration get outlineTeal100 => BoxDecoration(
        color: appTheme.teal100,
        border: Border.all(
          color: appTheme.teal100,
          width: 1.h,
        ),
      );
  static BoxDecoration get outlineTeal40011 => BoxDecoration(
        color: theme.colorScheme.onPrimaryContainer,
        boxShadow: [
          BoxShadow(
            color: appTheme.teal40011,
            spreadRadius: 2.h,
            blurRadius: 2.h,
            offset: const Offset(
              0,
              4,
            ),
          ),
        ],
      );
}

class BorderRadiusStyle {
  // Circle borders
  static BorderRadius get circleBorder125 => BorderRadius.circular(
        125.h,
      );
  static BorderRadius get circleBorder32 => BorderRadius.circular(
        32.h,
      );
  static BorderRadius get circleBorder48 => BorderRadius.circular(
        48.h,
      );
  static BorderRadius get circleBorder8 => BorderRadius.circular(
        8.h,
      );

  // Custom borders
  static BorderRadius get customBorderBL24 => BorderRadius.only(
        topRight: Radius.circular(24.h),
        bottomLeft: Radius.circular(24.h),
        bottomRight: Radius.circular(24.h),
      );
  static BorderRadius get customBorderLR16 => BorderRadius.only(
        topRight: Radius.circular(16.h),
      );
  static BorderRadius get customBorderTL16 => BorderRadius.only(
        topLeft: Radius.circular(16.h),
        bottomLeft: Radius.circular(16.h),
        bottomRight: Radius.circular(16.h),
      );
  static BorderRadius get customBorderTL161 => BorderRadius.vertical(
        top: Radius.circular(16.h),
      );
  static BorderRadius get customBorderTL162 => BorderRadius.only(
        topLeft: Radius.circular(16.h),
      );
  static BorderRadius get customBorderTL163 => BorderRadius.horizontal(
        left: Radius.circular(16.h),
      );
  static BorderRadius get customBorderTL24 => BorderRadius.vertical(
        top: Radius.circular(24.h),
      );

  // Rounded borders
  static BorderRadius get roundedBorder12 => BorderRadius.circular(
        12.h,
      );
  static BorderRadius get roundedBorder16 => BorderRadius.circular(
        16.h,
      );
  static BorderRadius get roundedBorder24 => BorderRadius.circular(
        24.h,
      );
  static BorderRadius get roundedBorder27 => BorderRadius.circular(
        27.h,
      );
  static BorderRadius get roundedBorder35 => BorderRadius.circular(
        35.h,
      );
  static BorderRadius get roundedBorder32 => BorderRadius.circular(
        32.h,
      );
}

double get strokeAlignInside => BorderSide.strokeAlignInside;

double get strokeAlignCenter => BorderSide.strokeAlignCenter;

double get strokeAlignOutside => BorderSide.strokeAlignOutside;
