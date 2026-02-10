import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/date_time_utils.dart';

class TodayScheduleCard extends StatelessWidget {
  final DateTime date;
  final Map<String, dynamic> statistics; // Changed from Map<String, int>

  const TodayScheduleCard({
    super.key,
    required this.date,
    required this.statistics,
  });

  @override
  Widget build(BuildContext context) {
    final total = (statistics['total'] ?? 0) as int;
    final taken = (statistics['taken'] ?? 0) as int;
    final missed = (statistics['missed'] ?? 0) as int;
    final pending = (statistics['pending'] ?? 0) as int;
    final adherenceRate = (statistics['adherenceRate'] ?? 0.0) as double;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.marginM,
        vertical: AppDimensions.marginS,
      ),
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateTimeUtils.isToday(date) ? 'Today\'s Schedule' : 'Schedule',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$total total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceL),

          // Statistics Row
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  'Taken',
                  taken.toString(),
                  Icons.check_circle,
                  Colors.white,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  'Pending',
                  pending.toString(),
                  Icons.schedule,
                  Colors.white70,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  'Missed',
                  missed.toString(),
                  Icons.cancel,
                  Colors.white54,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceL),

          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Adherence Rate',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${adherenceRate.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: total > 0 ? taken / total : 0,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}