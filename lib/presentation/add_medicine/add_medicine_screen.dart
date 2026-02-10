import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/validators.dart';
import '../../data/models/medicine_model.dart';
import '../../state/providers/medicine_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/confirmation_dialog.dart';
import 'widgets/frequency_selector.dart';
import 'widgets/time_picker_row.dart';
import 'controller/add_medicine_controller.dart';

class AddMedicineScreen extends StatefulWidget {
  final MedicineModel? medicine;
  final bool isEdit;

  const AddMedicineScreen({
    super.key,
    this.medicine,
    this.isEdit = false,
  });

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  late AddMedicineController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controller = AddMedicineController();
    if (widget.medicine != null) {
      _controller.initializeFromMedicine(widget.medicine!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? AppStrings.editMedicine : AppStrings.addMedicine),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          children: [
            // Medicine Name
            AppTextField(
              controller: _controller.nameController,
              labelText: AppStrings.medicineName,
              hintText: AppStrings.medicineNameHint,
              prefixIcon: Icons.medication,
              validator: Validators.validateMedicineName,
            ),
            const SizedBox(height: AppDimensions.spaceM),

            // Dosage
            AppTextField(
              controller: _controller.dosageController,
              labelText: AppStrings.dosage,
              hintText: AppStrings.dosageHint,
              prefixIcon: Icons.numbers,
              validator: Validators.validateDosage,
            ),
            const SizedBox(height: AppDimensions.spaceM),

            // Medicine Type
            _buildMedicineTypeSelector(),
            const SizedBox(height: AppDimensions.spaceM),

            // Frequency
            FrequencySelector(
              selectedFrequency: _controller.frequency,
              selectedDays: _controller.specificDays,
              intervalDays: _controller.intervalDays,
              onFrequencyChanged: (frequency) {
                setState(() => _controller.frequency = frequency);
              },
              onDaysChanged: (days) {
                setState(() => _controller.specificDays = days);
              },
              onIntervalChanged: (interval) {
                setState(() => _controller.intervalDays = interval);
              },
            ),
            const SizedBox(height: AppDimensions.spaceM),

            // Duration
            _buildDurationSelector(),
            const SizedBox(height: AppDimensions.spaceM),

            // Reminder Times
            TimePickerRow(
              times: _controller.reminderTimes,
              onTimesChanged: (times) {
                setState(() => _controller.reminderTimes = times);
              },
            ),
            const SizedBox(height: AppDimensions.spaceM),

            // Instructions (Optional)
            AppTextField(
              controller: _controller.instructionsController,
              labelText: 'Instructions (Optional)',
              hintText: 'e.g., Take after meal',
              prefixIcon: Icons.note,
              maxLines: 3,
            ),
            const SizedBox(height: AppDimensions.spaceXL),

            // Save Button
            PrimaryButton(
              text: widget.isEdit ? 'Update Medicine' : AppStrings.save,
              onPressed: _saveMedicine,
              isLoading: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicineTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.medicineType,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: [
            _buildTypeChip(AppStrings.tablet, Icons.medication),
            _buildTypeChip(AppStrings.capsule, Icons.medication_outlined),
            _buildTypeChip(AppStrings.syrup, Icons.local_drink),
            _buildTypeChip(AppStrings.injection, Icons.healing),
            _buildTypeChip(AppStrings.drops, Icons.water_drop),
            _buildTypeChip(AppStrings.others, Icons.medical_services),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeChip(String type, IconData icon) {
    final isSelected = _controller.medicineType.toLowerCase() == type.toLowerCase();
    
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? Colors.white : AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(type),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _controller.medicineType = type);
      },
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildDurationSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.duration,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectStartDate(),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.startDate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _controller.getFormattedStartDate(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceM),
            Expanded(
              child: InkWell(
                onTap: () => _selectEndDate(),
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.endDate,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _controller.getFormattedEndDate(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _selectStartDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _controller.startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      setState(() {
        _controller.startDate = selectedDate;
        // Ensure end date is after start date
        if (_controller.endDate.isBefore(selectedDate)) {
          _controller.endDate = selectedDate.add(const Duration(days: 7));
        }
      });
    }
  }

  Future<void> _selectEndDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _controller.endDate,
      firstDate: _controller.startDate,
      lastDate: _controller.startDate.add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      setState(() => _controller.endDate = selectedDate);
    }
  }

  Future<void> _saveMedicine() async {
  // Validate form
  if (!_formKey.currentState!.validate()) {
    return;
  }

  // Validate medicine name is not empty
  if (_controller.nameController.text.trim().isEmpty) {
    AppSnackBar.showError(context, 'Please enter medicine name');
    return;
  }

  // Validate frequency-specific fields
  if (_controller.frequency == 'specific_days') {
    if (_controller.specificDays == null || _controller.specificDays!.isEmpty) {
      AppSnackBar.showError(context, 'Please select at least one day');
      return;
    }
  }

  if (_controller.frequency == 'interval') {
    if (_controller.intervalDays == null || _controller.intervalDays! < 1) {
      AppSnackBar.showError(context, 'Please enter a valid interval');
      return;
    }
  }

  // Validate reminder times
  if (_controller.reminderTimes.isEmpty) {
    AppSnackBar.showError(context, AppStrings.addAtLeastOneTime);
    return;
  }

  // Validate date range
  if (_controller.endDate.isBefore(_controller.startDate)) {
    AppSnackBar.showError(context, 'End date must be after start date');
    return;
  }

  try {
    // Create medicine model
    final medicine = _controller.toMedicineModel(
      existingId: widget.medicine?.id,
    );

    // Save medicine
    final medicineProvider = context.read<MedicineProvider>();
    bool success;

    if (widget.isEdit) {
      success = await medicineProvider.updateMedicine(medicine);
    } else {
      success = await medicineProvider.addMedicine(medicine);
    }

    if (success && mounted) {
      // Show success dialog with navigation
      await SuccessDialog.show(
        context: context,
        title: 'Success!',
        message: widget.isEdit
            ? AppStrings.medicineUpdated
            : AppStrings.medicineAdded,
        onPressed: () {
          // Pop back to home screen
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    } else if (mounted) {
      AppSnackBar.showError(
        context,
        medicineProvider.error ?? 'Failed to save medicine',
      );
    }
  } catch (e) {
    if (mounted) {
      AppSnackBar.showError(context, 'Error: ${e.toString()}');
    }
  }
}
}