import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';

class FrequencySelector extends StatelessWidget {
  final String selectedFrequency;
  final List<int>? selectedDays;
  final int? intervalDays;
  final ValueChanged<String> onFrequencyChanged;
  final ValueChanged<List<int>> onDaysChanged;
  final ValueChanged<int> onIntervalChanged;

  const FrequencySelector({
    super.key,
    required this.selectedFrequency,
    this.selectedDays,
    this.intervalDays,
    required this.onFrequencyChanged,
    required this.onDaysChanged,
    required this.onIntervalChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.frequency,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        
        // Frequency Type Selection
        Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: [
            _buildFrequencyChip(
              context,
              'everyday',
              AppStrings.everyday,
              Icons.calendar_today,
            ),
            _buildFrequencyChip(
              context,
              'specific_days',
              AppStrings.specificDays,
              Icons.event_note,
            ),
            _buildFrequencyChip(
              context,
              'interval',
              AppStrings.intervalDays,
              Icons.repeat,
            ),
          ],
        ),

        // Conditional widgets based on frequency
        if (selectedFrequency == 'specific_days') ...[
          const SizedBox(height: AppDimensions.spaceM),
          _buildDaySelector(context),
        ],

        if (selectedFrequency == 'interval') ...[
          const SizedBox(height: AppDimensions.spaceM),
          _buildIntervalInput(context),
        ],
      ],
    );
  }

  Widget _buildFrequencyChip(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    final isSelected = selectedFrequency == value;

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
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          onFrequencyChanged(value);
        }
      },
      selectedColor: AppColors.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildDaySelector(BuildContext context) {
    final days = selectedDays ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Days:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Wrap(
          spacing: AppDimensions.spaceS,
          runSpacing: AppDimensions.spaceS,
          children: List.generate(7, (index) {
            final dayIndex = index + 1; // 1 = Monday, 7 = Sunday
            final isSelected = days.contains(dayIndex);

            return FilterChip(
              label: Text(AppStrings.weekDays[index]),
              selected: isSelected,
              onSelected: (selected) {
                final newDays = List<int>.from(days);
                if (selected) {
                  newDays.add(dayIndex);
                } else {
                  newDays.remove(dayIndex);
                }
                newDays.sort();
                onDaysChanged(newDays);
              },
              selectedColor: AppColors.primary,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildIntervalInput(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repeat every:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Row(
          children: [
            SizedBox(
              width: 100,
              child: TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  hintText: '2',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingM,
                    vertical: AppDimensions.paddingS,
                  ),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (value) {
                  final interval = int.tryParse(value);
                  if (interval != null && interval > 0) {
                    onIntervalChanged(interval);
                  }
                },
                controller: TextEditingController(
                  text: intervalDays?.toString() ?? '',
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.spaceS),
            Text(
              'days',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        Text(
          'Example: Enter 2 to take medicine every 2 days',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
        ),
      ],
    );
  }
}