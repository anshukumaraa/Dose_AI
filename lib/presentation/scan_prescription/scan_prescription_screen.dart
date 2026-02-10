import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/services/camera_service.dart';
import '../../core/routes/app_routes.dart';
import '../../state/providers/ai_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/confirmation_dialog.dart';

class ScanPrescriptionScreen extends StatefulWidget {
  const ScanPrescriptionScreen({super.key});

  @override
  State<ScanPrescriptionScreen> createState() => _ScanPrescriptionScreenState();
}

class _ScanPrescriptionScreenState extends State<ScanPrescriptionScreen> {
  File? _capturedImage;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.scanPrescription),
        centerTitle: true,
      ),
      body: Consumer<AIProvider>(
        builder: (context, aiProvider, _) {
          if (_capturedImage == null) {
            return _buildCameraPrompt();
          }

          if (aiProvider.isProcessing) {
            return _buildProcessingView(aiProvider);
          }

          if (aiProvider.error != null) {
            return _buildErrorView(aiProvider.error!);
          }

          return _buildImagePreview();
        },
      ),
    );
  }

  Widget _buildCameraPrompt() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 80,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            Text(
              'Scan Your Prescription',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceM),
            Text(
              'Take a clear photo of your prescription.\nMake sure the text is readable.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            PrimaryButton(
              text: AppStrings.takePhoto,
              icon: Icons.camera_alt,
              onPressed: _takePhoto,
            ),
            const SizedBox(height: AppDimensions.spaceM),
            PrimaryButton(
              text: 'Choose from Gallery',
              icon: Icons.photo_library,
              onPressed: _pickFromGallery,
              isOutlined: true,
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            _buildTipsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb_outline,
                color: AppColors.info,
                size: 20,
              ),
              const SizedBox(width: AppDimensions.spaceS),
              Text(
                'Tips for best results:',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.info,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceS),
          _buildTipItem('Ensure good lighting'),
          _buildTipItem('Place prescription on flat surface'),
          _buildTipItem('Avoid shadows and glare'),
          _buildTipItem('Make sure text is clear and readable'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            size: 16,
            color: AppColors.info,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingView(AIProvider aiProvider) {
    String message = AppStrings.processing;
    if (aiProvider.isExtracting) {
      message = AppStrings.extractingText;
    } else if (aiProvider.isAnalyzing) {
      message = AppStrings.analyzingPrescription;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_capturedImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                child: Image.file(
                  _capturedImage!,
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXL),
            ],
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceL),
            Text(
              message,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceM),
            LinearProgressIndicator(
              value: aiProvider.progress,
              backgroundColor: AppColors.primary.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            const SizedBox(height: AppDimensions.spaceS),
            Text(
              '${(aiProvider.progress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(String error) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 60,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceM),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            PrimaryButton(
              text: AppStrings.tryAgain,
              icon: Icons.refresh,
              onPressed: () {
                setState(() {
                  _capturedImage = null;
                });
                context.read<AIProvider>().clearError();
              },
            ),
            const SizedBox(height: AppDimensions.spaceM),
            PrimaryButton(
              text: AppStrings.goBack,
              onPressed: () => Navigator.pop(context),
              isOutlined: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  child: Image.file(
                    _capturedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceM),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingM),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                      ),
                      const SizedBox(width: AppDimensions.spaceS),
                      Expanded(
                        child: Text(
                          'Review the image. Make sure the text is clear and readable.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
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
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: _retakePhoto,
                      icon: const Icon(Icons.camera_alt, size: 20),
                      label: const Text(
                        'Retake',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceM),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _processPrescription,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.check, size: 20),
                      label: Text(
                        _isProcessing ? 'Processing...' : 'Process',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.primary.withOpacity(0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _takePhoto() async {
    final image = await CameraService.instance.takePhoto();
    if (image != null) {
      setState(() => _capturedImage = image);
    }
  }

  Future<void> _pickFromGallery() async {
    final image = await CameraService.instance.pickFromGallery();
    if (image != null) {
      setState(() => _capturedImage = image);
    }
  }

  void _retakePhoto() {
    setState(() => _capturedImage = null);
  }

  Future<void> _processPrescription() async {
    if (_capturedImage == null) return;

    setState(() => _isProcessing = true);

    final aiProvider = context.read<AIProvider>();
    final success = await aiProvider.processPrescriptionImage(_capturedImage!);

    setState(() => _isProcessing = false);

    if (success && mounted) {
      if (aiProvider.detectedMedicines.isEmpty) {
        await ErrorDialog.show(
          context: context,
          title: 'No Medicines Found',
          message: AppStrings.noMedicinesDetected,
        );
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.previewPrescription,
          arguments: {
            'imagePath': _capturedImage!.path,
            'medicines': aiProvider.detectedMedicines,
          },
        );
      }
    }
  }

  @override
  void dispose() {
    // Clean up
    if (_capturedImage != null) {
      _capturedImage!.delete().catchError((_) {});
    }
    super.dispose();
  }
}