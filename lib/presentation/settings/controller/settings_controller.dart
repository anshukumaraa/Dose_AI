class SettingsController {
  bool notificationsEnabled = true;
  bool isDarkMode = false;
  String selectedLanguage = 'en';

  void toggleNotifications() {
    notificationsEnabled = !notificationsEnabled;
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
  }

  void setLanguage(String language) {
    selectedLanguage = language;
  }

  void reset() {
    notificationsEnabled = true;
    isDarkMode = false;
    selectedLanguage = 'en';
  }
}