import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../data/models/ai_prescription_model.dart';
import '../../data/models/medicine_model.dart';
import '../../state/providers/medicine_provider.dart';
import '../../state/providers/ai_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/confirmation_dialog.dart';
import 'widgets/medicine_ai_card.dart';
import 'widgets/edit_medicine_bottom_sheet.dart';

class PreviewScreen extends StatefulWidget {
  final String imagePath;
  final List<AIPrescriptionModel> medicines;

  const PreviewScreen({
    super.key,
    required this.imagePath,
    required this.medicines,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late List<AIPrescriptionModel> _medicines;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _medicines = List.from(widget.medicines);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.reviewMedicines),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Image Preview
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.all(AppDimensions.marginM),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingM,
                  vertical: AppDimensions.paddingS,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.medication,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppDimensions.spaceS),
                    Text(
                      '${_medicines.length} medicine${_medicines.length != 1 ? 's' : ''} detected',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'AI Detected',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.spaceS),

              // Medicines List
              Expanded(
                child: _medicines.isEmpty
                    ? const Center(
                        child: Text('No medicines detected'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                          left: AppDimensions.paddingM,
                          right: AppDimensions.paddingM,
                          bottom: 100, // Space for bottom button
                        ),
                        itemCount: _medicines.length,
                        itemBuilder: (context, index) {
                          return MedicineAICard(
                            medicine: _medicines[index],
                            index: index,
                            onEdit: () => _editMedicine(index),
                            onRemove: () => _removeMedicine(index),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Bottom button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: PrimaryButton(
                  text: AppStrings.confirmAndSave,
                  icon: Icons.check_circle,
                  onPressed: _medicines.isEmpty || _isSaving ? null : _saveMedicines,
                  isLoading: _isSaving,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editMedicine(int index) async {
    final result = await showModalBottomSheet<AIPrescriptionModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditMedicineBottomSheet(
        medicine: _medicines[index],
      ),
    );

    if (result != null) {
      setState(() {
        _medicines[index] = result;
      });
    }
  }

  Future<void> _removeMedicine(int index) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Remove Medicine',
      message: 'Are you sure you want to remove ${_medicines[index].name}?',
      confirmText: AppStrings.remove,
      icon: Icons.delete,
      iconColor: AppColors.error,
      isDangerous: true,
    );

    if (confirmed == true) {
      setState(() {
        _medicines.removeAt(index);
      });

      if (_medicines.isEmpty && mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _saveMedicines() async {
    if (_medicines.isEmpty) return;

    setState(() => _isSaving = true);

    final medicineProvider = context.read<MedicineProvider>();
    int savedCount = 0;
    int failedCount = 0;

    for (var aiMedicine in _medicines) {
      final medicineData = aiMedicine.toMedicineMap();
      
      final medicine = MedicineModel(
        name: medicineData['name'],
        dosage: medicineData['dosage'],
        type: medicineData['type'],
        frequency: medicineData['frequency'],
        startDate: medicineData['startDate'],
        endDate: medicineData['endDate'],
        reminderTimes: List<String>.from(medicineData['reminderTimes']),
        instructions: medicineData['instructions'],
      );

      final success = await medicineProvider.addMedicine(medicine);
      if (success) {
        savedCount++;
      } else {
        failedCount++;
      }
    }

    setState(() => _isSaving = false);

    if (mounted) {
      // Clear AI provider data
      context.read<AIProvider>().clearDetectedMedicines();

      await SuccessDialog.show(
        context: context,
        title: 'Medicines Added!',
        message: failedCount == 0
            ? 'Successfully added $savedCount medicine${savedCount > 1 ? 's' : ''}'
            : 'Added $savedCount medicine${savedCount > 1 ? 's' : ''}. Failed to add $failedCount.',
        onPressed: () {
          // Close all screens and go to home
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      );
    }
  }
}