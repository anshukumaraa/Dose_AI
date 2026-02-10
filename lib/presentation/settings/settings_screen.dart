import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../state/app_state.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../data/local/database_helper.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        children: [
          _buildSectionHeader(context, 'Preferences'),
          _buildNotificationSetting(context),
          _buildDarkModeSetting(context),
          
          const SizedBox(height: AppDimensions.spaceL),
          _buildSectionHeader(context, 'Data'),
          _buildClearDataTile(context),
          
          const SizedBox(height: AppDimensions.spaceL),
          _buildSectionHeader(context, 'About'),
          _buildAboutTile(context),
          _buildVersionTile(context),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.paddingS,
        bottom: AppDimensions.paddingS,
        top: AppDimensions.paddingS,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildNotificationSetting(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications, color: AppColors.primary),
            title: const Text(AppStrings.notifications),
            subtitle: const Text('Enable medication reminders'),
            value: appState.notificationsEnabled,
            onChanged: (value) {
              appState.setNotificationsEnabled(value);
            },
            activeColor: AppColors.primary,
          ),
        );
      },
    );
  }

  Widget _buildDarkModeSetting(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return Card(
          child: SwitchListTile(
            secondary: Icon(
              appState.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: AppColors.primary,
            ),
            title: const Text(AppStrings.darkMode),
            subtitle: const Text('Use dark theme'),
            value: appState.isDarkMode,
            onChanged: (value) {
              appState.setDarkMode(value);
            },
            activeColor: AppColors.primary,
          ),
        );
      },
    );
  }

  Widget _buildClearDataTile(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.delete_forever, color: AppColors.error),
        title: const Text('Clear All Data'),
        subtitle: const Text('Delete all medicines and history'),
        onTap: () => _confirmClearData(context),
      ),
    );
  }

  Widget _buildAboutTile(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.info, color: AppColors.primary),
        title: const Text(AppStrings.about),
        subtitle: const Text('About Dose app'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showAboutDialog(context),
      ),
    );
  }

  Widget _buildVersionTile(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.code, color: AppColors.primary),
        title: Text(AppStrings.version),
        subtitle: Text('1.0.0'),
      ),
    );
  }

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Clear All Data?',
      message: 'This will permanently delete all your medicines, reminders, and history. This action cannot be undone.',
      confirmText: 'Clear Data',
      icon: Icons.warning,
      iconColor: AppColors.error,
      isDangerous: true,
    );

    if (confirmed == true && context.mounted) {
      try {
        await DatabaseHelper.instance.clearAllData();
        
        if (context.mounted) {
          await SuccessDialog.show(
            context: context,
            title: 'Data Cleared',
            message: 'All data has been successfully deleted.',
          );
        }
      } catch (e) {
        if (context.mounted) {
          AppSnackBar.showError(context, 'Failed to clear data: $e');
        }
      }
    }
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medication,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            const Text(AppStrings.appName),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.appTagline,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Version: 1.0.0',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'An AI-powered medication reminder app that helps you never miss a dose.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            const Text(
              'Features:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildFeatureItem('✓ Smart reminders'),
            _buildFeatureItem('✓ AI prescription scanning'),
            _buildFeatureItem('✓ Medication tracking'),
            _buildFeatureItem('✓ Adherence statistics'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }
}