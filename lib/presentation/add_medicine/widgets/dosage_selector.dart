import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class DosageSelector extends StatelessWidget {
  final TextEditingController controller;

  const DosageSelector({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'Dosage',
            hintText: 'e.g., 500mg, 2 tablets',
            prefixIcon: const Icon(Icons.numbers),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
          ),
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: AppDimensions.spaceS),
        Text(
          'Quick suggestions:',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        Wrap(
          spacing: AppDimensions.spaceS,
          children: [
            _buildQuickChip('250mg', context),
            _buildQuickChip('500mg', context),
            _buildQuickChip('1 tablet', context),
            _buildQuickChip('2 tablets', context),
            _buildQuickChip('5ml', context),
            _buildQuickChip('10ml', context),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickChip(String text, BuildContext context) {
    return ActionChip(
      label: Text(text),
      onPressed: () {
        controller.text = text;
      },
      backgroundColor: AppColors.primary.withOpacity(0.1),
      labelStyle: const TextStyle(
        color: AppColors.primary,
        fontSize: 12,
      ),
    );
  }
}