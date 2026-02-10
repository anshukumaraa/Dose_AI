import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_time_utils.dart';
import '../../state/providers/medicine_provider.dart';
import '../../state/providers/reminder_provider.dart';
import '../../state/app_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/confirmation_dialog.dart';
import 'widgets/today_schedule_card.dart';
import 'widgets/medicine_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final medicineProvider = context.read<MedicineProvider>();
    final reminderProvider = context.read<ReminderProvider>();
    final appState = context.read<AppState>();

    await Future.wait([
      medicineProvider.loadMedicinesForDate(appState.selectedDate),
      reminderProvider.loadRemindersForDate(appState.selectedDate),
      reminderProvider.loadTodayStatistics(),
    ]);
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => AppRoutes.navigateToHistory(context),
          ),
          
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Consumer<MedicineProvider>(
          builder: (context, medicineProvider, _) {
            if (medicineProvider.isLoading) {
              return const LoadingIndicator(
                message: 'Loading your medications...',
              );
            }

            return Consumer<ReminderProvider>(
              builder: (context, reminderProvider, __) {
                return Consumer<AppState>(
                  builder: (context, appState, ___) {
                    return CustomScrollView(
                      slivers: [
                        // Date Selector
                        SliverToBoxAdapter(
                          child: _buildDateSelector(appState),
                        ),

                        // Today's Statistics Card
                        SliverToBoxAdapter(
                          child: TodayScheduleCard(
                            date: appState.selectedDate,
                            statistics: reminderProvider.statistics,
                          ),
                        ),

                        // Medicines List
                        if (medicineProvider.todayMedicines.isEmpty)
                          SliverFillRemaining(
                            child: EmptyState(
                              icon: Icons.medication_outlined,
                              title: appState.isSelectedDateToday
                                  ? AppStrings.medicationBreak
                                  : AppStrings.noMedicationsToday,
                              subtitle: appState.isSelectedDateToday
                                  ? AppStrings.addFirstMedicine
                                  : 'No medications scheduled for ${DateTimeUtils.formatDate(appState.selectedDate)}',
                              actionText: 'Add Medicine',
                              onActionPressed: () =>
                                  AppRoutes.navigateToAddMedicine(context),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.only(
                              left: AppDimensions.paddingM,
                              right: AppDimensions.paddingM,
                              top: AppDimensions.paddingM,
                              bottom: 160, // Extra space for FABs - INCREASED
                            ),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final medicine =
                                      medicineProvider.todayMedicines[index];
                                  final reminders = reminderProvider.todayReminders
                                      .where((r) => r.medicineId == medicine.id)
                                      .toList();

                                  return MedicineTile(
                                    medicine: medicine,
                                    reminders: reminders,
                                    onTap: () => _showMedicineDetails(medicine),
                                  );
                                },
                                childCount: medicineProvider.todayMedicines.length,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: _buildFloatingActionButtons(),
    );
  }

  Widget _buildDateSelector(AppState appState) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.marginM),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM,
        vertical: AppDimensions.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              appState.goToPreviousDay();
              _loadData();
            },
          ),
          Expanded(
            child: InkWell(
              onTap: () => _selectDate(appState),
              child: Column(
                children: [
                  Text(
                    DateTimeUtils.formatDay(appState.selectedDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateTimeUtils.getRelativeDateString(appState.selectedDate),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateTimeUtils.formatDate(appState.selectedDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              appState.goToNextDay();
              _loadData();
            },
          ),
          if (!appState.isSelectedDateToday)
            IconButton(
              icon: const Icon(Icons.today),
              onPressed: () {
                appState.goToToday();
                _loadData();
              },
              tooltip: 'Go to Today',
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: 'scan',
          onPressed: () => AppRoutes.navigateToScanPrescription(context),
          backgroundColor: AppColors.secondary,
          child: const Icon(Icons.camera_alt),
        ),
        const SizedBox(height: AppDimensions.spaceM),
        FloatingActionButton(
          heroTag: 'add',
          onPressed: () => AppRoutes.navigateToAddMedicine(context),
          child: const Icon(Icons.add),
        ),
      ],
    );
  }

  Future<void> _selectDate(AppState appState) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: appState.selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      appState.setSelectedDate(selectedDate);
      await _loadData();
    }
  }

  void _showMedicineDetails(dynamic medicine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceL),
                Text(
                  medicine.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppDimensions.spaceS),
                Text(
                  medicine.dosage,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppDimensions.spaceL),
                _buildDetailRow('Type', medicine.type.toUpperCase()),
                _buildDetailRow('Frequency', medicine.frequency),
                _buildDetailRow(
                  'Duration',
                  '${DateTimeUtils.formatDate(medicine.startDate)} - ${DateTimeUtils.formatDate(medicine.endDate)}',
                ),
                _buildDetailRow(
                  'Times',
                  medicine.reminderTimes.join(', '),
                ),
                if (medicine.instructions != null) ...[
                  const SizedBox(height: AppDimensions.spaceM),
                  Text(
                    'Instructions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.spaceS),
                  Text(
                    medicine.instructions!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppDimensions.spaceXL),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          AppRoutes.navigateToAddMedicine(
                            context,
                            medicine: medicine,
                            isEdit: true,
                          );
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spaceM),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _deleteMedicine(medicine.id),
                        icon: const Icon(Icons.delete),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMedicine(int id) async {
    Navigator.pop(context); // Close bottom sheet

    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: AppStrings.deleteMedicineTitle,
      message: AppStrings.deleteMedicineMessage,
      confirmText: AppStrings.delete,
      icon: Icons.delete,
      iconColor: AppColors.error,
      isDangerous: true,
    );

    if (confirmed == true && mounted) {
      final success = await context.read<MedicineProvider>().deleteMedicine(id);
      if (success && mounted) {
        AppSnackBar.showSuccess(context, AppStrings.medicineDeleted);
      }
    }
  }
}