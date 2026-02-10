import '../models/reminder_model.dart';
import '../models/intake_history_model.dart';
import '../local/reminder_dao.dart';
import '../local/history_dao.dart';

class ReminderRepository {
  final ReminderDao _reminderDao = ReminderDao();
  final HistoryDao _historyDao = HistoryDao();

  // Get all reminders
  Future<List<ReminderModel>> getAllReminders() async {
    try {
      return await _reminderDao.getUpcomingReminders();
    } catch (e) {
      print('Error getting all reminders: $e');
      return [];
    }
  }

  // Get reminder by ID
  Future<ReminderModel?> getReminderById(int id) async {
    try {
      return await _reminderDao.getReminderById(id);
    } catch (e) {
      print('Error getting reminder by id: $e');
      return null;
    }
  }

  // Get reminders by medicine ID
  Future<List<ReminderModel>> getRemindersByMedicineId(int medicineId) async {
    try {
      return await _reminderDao.getRemindersByMedicineId(medicineId);
    } catch (e) {
      print('Error getting reminders by medicine id: $e');
      return [];
    }
  }

  // Get reminders for a specific date
  Future<List<ReminderModel>> getRemindersForDate(DateTime date) async {
    try {
      return await _reminderDao.getRemindersForDate(date);
    } catch (e) {
      print('Error getting reminders for date: $e');
      return [];
    }
  }

  // Get upcoming reminders
  Future<List<ReminderModel>> getUpcomingReminders({int limit = 50}) async {
    try {
      return await _reminderDao.getUpcomingReminders();
    } catch (e) {
      print('Error getting upcoming reminders: $e');
      return [];
    }
  }

  // Get overdue reminders
  Future<List<ReminderModel>> getOverdueReminders() async {
    try {
      return await _reminderDao.getOverdueReminders();
    } catch (e) {
      print('Error getting overdue reminders: $e');
      return [];
    }
  }

  // Mark reminder as taken
 // Mark reminder as taken
Future<bool> markReminderAsTaken(ReminderModel reminder, {String? notes}) async {
  try {
    // Check if reminder has an ID
    if (reminder.id == null) {
      print('Cannot mark reminder as taken: reminder ID is null');
      return false;
    }

    // Update reminder
    await _reminderDao.markAsTaken(reminder.id!);

    // Log in history
    final history = IntakeHistoryModel(
      medicineId: reminder.medicineId,
      reminderId: reminder.id, // No need for ! here since we checked above
      scheduledTime: reminder.scheduledTime,
      actualTime: DateTime.now(),
      wasTaken: true,
      notes: notes,
    );
    await _historyDao.insert(history);

    return true;
  } catch (e) {
    print('Error marking reminder as taken: $e');
    return false;
  }
}

// Mark reminder as skipped
Future<bool> markReminderAsSkipped(ReminderModel reminder, {String? notes}) async {
  try {
    // Check if reminder has an ID
    if (reminder.id == null) {
      print('Cannot mark reminder as skipped: reminder ID is null');
      return false;
    }

    // Update reminder
    await _reminderDao.markAsSkipped(reminder.id!);

    // Log in history
    final history = IntakeHistoryModel(
      medicineId: reminder.medicineId,
      reminderId: reminder.id, // No need for ! here since we checked above
      scheduledTime: reminder.scheduledTime,
      actualTime: null, // This is now allowed since we made it nullable
      wasTaken: false,
      notes: notes,
    );
    await _historyDao.insert(history);

    return true;
  } catch (e) {
    print('Error marking reminder as skipped: $e');
    return false;
  }
}

  // Get statistics
  Future<Map<String, dynamic>> getStatistics(DateTime startDate, DateTime endDate) async {
    try {
      final stats = await _reminderDao.getStatistics(startDate, endDate);
      
      // Calculate adherence rate
      final total = stats['total'] ?? 0;
      final taken = stats['taken'] ?? 0;
      final adherenceRate = total > 0 ? (taken / total) * 100 : 0.0;

      return {
        'total': total,
        'taken': taken,
        'missed': stats['missed'] ?? 0,
        'pending': stats['pending'] ?? 0,
        'adherenceRate': adherenceRate,
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {
        'total': 0,
        'taken': 0,
        'missed': 0,
        'pending': 0,
        'adherenceRate': 0.0,
      };
    }
  }

  // Get today's statistics
  Future<Map<String, dynamic>> getTodayStatistics() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1)).subtract(const Duration(seconds: 1));
    return await getStatistics(startOfDay, endOfDay);
  }

  // Get this week's statistics
  Future<Map<String, dynamic>> getWeekStatistics() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfDay = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = startOfDay.add(const Duration(days: 7));
    return await getStatistics(startOfDay, endOfWeek);
  }

  // Get this month's statistics
  Future<Map<String, dynamic>> getMonthStatistics() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
    return await getStatistics(startOfMonth, endOfMonth);
  }

  // Delete reminder
  Future<bool> deleteReminder(int id) async {
    try {
      await _reminderDao.deleteReminder(id);
      return true;
    } catch (e) {
      print('Error deleting reminder: $e');
      return false;
    }
  }

  // Update reminder
  Future<bool> updateReminder(ReminderModel reminder) async {
    try {
      await _reminderDao.updateReminder(reminder);
      return true;
    } catch (e) {
      print('Error updating reminder: $e');
      return false;
    }
  }
}