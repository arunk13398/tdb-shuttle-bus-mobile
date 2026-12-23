import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_text_theme.dart';

BoxDecoration customDecorationMain(
  BuildContext context, {
  double borderRadius = 25,
  Color? backgroundColor,
  Color? borderColor,
  double borderWidth = 1.0,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    color: backgroundColor ??
        Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
    border: Border.all(
      color: borderColor ??
          Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
      width: borderWidth,
    ),
  );
}

BoxDecoration customDecorationSub(
  BuildContext context, {
  double borderRadius = 20,
  Color? backgroundColor,
  Color? borderColor,
  double borderWidth = 1.0,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    color: backgroundColor ??
        Theme.of(context).colorScheme.primary.withOpacity(0.1),
    border: Border.all(
      color:
          borderColor ?? Theme.of(context).colorScheme.primary.withOpacity(0.1),
      width: borderWidth,
    ),
  );
}

OutlineInputBorder customOutlineBorderForm({
  Color? borderColor,
  double borderRadius = 15.0,
  double borderWidth = 1.0,
}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(borderRadius),
    borderSide: BorderSide(
      color: borderColor ?? Colors.grey,
      width: borderWidth,
    ),
  );
}

// add new patient
class CommonDecorations {
  static BoxDecoration whiteBoxDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
    );
  }

  static BoxDecoration boxDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
    );
  }

  static BoxDecoration iconButtonDecoration(BuildContext context) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(60),
      color: Theme.of(context).colorScheme.primary,
    );
  }

  static OutlineInputBorder inputBorder(BuildContext context) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.surface,
      ),
    );
  }

  static OutlineInputBorder inputBorder2(BuildContext context) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
      ),
    );
  }

  static InputDecoration inputDecoration(BuildContext context,
      {String? hintText,Widget? suffixIcon,}) {
    return InputDecoration(
      border: inputBorder(context),
      focusedBorder: inputBorder(context),
      enabledBorder: inputBorder(context),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintText: hintText,
      hintStyle: AppTextTheme().caption.copyWith(color: Colors.grey),
      errorStyle:  TextStyle(height: 1.2,),
      suffixIcon: suffixIcon,
    );
  }

  static InputDecoration inputDecorationSec(BuildContext context,
      {String? hintText}) {
    return InputDecoration(
      border: inputBorder2(context),
      focusedBorder: inputBorder2(context),
      enabledBorder: inputBorder2(context),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintText: hintText,
      hintStyle: AppTextTheme().bodySmall.copyWith(color: Colors.grey),
    );
  }

  static BoxDecoration dropdownBoxDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(
        color: Theme.of(context).colorScheme.surface,
      ),
    );
  }

  static InputDecorationTheme inputDecorationTheme(BuildContext context) {
    return InputDecorationTheme(
      fillColor: Theme.of(context).colorScheme.surface,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: Colors.green,
          width: 2.0,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary.withAlpha(40),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 0.5,
        ),
      ),
    );
  }

  static InputDecorationTheme inputDecorationThemeOneSide(
      BuildContext context) {
    return InputDecorationTheme(
      fillColor: Theme.of(context).colorScheme.surface,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          bottomLeft: Radius.circular(15),
        ),
        borderSide: const BorderSide(
          color: Colors.green,
          width: 2.0,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          bottomLeft: Radius.circular(15),
        ),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          bottomLeft: Radius.circular(15),
        ),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 0.5,
        ),
      ),
    );
  }
}

class DropdownDecorations {
  static InputDecoration dropdownSearchDecoration(BuildContext context,
      {String? hintText}) {
    return InputDecoration(
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      hintText: hintText,
      hintStyle:  AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      labelStyle:  AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      helperStyle: AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
    );
  }

  static InputDecoration searchFieldDecoration(BuildContext context,
      {String? labelText}) {
    return InputDecoration(
      filled: true,
      fillColor: Theme.of(context).colorScheme.surface,
      labelText: labelText,
      hintStyle:  AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      labelStyle:  AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      helperStyle: AppTextTheme().caption.copyWith(
        overflow: TextOverflow.ellipsis,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1.0,
        ),
      ),
    );
  }

  static BoxDecoration dropdownContainerDecoration(BuildContext context) {
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(15),
    );
  }
}
