import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme.dart';
import '../../../settings/presentation/providers/providers.dart';

class SettingsTabScreen extends ConsumerWidget {
  const SettingsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Settings', style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSettingsTile(
            context,
            'Temperature Unit',
            settings.isCelsius ? 'Celsius (°C)' : 'Fahrenheit (°F)',
            Icons.thermostat,
            trailing: Switch(
              value: settings.isCelsius,
              onChanged: (_) => settingsNotifier.toggleTemperatureUnit(),
              activeThumbColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context,
            'Theme',
            settings.isDarkMode ? 'Dark Mode' : 'Light Mode',
            Icons.light_mode,
            trailing: Switch(
              value: settings.isDarkMode,
              onChanged: (_) => settingsNotifier.toggleTheme(),
              activeThumbColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context,
            'Notifications',
            'Enabled',
            Icons.notifications_active,
            trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
          ),
          const SizedBox(height: 16),
          _buildSettingsTile(
            context,
            'About',
            'Version 1.0.0',
            Icons.info_outline,
            trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(BuildContext context, String title, String subtitle, IconData icon, {required Widget trailing}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleMedium?.color, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
