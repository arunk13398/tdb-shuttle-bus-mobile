import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/extensions/formatted_split_extentions.dart';
import 'alerts/bloc/settings_bloc.dart';
import 'widget/settings_row_widget.dart';
import '../../localization/app_localization.dart';
import '../../core/flavors/build_config.dart';
import 'alerts/theme_mode_alert.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomAppBar(title: 'Settings'),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 24, right: 24),
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (blocContext, state) {
              bool isDark = Theme.of(context).brightness == Brightness.dark;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Text(
                      'app_preferences'.tr(context),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.shadow),
                    ),
                  ),
                  SettingsRowWidget(
                    onTap: () => selectThemeMode(context),
                    lead: state.themeMode == ThemeMode.light
                        ? Icons.sunny_snowing
                        : state.themeMode == ThemeMode.system
                            ? Icons.computer
                            : Icons.nightlight,
                    title: 'Theme mode'.tr(context),
                    subject: state.themeMode.name.toUpperCase(),
                  ),

                  // SettingsRowWidget(
                  //   onTap: () => selectThemeColor(
                  //       context, state.themeMode, state.themeColor),
                  //   lead: Icons.color_lens_outlined,
                  //   title: 'Theme color'.tr(context),
                  //   subject: state.themeColor.name.toBetterString(),
                  // ),
                  SettingsRowWidget(
                    onTap: () => selectThemeSurfaceMode(context),
                    lead: Icons.colorize_outlined,
                    title: 'Surface mode'.tr(context),
                    subject: state.themeSurfaceMode.name.toBetterString(),
                  ),
                  // SettingsRowWidget(
                  //   onTap: () =>
                  //       selectLanguage(context, state.language.languageCode),
                  //   lead: Icons.language,
                  //   title: 'Language'.tr(context),
                  //   subject: state.language.languageCode.capitalize,
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.only(top: 12, bottom: 4),
                  //   child: Text(
                  //     'notification_preference'.tr(context),
                  //     style: TextStyle(
                  //         fontSize: 18,
                  //         fontWeight: FontWeight.bold,
                  //         color: Theme.of(context)
                  //             .colorScheme
                  //             .onTertiaryContainer),
                  //   ),
                  // ),
                  // SettingsRowWidget(
                  //   lead: Icons.notifications,
                  //   tail: Switch(
                  //       value: state.allowNotification,
                  //       onChanged: (value) {
                  //         BlocProvider.of<SettingsBloc>(blocContext)
                  //             .add(ToggleAllowNotification(value));
                  //       }),
                  //   title: 'allow_notifications'.tr(context),
                  // ),
                  // SettingsRowWidget(
                  //   lead: Icons.notifications_none,
                  //   tail: Switch(
                  //     value: state.displayMessage,
                  //     onChanged: (value) {
                  //       BlocProvider.of<SettingsBloc>(blocContext)
                  //           .add(ToggleDisplayMessage(value));
                  //     },
                  //   ),
                  //   title: 'display_messages'.tr(context),
                  // ),
                  // Padding(
                  //   padding: const EdgeInsets.only(top: 12, bottom: 4),
                  //   child: Text(
                  //     'privacy_security'.tr(context),
                  //     style: TextStyle(
                  //         fontSize: 18,
                  //         fontWeight: FontWeight.bold,
                  //         color: Theme.of(context)
                  //             .colorScheme
                  //             .onTertiaryContainer),
                  //   ),
                  // ),
                  // SettingsRowWidget(
                  //   onTap: () => NavigatorService.push(
                  //       RoutePath.changePasswordScreen, context),
                  //   lead: Icons.lock_open_outlined,
                  //   title: 'change_password'.tr(context),
                  // ),
                  // SettingsRowWidget(
                  //   onTap: () => NavigatorService.push(
                  //       RoutePath.changeEmailScreen, context),
                  //   lead: Icons.alternate_email,
                  //   title: 'change_email'.tr(context),
                  // ),
                  SettingsRowWidget(
                    lead: Icons.fingerprint,
                    title: 'Screen lock'.tr(context),
                    tail: Switch(
                        value: state.screenLock,
                        onChanged: (value) {
                          BlocProvider.of<SettingsBloc>(blocContext)
                              .add(ToggleScreenLock(value));
                        }),
                  ),
                  // SettingsRowWidget(
                  //   onTap: () {
                  //     NavigatorService.pushExtra(RoutePath.webView, context,
                  //         pathParameters: {
                  //           'url': 'https://app.equipo.io/termsofuse',
                  //           'title': 'Terms Of Use',
                  //           'isDark': '$isDark',
                  //         });
                  //   },
                  //   lead: Icons.abc_sharp,
                  //   title: 'termsofuse'.tr(context),
                  // ),
                  // SettingsRowWidget(
                  //   onTap: () {
                  //     NavigatorService.pushExtra(RoutePath.webView, context,
                  //         pathParameters: {
                  //           'url': 'https://app.equipo.io/privacypolicy',
                  //           'title': 'Terms Of Use',
                  //           'isDark': '$isDark',
                  //         });
                  //   },
                  //   lead: Icons.privacy_tip_outlined,
                  //   title: 'privacypolicy'.tr(context),
                  // ),
                  // SettingsRowWidget(
                  //   onTap: () {
                  //     BetterFeedback.of(context).show((UserFeedback feedback) {
                  //       // Do something with the feedback
                  //     });
                  //   },
                  //   lead: Icons.error_outline,
                  //   title: 'report_bug'.tr(context),
                  //   subject: 'To Do (Not Completed)',
                  // ),
                  SettingsRowWidget(
                    onTap: () => logout(context),
                    lead: Icons.power_settings_new_sharp,
                    title: 'Log out'.tr(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            BuildConfig.instance.config.appName,
                            // style: AppTextTheme().caption.copyWith(
                            //     color: Theme.of(context).colorScheme.primary),
                            maxLines: 1,
                            textAlign: TextAlign.end,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            ' | ${'app_version'.tr(context)} 0.0.1 | ',
                            // style: AppTextTheme().caption.copyWith(
                            //     color: Theme.of(context).colorScheme.primary),
                            maxLines: 1,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${'patch'.tr(context)} #0',
                            // style: AppTextTheme().caption.copyWith(
                            //     color: Theme.of(context).colorScheme.primary),
                            maxLines: 1,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
