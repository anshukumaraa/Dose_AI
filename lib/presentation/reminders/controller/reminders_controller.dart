import '../../../data/models/reminder_model.dart';

class RemindersController {
  List<ReminderModel> upcomingReminders = [];
  List<ReminderModel> overdueReminders = [];
  bool isLoading = false;
  String? error;

  void setUpcomingReminders(List<ReminderModel> reminders) {
    upcomingReminders = reminders;
  }

  void setOverdueReminders(List<ReminderModel> reminders) {
    overdueReminders = reminders;
  }

  void setLoading(bool loading) {
    isLoading = loading;
  }

  void setError(String? errorMessage) {
    error = errorMessage;
  }

  void reset() {
    upcomingReminders.clear();
    overdueReminders.clear();
    isLoading = false;
    error = null;
  }
}