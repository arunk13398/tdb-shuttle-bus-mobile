import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/shared_pref_service/pref_utils.dart';
import '../../../core/services/shared_pref_service/sharedPrefKeys.dart';
import '../../../core/utils/extensions/formatted_split_extentions.dart';
import '../../../localization/app_localization.dart';
import '../../../widgets/buttons/theme_mode_color_widget.dart';
import 'bloc/settings_bloc.dart';

// Future<void> selectLanguage(BuildContext context, String language) async {
//   final selectedLanguage = language;
//   return showModalBottomSheet<void>(
//     sheetAnimationStyle: AnimationStyle(curve: Curves.bounceIn),
//     backgroundColor: Theme.of(context).colorScheme.surface,
//     elevation: 4,
//     context: context,
//     builder: (BuildContext context) {
//       return SizedBox(
//         width: double.infinity,
//         child: Padding(
//           padding: const EdgeInsets.all(15),
//           child: ListView(
//             shrinkWrap: true,
//             children: [
//               Gap.a24,
//               Center(
//                   child: Text('language'.tr(context),
//                       style: AppTextTheme().bodyBold.copyWith(
//                           color: Theme.of(context).colorScheme.primary))),
//               Gap.a24,
//               SizedBox(
//                 height: 150,
//                 width: 150,
//                 child: CustomImageView(
//                   fit: BoxFit.contain,
//                   imagePath: ImageConstant.language,
//                 ),
//               ),
//               Gap.a8,
//               Center(child: Text('preferred_language'.tr(context))),
//               Gap.a24,
//               Row(
//                 children: [
//                   Expanded(
//                       child: GestureDetector(
//                         onTap: (){
//                                   BlocProvider.of<SettingsBloc>(context)
//                                       .add(const ToggleLanguage(Locale('en', 'US')));
//                                   Navigator.of(context).pop();
//                         },
//                         child: DecoratedBox(
//                           decoration: selectedLanguage == 'en'
//                               ? customDecorationMain(
//                             context,
//                             borderRadius: 18,
//                           )
//                               : customDecorationMain(context,
//                               borderRadius: 18,
//                               backgroundColor: Theme.of(context).colorScheme.surface),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 20),
//                             child: Row(crossAxisAlignment: CrossAxisAlignment.center,
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                   selectedLanguage == 'en'
//                                       ? Icons.check_circle_outline
//                                       : Icons.circle_outlined,
//                                   color: selectedLanguage == 'en'
//                                       ? Colors.green
//                                       : Colors.grey,
//                                 ),
//                                 Gap.a12,
//                                 Text(
//                                   'english'.tr(context),
//                                   style: selectedLanguage == 'en'
//                                       ? AppTextTheme()
//                                       .bodyRegular
//                                       .copyWith(fontWeight: FontWeight.bold,
//                                       color: Theme.of(context).colorScheme.onSurface)
//                                       : AppTextTheme().bodyRegular.copyWith(
//                                     color: Theme.of(context).colorScheme.onSurface
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       )),
//                   Gap.a12,
//                   Expanded(
//                       child: GestureDetector(
//                         onTap: (){
//                                   BlocProvider.of<SettingsBloc>(context)
//                                       .add(const ToggleLanguage(Locale('es', 'US')));
//                                   Navigator.of(context).pop();
//                         },
//                         child: DecoratedBox(
//                           decoration: selectedLanguage == 'es'
//                               ? customDecorationMain(
//                             context,
//                             borderRadius: 18,
//                           )
//                               : customDecorationMain(context,
//                               borderRadius: 18,
//                               backgroundColor: Theme.of(context).colorScheme.surface),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 20),
//                             child: Row(crossAxisAlignment: CrossAxisAlignment.center,
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                     selectedLanguage == 'es'
//                                         ? Icons.check_circle_outline
//                                         : Icons.circle_outlined,
//                                     color: selectedLanguage == 'es'
//                                         ? Colors.green
//                                         : Colors.grey),
//                                 Gap.a12,
//                                 Text(
//                                   'spanish'.tr(context),
//                                   style: selectedLanguage == 'es'
//                                       ? AppTextTheme()
//                                       .bodyRegular
//                                       .copyWith(fontWeight: FontWeight.bold,
//                                       color: Theme.of(context).colorScheme.onSurface)
//                                       : AppTextTheme().bodyRegular.copyWith(
//                                       color: Theme.of(context).colorScheme.onSurface
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       )),
//                 ],
//               ),
//               Gap.a24,
//             ],
//           ),
//         ),
//       );
//     },
//   );
// }

Future<void> selectThemeMode(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext alertContext) {
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title:  Text('Theme Mode',style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface
        ),),
        content: SingleChildScrollView(
          child: SizedBox(
            height: 250,
            width: 300,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: ThemeMode.values.length,
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  onTap: () {
                    BlocProvider.of<SettingsBloc>(context)
                        .add(ToggleThemeMode(ThemeMode.values[index]));
                    Navigator.of(alertContext).pop();
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Center(
                        child: Text(ThemeMode.values[index].name.capitalize,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                          ),),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(alertContext).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> selectThemeColor(
    BuildContext context, ThemeMode mode, FlexScheme color) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext alertContext) {
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: const Text('Theme Color'),

        content: SingleChildScrollView(
          child: SizedBox(
            height: 400,
            width: 300,
            child: ListView.separated(
              separatorBuilder: (context, index) => const Divider(),
              shrinkWrap: true,
              itemCount: FlexScheme.values.length,
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  onTap: () {
                    BlocProvider.of<SettingsBloc>(context)
                        .add(ToggleThemeColor(FlexScheme.values[index]));
                    Navigator.of(alertContext).pop();
                  },
                  child: Row(
                    children: [
                      ThemeModeColors(
                        flexSchemeColor: mode == ThemeMode.dark
                            ? FlexColor
                                .schemesWithCustom[FlexScheme.values[index]]!
                                .dark
                            : FlexColor
                                .schemesWithCustom[FlexScheme.values[index]]!
                                .light,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            FlexScheme.values[index].name.toBetterString(),
                            style: TextStyle(
                                color: color != FlexScheme.values[index]
                                    ? null
                                    : Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(alertContext).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> selectThemeSurfaceMode(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext alertContext) {
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title:  Text('Theme Surface Mode',
          style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface
          ),),
        content: SingleChildScrollView(
          child: SizedBox(
            height: 400,
            width: 300,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: FlexSurfaceMode.values.length,
              itemBuilder: (BuildContext context, int index) {
                return InkWell(
                  onTap: () {
                    BlocProvider.of<SettingsBloc>(context).add(
                        ToggleThemeSurfaceMode(FlexSurfaceMode.values[index]));
                    Navigator.of(alertContext).pop();
                  },
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Center(
                        child: Text(FlexSurfaceMode.values[index].name
                            .toBetterString(),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface
                          ),),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () {
              Navigator.of(alertContext).pop();
            },
          ),
        ],
      );
    },
  );
}

Future<void> logout(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext alertContext) {
      return AlertDialog(
        backgroundColor: Colors.white,
        title: Text('log_out'.tr(context)),
        content: Text('log_out_note'.tr(context)),
        actions: <Widget>[
          TextButton(
            child: Text('no'.tr(context)),
            onPressed: () {
              Navigator.of(alertContext).pop();
            },
          ),
          TextButton(
            child: Text('yes'.tr(context)),
            onPressed: () {
              PrefServices.clearData();
              Navigator.of(alertContext).pop();
              BlocProvider.of<SettingsBloc>(context).add(LogoutEvent());
              PrefServices.removeData(SharedPrefKey.authToken);
              context.go('/login');
            },
          ),
        ],
      );
    },
  );
}

Future<void> deleteAlert(BuildContext context,VoidCallback? onConfirm,) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext alertContext) {
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text('delete'.tr(context),style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface
        ),),
        content: Text('delete_note'.tr(context),style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface
        ),),
        actions: <Widget>[
          TextButton(
            child: Text('no'.tr(context)),
            onPressed: () {
              Navigator.of(alertContext).pop();
            },
          ),
          TextButton(
            child: Text('yes'.tr(context)),
            onPressed: () {
              onConfirm?.call();
              Navigator.of(alertContext).pop();
            },
          ),
        ],
      );
    },
  );
}

String determineLanguage(String languageCode) {
  if (languageCode == 'en') {
    return 'English';
  } else if (languageCode == 'es') {
    return 'Spanish';
  } else {
    return 'Unknown language';
  }
}
