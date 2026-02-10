import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../data/models/ai_prescription_model.dart';
import '../../../widgets/primary_button.dart';
import '../../../widgets/app_text_field.dart';

class EditMedicineBottomSheet extends StatefulWidget {
  final AIPrescriptionModel medicine;

  const EditMedicineBottomSheet({
    super.key,
    required this.medicine,
  });

  @override
  State<EditMedicineBottomSheet> createState() =>
      _EditMedicineBottomSheetState();
}

class _EditMedicineBottomSheetState extends State<EditMedicineBottomSheet> {
  late TextEditingController _nameController;
  late TextEditingController _dosageController;
  late TextEditingController _durationController;
  late String _selectedType;
  late String _selectedFrequency;
  late List<String> _times;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.medicine.name);
    _dosageController = TextEditingController(text: widget.medicine.dosage);
    _durationController = TextEditingController(
      text: widget.medicine.durationDays.toString(),
    );
    _selectedType = widget.medicine.type;
    _selectedFrequency = widget.medicine.frequency;
    _times = List.from(widget.medicine.times);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusL),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle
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

                // Title
                Text(
                  'Edit Medicine Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppDimensions.spaceL),

                // Name
                AppTextField(
                  controller: _nameController,
                  labelText: AppStrings.medicineName,
                  prefixIcon: Icons.medication,
                ),
                const SizedBox(height: AppDimensions.spaceM),

                // Dosage
                AppTextField(
                  controller: _dosageController,
                  labelText: AppStrings.dosage,
                  prefixIcon: Icons.numbers,
                ),
                const SizedBox(height: AppDimensions.spaceM),

                // Type
                _buildTypeSelector(),
                const SizedBox(height: AppDimensions.spaceM),

                // Duration
                AppTextField(
                  controller: _durationController,
                  labelText: 'Duration (days)',
                  prefixIcon: Icons.calendar_today,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: AppDimensions.spaceM),

                // Times
                _buildTimesSection(),
                const SizedBox(height: AppDimensions.spaceXL),

                // Save Button
                PrimaryButton(
                  text: 'Save Changes',
                  onPressed: _saveChanges,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypeSelector() {
    final types = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Drops', 'Others'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Medicine Type',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: types.map((type) {
            final isSelected = _selectedType.toLowerCase() == type.toLowerCase();
            return FilterChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedType = type);
              },
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reminder Times',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            TextButton.icon(
              onPressed: _addTime,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: _times.asMap().entries.map((entry) {
            return Chip(
              label: Text(entry.value),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () => _removeTime(entry.key),
              backgroundColor: AppColors.primary.withOpacity(0.1),
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _addTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      final timeString = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      if (!_times.contains(timeString)) {
        setState(() {
          _times.add(timeString);
          _times.sort();
        });
      }
    }
  }

  void _removeTime(int index) {
    setState(() => _times.removeAt(index));
  }

  void _saveChanges() {
    final updatedMedicine = widget.medicine.copyWith(
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      type: _selectedType,
      durationDays: int.tryParse(_durationController.text) ?? widget.medicine.durationDays,
      times: _times,
    );

    Navigator.pop(context, updatedMedicine);
  }
}