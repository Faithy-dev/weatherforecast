import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

import 'core/theme/theme.dart';
import 'core/providers.dart';
import 'core/shortcuts/app_shortcuts.dart';

import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/weather/presentation/screens/root_screen.dart';
import 'features/weather/presentation/providers/weather_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  bool get _isDesktop {
    if (kIsWeb) return true;
    return Platform.isMacOS || Platform.isWindows || Platform.isLinux;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    final app = MaterialApp(
      title: 'Weather Forecast',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const RootScreen(),
      debugShowCheckedModeBanner: false,
    );

    return Shortcuts(
      shortcuts: AppShortcuts.shortcuts,
      child: Actions(
        actions: <Type, Action<Intent>>{
          NavigateHomeIntent: CallbackAction<NavigateHomeIntent>(
            onInvoke: (_) => ref.read(navigationProvider.notifier).setIndex(0),
          ),
          OpenSearchIntent: CallbackAction<OpenSearchIntent>(
            onInvoke: (_) => ref.read(navigationProvider.notifier).setIndex(2),
          ),
          ToggleThemeIntent: CallbackAction<ToggleThemeIntent>(
            onInvoke: (_) => ref.read(settingsProvider.notifier).toggleTheme(),
          ),
          RefreshIntent: CallbackAction<RefreshIntent>(
            onInvoke: (_) => ref.invalidate(weatherNotifierProvider),
          ),
          SaveCityIntent: CallbackAction<SaveCityIntent>(
            onInvoke: (intent) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('City saved successfully!')),
              );
              return null;
            },
          ),
        },

        // ✅ ONLY USE MENU BAR ON DESKTOP + WEB
        child: _isDesktop
            ? PlatformMenuBar(
                menus: <PlatformMenuItem>[
                  PlatformMenu(
                    label: 'Weather Forecast',
                    menus: <PlatformMenuItem>[
                      if (PlatformProvidedMenuItem.hasMenu(
                        PlatformProvidedMenuItemType.about,
                      ))
                        const PlatformProvidedMenuItem(
                          type: PlatformProvidedMenuItemType.about,
                        ),
                      if (PlatformProvidedMenuItem.hasMenu(
                        PlatformProvidedMenuItemType.quit,
                      ))
                        const PlatformProvidedMenuItem(
                          type: PlatformProvidedMenuItemType.quit,
                        ),
                    ],
                  ),
                  PlatformMenu(
                    label: 'File',
                    menus: <PlatformMenuItem>[
                      PlatformMenuItem(
                        label: 'Save City',
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyS,
                          meta: true,
                        ),
                        onSelected: () {
                          Actions.invoke(context, const SaveCityIntent());
                        },
                      ),
                      PlatformMenuItem(
                        label: 'Refresh',
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyR,
                          meta: true,
                        ),
                        onSelected: () {
                          Actions.invoke(context, const RefreshIntent());
                        },
                      ),
                    ],
                  ),
                  PlatformMenu(
                    label: 'View',
                    menus: <PlatformMenuItem>[
                      PlatformMenuItem(
                        label: 'Home',
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.digit1,
                          meta: true,
                        ),
                        onSelected: () {
                          Actions.invoke(context, const NavigateHomeIntent());
                        },
                      ),
                      PlatformMenuItem(
                        label: 'Search',
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyF,
                          meta: true,
                        ),
                        onSelected: () {
                          Actions.invoke(context, const OpenSearchIntent());
                        },
                      ),
                      PlatformMenuItem(
                        label: 'Toggle Theme',
                        shortcut: const SingleActivator(
                          LogicalKeyboardKey.keyT,
                          meta: true,
                        ),
                        onSelected: () {
                          Actions.invoke(context, const ToggleThemeIntent());
                        },
                      ),
                    ],
                  ),
                ],
                child: app,
              )
            : app,
      ),
    );
  }
}
