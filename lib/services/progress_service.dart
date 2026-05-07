import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static const String _lastLessonKey = 'last_lesson_';
  static const String _completedLessonsKey = 'completed_lessons_';

  // Save the last lesson visited for a specific language
  static Future<void> saveLastLesson(String languageId, String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastLessonKey + languageId, lessonId);
  }

  // Get the last lesson visited for a specific language
  static Future<String?> getLastLesson(String languageId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastLessonKey + languageId);
  }

  // Mark a lesson as completed
  static Future<void> markLessonAsCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> completed = prefs.getStringList(_completedLessonsKey) ?? [];
    if (!completed.contains(lessonId)) {
      completed.add(lessonId);
      await prefs.setStringList(_completedLessonsKey, completed);
    }
  }

  // Check if a lesson is completed
  static Future<bool> isLessonCompleted(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> completed = prefs.getStringList(_completedLessonsKey) ?? [];
    return completed.contains(lessonId);
  }

  // Get all completed lessons
  static Future<List<String>> getCompletedLessons() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_completedLessonsKey) ?? [];
  }
}
