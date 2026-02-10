import '../models/medicine_model.dart';
import '../local/medicine_dao.dart';
import '../local/reminder_dao.dart';
import '../../core/services/notification_service.dart';

class MedicineRepository {
  final MedicineDao _medicineDao = MedicineDao();
  final ReminderDao _reminderDao = ReminderDao();
  final NotificationService _notificationService = NotificationService.instance;

  // Get all active medicines
  Future<List<MedicineModel>> getAllActiveMedicines() async {
    return await _medicineDao.getActiveMedicines();
  }

  // Get medicines for a specific date
  Future<List<MedicineModel>> getMedicinesForDate(DateTime date) async {
    return await _medicineDao.getMedicinesForDate(date);
  }

  // Get medicine by ID
  Future<MedicineModel?> getMedicineById(int id) async {
    return await _medicineDao.getMedicineById(id);
  }

  // Add new medicine
  Future<int> addMedicine(MedicineModel medicine) async {
    // Insert medicine
    final medicineId = await _medicineDao.insertMedicine(medicine);
    
    // Generate and schedule reminders
    await _generateAndScheduleReminders(medicine.copyWith(id: medicineId));
    
    return medicineId;
  }

  // Update medicine
  Future<void> updateMedicine(MedicineModel medicine) async {
    // Cancel existing notifications
    await _cancelMedicineNotifications(medicine.id!);
    
    // Update medicine
    await _medicineDao.updateMedicine(medicine);
    
    // Reschedule reminders
    await _generateAndScheduleReminders(medicine);
  }

  // Delete medicine
  Future<void> deleteMedicine(int id) async {
    // Cancel notifications
    await _cancelMedicineNotifications(id);
    
    // Delete reminders
    await _reminderDao.deleteRemindersByMedicineId(id);
    
    // Delete medicine
    await _medicineDao.deleteMedicine(id);
  }

  // Deactivate medicine
  Future<void> deactivateMedicine(int id) async {
    await _cancelMedicineNotifications(id);
    await _medicineDao.deactivateMedicine(id);
  }

  // Activate medicine
  Future<void> activateMedicine(int id) async {
    final medicine = await _medicineDao.getMedicineById(id);
    if (medicine != null) {
      await _medicineDao.activateMedicine(id);
      await _generateAndScheduleReminders(medicine);
    }
  }

  // Search medicines
  Future<List<MedicineModel>> searchMedicines(String query) async {
    return await _medicineDao.searchMedicines(query);
  }

  // Private: Generate and schedule reminders
  Future<void> _generateAndScheduleReminders(MedicineModel medicine) async {
    final reminders = medicine.generateReminders();
    
    for (var reminder in reminders) {
      // Insert reminder into database
      final reminderId = await _reminderDao.insertReminder(reminder);
      
      // Schedule notification
      await _notificationService.scheduleMedicineReminder(
        id: reminderId,
        medicineName: medicine.name,
        dosage: medicine.dosage,
        scheduledTime: reminder.scheduledTime,
      );
    }
  }

  // Private: Cancel all notifications for a medicine
  Future<void> _cancelMedicineNotifications(int medicineId) async {
    final reminders = await _reminderDao.getRemindersByMedicineId(medicineId);
    for (var reminder in reminders) {
      if (reminder.id != null) {
        await _notificationService.cancelNotification(reminder.id!);
      }
    }
  }
}