import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers.dart';

class SettingsState {
  final bool isCelsius;
  final bool isDarkMode;

  SettingsState({
    required this.isCelsius,
    required this.isDarkMode,
  });

  SettingsState copyWith({
    bool? isCelsius,
    bool? isDarkMode,
  }) {
    return SettingsState(
      isCelsius: isCelsius ?? this.isCelsius,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return SettingsState(
      isCelsius: prefs.getBool('isCelsius') ?? true,
      isDarkMode: prefs.getBool('isDarkMode') ?? false,
    );
  }

  void toggleTemperatureUnit() {
    final newValue = !state.isCelsius;
    state = state.copyWith(isCelsius: newValue);
    ref.read(sharedPreferencesProvider).setBool('isCelsius', newValue);
  }

  void toggleTheme() {
    final newValue = !state.isDarkMode;
    state = state.copyWith(isDarkMode: newValue);
    ref.read(sharedPreferencesProvider).setBool('isDarkMode', newValue);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(() {
  return SettingsNotifier();
});
