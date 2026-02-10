import 'package:flutter/material.dart';
import '../../data/models/reminder_model.dart';
import '../../data/repositories/reminder_repository.dart';

class ReminderProvider with ChangeNotifier {
  final ReminderRepository _repository = ReminderRepository();

  List<ReminderModel> _todayReminders = [];
  List<ReminderModel> _upcomingReminders = [];
  List<ReminderModel> _overdueReminders = [];
  Map<String, dynamic> _statistics = {}; // Changed from Map<String, int>
  bool _isLoading = false;
  String? _error;

  // Getters
  List<ReminderModel> get todayReminders => _todayReminders;
  List<ReminderModel> get upcomingReminders => _upcomingReminders;
  List<ReminderModel> get overdueReminders => _overdueReminders;
  Map<String, dynamic> get statistics => _statistics; // Changed from Map<String, int>
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load reminders for a specific date
  Future<void> loadRemindersForDate(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _todayReminders = await _repository.getRemindersForDate(date);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load upcoming reminders
  Future<void> loadUpcomingReminders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _upcomingReminders = await _repository.getUpcomingReminders();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load overdue reminders
  Future<void> loadOverdueReminders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _overdueReminders = await _repository.getOverdueReminders();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load today's statistics
  Future<void> loadTodayStatistics() async {
    try {
      _statistics = await _repository.getTodayStatistics();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get week statistics
  Future<Map<String, dynamic>> getWeekStatistics() async { // Changed return type
    try {
      return await _repository.getWeekStatistics();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Get month statistics
  Future<Map<String, dynamic>> getMonthStatistics() async { // Changed return type
    try {
      return await _repository.getMonthStatistics();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Mark reminder as taken
  Future<bool> markReminderAsTaken(ReminderModel reminder, {String? notes}) async {
    try {
      final success = await _repository.markReminderAsTaken(reminder, notes: notes);
      if (success) {
        await loadRemindersForDate(DateTime.now());
        await loadTodayStatistics();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mark reminder as skipped
  Future<bool> markReminderAsSkipped(ReminderModel reminder, {String? notes}) async {
    try {
      final success = await _repository.markReminderAsSkipped(reminder, notes: notes);
      if (success) {
        await loadRemindersForDate(DateTime.now());
        await loadTodayStatistics();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}