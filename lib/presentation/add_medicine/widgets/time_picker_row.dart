import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/date_time_utils.dart';

class TimePickerRow extends StatefulWidget {
  final List<DateTime> times;
  final ValueChanged<List<DateTime>> onTimesChanged;

  const TimePickerRow({
    super.key,
    required this.times,
    required this.onTimesChanged,
  });

  @override
  State<TimePickerRow> createState() => _TimePickerRowState();
}

class _TimePickerRowState extends State<TimePickerRow> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.reminderTimes,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            TextButton.icon(
              onPressed: _addTime,
              icon: const Icon(Icons.add, size: 18),
              label: const Text(AppStrings.addTime),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceS),
        
        if (widget.times.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border, style: BorderStyle.solid),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Center(
              child: Text(
                'No reminder times added yet',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ),
          )
        else
          Wrap(
            spacing: AppDimensions.spaceS,
            runSpacing: AppDimensions.spaceS,
            children: widget.times.asMap().entries.map((entry) {
              return _buildTimeChip(entry.key, entry.value);
            }).toList(),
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
            _buildQuickTimeChip('08:00', 'Morning'),
            _buildQuickTimeChip('13:00', 'Afternoon'),
            _buildQuickTimeChip('20:00', 'Evening'),
            _buildQuickTimeChip('22:00', 'Night'),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeChip(int index, DateTime time) {
    final timeString = DateTimeUtils.formatTime(time);
    final period = DateTimeUtils.getTimePeriod(time);

    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getPeriodIcon(period),
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            timeString,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: () => _removeTime(index),
      backgroundColor: AppColors.primary.withOpacity(0.1),
    );
  }

  Widget _buildQuickTimeChip(String time, String label) {
    return ActionChip(
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            time,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
            ),
          ),
        ],
      ),
      onPressed: () => _addQuickTime(time),
      backgroundColor: AppColors.secondary.withOpacity(0.1),
      labelStyle: const TextStyle(
        color: AppColors.secondary,
      ),
    );
  }

  IconData _getPeriodIcon(String period) {
    switch (period) {
      case 'Morning':
        return Icons.wb_sunny;
      case 'Afternoon':
        return Icons.wb_cloudy;
      case 'Evening':
        return Icons.wb_twilight;
      case 'Night':
        return Icons.nightlight;
      default:
        return Icons.access_time;
    }
  }

  Future<void> _addTime() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final newTime = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      // Check if time already exists
      final exists = widget.times.any((time) =>
          time.hour == newTime.hour && time.minute == newTime.minute);

      if (!exists) {
        final updatedTimes = List<DateTime>.from(widget.times)..add(newTime);
        updatedTimes.sort((a, b) => a.compareTo(b));
        widget.onTimesChanged(updatedTimes);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This time is already added')),
        );
      }
    }
  }

  void _addQuickTime(String timeString) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now = DateTime.now();
    final newTime = DateTime(now.year, now.month, now.day, hour, minute);

    // Check if time already exists
    final exists = widget.times.any((time) =>
        time.hour == newTime.hour && time.minute == newTime.minute);

    if (!exists) {
      final updatedTimes = List<DateTime>.from(widget.times)..add(newTime);
      updatedTimes.sort((a, b) => a.compareTo(b));
      widget.onTimesChanged(updatedTimes);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This time is already added')),
      );
    }
  }

  void _removeTime(int index) {
    final updatedTimes = List<DateTime>.from(widget.times)..removeAt(index);
    widget.onTimesChanged(updatedTimes);
  }
}