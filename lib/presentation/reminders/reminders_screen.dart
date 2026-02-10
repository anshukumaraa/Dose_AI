import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/date_time_utils.dart';
import '../../state/providers/reminder_provider.dart';
import '../../state/providers/medicine_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/confirmation_dialog.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final reminderProvider = context.read<ReminderProvider>();
    await Future.wait([
      reminderProvider.loadUpcomingReminders(),
      reminderProvider.loadOverdueReminders(),
    ]);
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.reminders),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Overdue'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildUpcomingTab(),
            _buildOverdueTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingTab() {
    return Consumer<ReminderProvider>(
      builder: (context, reminderProvider, _) {
        if (reminderProvider.isLoading) {
          return const LoadingIndicator(message: 'Loading reminders...');
        }

        if (reminderProvider.upcomingReminders.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_off,
            title: AppStrings.noReminders,
            subtitle: 'No upcoming reminders scheduled',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          itemCount: reminderProvider.upcomingReminders.length,
          itemBuilder: (context, index) {
            final reminder = reminderProvider.upcomingReminders[index];
            return FutureBuilder(
              future: context.read<MedicineProvider>().getMedicineById(
                    reminder.medicineId,
                  ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                final medicine = snapshot.data!;
                return _buildReminderCard(reminder, medicine);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildOverdueTab() {
    return Consumer<ReminderProvider>(
      builder: (context, reminderProvider, _) {
        if (reminderProvider.isLoading) {
          return const LoadingIndicator(message: 'Loading reminders...');
        }

        if (reminderProvider.overdueReminders.isEmpty) {
          return const EmptyState(
            icon: Icons.check_circle_outline,
            title: 'All Caught Up!',
            subtitle: 'No overdue reminders',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          itemCount: reminderProvider.overdueReminders.length,
          itemBuilder: (context, index) {
            final reminder = reminderProvider.overdueReminders[index];
            return FutureBuilder(
              future: context.read<MedicineProvider>().getMedicineById(
                    reminder.medicineId,
                  ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox.shrink();
                }

                final medicine = snapshot.data!;
                return _buildReminderCard(reminder, medicine, isOverdue: true);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildReminderCard(
    dynamic reminder,
    dynamic medicine, {
    bool isOverdue = false,
  }) {
    final timeString = DateTimeUtils.formatTime(reminder.scheduledTime);
    final dateString = DateTimeUtils.getRelativeDateString(
      reminder.scheduledTime,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.marginM),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        side: isOverdue
            ? const BorderSide(color: AppColors.error, width: 1)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isOverdue
                        ? AppColors.error.withOpacity(0.1)
                        : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Icon(
                    isOverdue ? Icons.error : Icons.notifications_active,
                    color: isOverdue ? AppColors.error : AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        medicine.dosage,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceM),
            const Divider(),
            const SizedBox(height: AppDimensions.spaceS),
            Row(
              children: [
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  timeString,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(width: AppDimensions.spaceM),
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  dateString,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            if (isOverdue) ...[
              const SizedBox(height: AppDimensions.spaceS),
              Row(
                children: [
                  const Icon(
                    Icons.warning,
                    size: 16,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateTimeUtils.getTimeDifferenceString(
                      reminder.scheduledTime,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppDimensions.spaceM),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _markAsSkipped(reminder),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Skip'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceS),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _markAsTaken(reminder, medicine),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Mark as Taken'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markAsTaken(dynamic reminder, dynamic medicine) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Mark as Taken',
      message: 'Did you take ${medicine.name}?',
      confirmText: 'Yes, I took it',
      icon: Icons.check_circle,
      iconColor: AppColors.success,
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<ReminderProvider>()
          .markReminderAsTaken(reminder);

      if (success && mounted) {
        AppSnackBar.showSuccess(context, 'Marked as taken');
        await _loadData();
      }
    }
  }

  Future<void> _markAsSkipped(dynamic reminder) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Skip Dose',
      message: 'Skip this reminder?',
      confirmText: 'Skip',
      icon: Icons.cancel,
      iconColor: AppColors.warning,
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<ReminderProvider>()
          .markReminderAsSkipped(reminder);

      if (success && mounted) {
        AppSnackBar.showInfo(context, 'Marked as skipped');
        await _loadData();
      }
    }
  }
}