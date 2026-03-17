import 'package:hive_flutter/hive_flutter.dart';

class DatabaseService {
  static const String _tasksBoxName = 'tasks';
  static const String _settingsBoxName = 'settings';

  /// Initialize Hive database
  static Future<void> initializeDatabase() async {
    try {
      // Initialize Hive
      await Hive.initFlutter();

      // Open boxes
      await Hive.openBox(_tasksBoxName);
      await Hive.openBox(_settingsBoxName);
    } catch (e) {
      throw DatabaseInitializationException(
        'Failed to initialize database: $e',
      );
    }
  }

  /// Get tasks box
  static Box<dynamic> getTasksBox() {
    return Hive.box(_tasksBoxName);
  }

  /// Get settings box
  static Box<dynamic> getSettingsBox() {
    return Hive.box(_settingsBoxName);
  }

  /// Close all boxes
  static Future<void> closeDatabase() async {
    await Hive.close();
  }
}

class DatabaseInitializationException implements Exception {
  final String message;

  DatabaseInitializationException(this.message);

  @override
  String toString() => message;
}
