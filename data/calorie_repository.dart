// lib/data/calorie_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // Importación corregida
import 'package:nombre_x/data/models.dart'; // Importación corregida (¡cambia your_app_name!)

class CalorieRepository {
  static const String _calorieRecordsKey = 'dailyCalorieRecords';

  Future<void> saveDailyRecord(DailyCalorieRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final allRecords = await getDailyRecords();

    final recordDateString = record.date.toIso8601String().substring(0, 10);

    final existingIndex = allRecords.indexWhere(
        (r) => r.date.toIso8601String().substring(0, 10) == recordDateString);

    if (existingIndex != -1) {
      allRecords[existingIndex] = record;
    } else {
      allRecords.add(record);
    }

    final jsonString = json.encode(allRecords.map((r) => r.toJson()).toList());
    await prefs.setString(_calorieRecordsKey, jsonString);
  }

  Future<DailyCalorieRecord?> getRecordForDate(DateTime date) async {
    final allRecords = await getDailyRecords();
    final dateString = date.toIso8601String().substring(0, 10);
    return allRecords.firstWhereOrNull(
        (r) => r.date.toIso8601String().substring(0, 10) == dateString);
  }

  Future<List<DailyCalorieRecord>> getDailyRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_calorieRecordsKey);

    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((json) => DailyCalorieRecord.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}

extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}