import 'package:flutter/material.dart';
import '../../presentation/splash/splash_screen.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/add_medicine/add_medicine_screen.dart';
import '../../presentation/scan_prescription/scan_prescription_screen.dart';
import '../../presentation/scan_prescription/preview_screen.dart';
import '../../presentation/reminders/reminders_screen.dart';
import '../../presentation/history/history_screen.dart';
import '../../presentation/settings/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  // Route Names
  static const String splash = '/';
  static const String home = '/home';
  static const String addMedicine = '/add-medicine';
  static const String editMedicine = '/edit-medicine';
  static const String scanPrescription = '/scan-prescription';
  static const String previewPrescription = '/preview-prescription';
  static const String reminders = '/reminders';
  static const String history = '/history';
  static const String settings = '/settings';

  // Route Generator
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Use if-else instead of switch for route matching
    final name = settings.name;

    if (name == splash) {
      return MaterialPageRoute(builder: (_) => const SplashScreen());
    } else if (name == home) {
      return MaterialPageRoute(builder: (_) => const HomeScreen());
    } else if (name == addMedicine) {
      final args = settings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (_) => AddMedicineScreen(
          medicine: args?['medicine'],
          isEdit: args?['isEdit'] ?? false,
        ),
      );
    } else if (name == scanPrescription) {
      return MaterialPageRoute(
        builder: (_) => const ScanPrescriptionScreen(),
      );
    } else if (name == previewPrescription) {
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => PreviewScreen(
          imagePath: args['imagePath'],
          medicines: args['medicines'],
        ),
      );
    } else if (name == reminders) {
      return MaterialPageRoute(builder: (_) => const RemindersScreen());
    } else if (name == history) {
      return MaterialPageRoute(builder: (_) => const HistoryScreen());
    } else if (name == settings) {
      return MaterialPageRoute(builder: (_) => const SettingsScreen());
    } else {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: Text('No route defined for $name'),
          ),
        ),
      );
    }
  }

  // Navigation Helpers
  static void navigateToHome(BuildContext context) {
    Navigator.pushReplacementNamed(context, home);
  }

  static void navigateToAddMedicine(BuildContext context, {dynamic medicine, bool isEdit = false}) {
    Navigator.pushNamed(
      context,
      addMedicine,
      arguments: {'medicine': medicine, 'isEdit': isEdit},
    );
  }

  static void navigateToScanPrescription(BuildContext context) {
    Navigator.pushNamed(context, scanPrescription);
  }

  static void navigateToReminders(BuildContext context) {
    Navigator.pushNamed(context, reminders);
  }

  static void navigateToHistory(BuildContext context) {
    Navigator.pushNamed(context, history);
  }

  static void navigateToSettings(BuildContext context) {
    Navigator.pushNamed(context, settings);
  }
}