import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../data/models/medicine_model.dart';
import '../../../data/models/reminder_model.dart';
import '../../../state/providers/reminder_provider.dart';
import '../../../widgets/confirmation_dialog.dart';

class MedicineTile extends StatelessWidget {
  final MedicineModel medicine;
  final List<ReminderModel> reminders;
  final VoidCallback? onTap;

  const MedicineTile({
    super.key,
    required this.medicine,
    required this.reminders,
    this.onTap,
  });

  Color _getMedicineTypeColor() {
    switch (medicine.type.toLowerCase()) {
      case 'tablet':
        return AppColors.tablet;
      case 'capsule':
        return AppColors.capsule;
      case 'syrup':
        return AppColors.syrup;
      case 'injection':
        return AppColors.injection;
      case 'drops':
        return AppColors.drops;
      default:
        return AppColors.other;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.marginM),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getMedicineTypeColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    ),
                    child: Icon(
                      _getMedicineTypeIcon(),
                      color: _getMedicineTypeColor(),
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
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getMedicineTypeColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      medicine.type.toUpperCase(),
                      style: TextStyle(
                        color: _getMedicineTypeColor(),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              if (reminders.isNotEmpty) ...[
                const SizedBox(height: AppDimensions.spaceM),
                const Divider(),
                const SizedBox(height: AppDimensions.spaceS),
                ...reminders.map((reminder) => _buildReminderItem(context, reminder)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderItem(BuildContext context, ReminderModel reminder) {
    final time = DateTimeUtils.formatTime(reminder.scheduledTime);
    final period = DateTimeUtils.getTimePeriod(reminder.scheduledTime);

    Color statusColor = AppColors.textSecondary;
    IconData statusIcon = Icons.schedule;

    if (reminder.isTaken) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle;
    } else if (reminder.isSkipped) {
      statusColor = AppColors.warning;
      statusIcon = Icons.cancel;
    } else if (reminder.isOverdue) {
      statusColor = AppColors.error;
      statusIcon = Icons.error;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      child: Row(
        children: [
          Icon(
            statusIcon,
            size: 20,
            color: statusColor,
          ),
          const SizedBox(width: AppDimensions.spaceS),
          Text(
            time,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(width: AppDimensions.spaceS),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              period,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.primary,
              ),
            ),
          ),
          const Spacer(),
          if (!reminder.isTaken && !reminder.isSkipped)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.error,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _markAsSkipped(context, reminder),
                ),
                const SizedBox(width: AppDimensions.spaceS),
                IconButton(
                  icon: const Icon(Icons.check, size: 20),
                  color: AppColors.success,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _markAsTaken(context, reminder),
                ),
              ],
            ),
        ],
      ),
    );
  }

  IconData _getMedicineTypeIcon() {
    switch (medicine.type.toLowerCase()) {
      case 'tablet':
        return Icons.medication;
      case 'capsule':
        return Icons.medication_outlined;
      case 'syrup':
        return Icons.local_drink;
      case 'injection':
        return Icons.healing;
      case 'drops':
        return Icons.water_drop;
      default:
        return Icons.medical_services;
    }
  }

 Future<void> _markAsTaken(BuildContext context, ReminderModel reminder) async {
  final confirmed = await ConfirmationDialog.show(
    context: context,
    title: 'Mark as Taken',
    message: 'Did you take ${medicine.name}?',
    confirmText: 'Yes',
    icon: Icons.check_circle,
    iconColor: AppColors.success,
  );

  if (confirmed == true && context.mounted) {
    final reminderProvider = context.read<ReminderProvider>();
    final success = await reminderProvider.markReminderAsTaken(reminder);

    if (success && context.mounted) {
      AppSnackBar.showSuccess(context, 'Marked as taken');
    } else if (context.mounted) {
      AppSnackBar.showError(context, 'Failed to mark as taken');
    }
  }
}



  Future<void> _markAsSkipped(BuildContext context, ReminderModel reminder) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Skip Dose',
      message: 'Skip ${medicine.name} for this time?',
      confirmText: 'Skip',
      icon: Icons.cancel,
      iconColor: AppColors.warning,
    );

    if (confirmed == true && context.mounted) {
      final success = await context.read<ReminderProvider>().markReminderAsSkipped(reminder);
      if (success && context.mounted) {
        AppSnackBar.showInfo(context, 'Marked as skipped');
      }
    }
  }
}