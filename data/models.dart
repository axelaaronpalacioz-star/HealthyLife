// lib/data/models.dart
import 'package:flutter/material.dart';

class Food {
  final String name;
  final int calories;
  final String id;

  // El constructor no puede ser const por UniqueKey()
  Food({required this.name, required this.calories, String? id})
      : this.id = id ?? UniqueKey().toString();

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'],
      name: json['name'],
      calories: json['calories'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
    };
  }
}

class Exercise {
  final String name;
  final int caloriesBurned;
  final String id;

  // El constructor no puede ser const por UniqueKey()
  Exercise({required this.name, required this.caloriesBurned, String? id})
      : this.id = id ?? UniqueKey().toString();

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'],
      name: json['name'],
      caloriesBurned: json['caloriesBurned'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'caloriesBurned': caloriesBurned,
    };
  }
}

class DailyCalorieRecord {
  final DateTime date;
  final List<Food> gainedCalories;
  final List<Exercise> burnedCalories;

  DailyCalorieRecord({
    required this.date,
    this.gainedCalories = const [],
    this.burnedCalories = const [],
  });

  int get netCalories {
    final totalGained = gainedCalories.fold<int>(0, (sum, food) => sum + food.calories);
    final totalBurned = burnedCalories.fold<int>(0, (sum, exercise) => sum + exercise.caloriesBurned);
    return totalGained - totalBurned;
  }

  factory DailyCalorieRecord.fromJson(Map<String, dynamic> json) {
    return DailyCalorieRecord(
      date: DateTime.parse(json['date']),
      gainedCalories: (json['gainedCalories'] as List<dynamic>?)
              ?.map((e) => Food.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      burnedCalories: (json['burnedCalories'] as List<dynamic>?)
              ?.map((e) => Exercise.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'gainedCalories': gainedCalories.map((e) => e.toJson()).toList(),
      'burnedCalories': burnedCalories.map((e) => e.toJson()).toList(),
    };
  }

  DailyCalorieRecord copyWith({
    DateTime? date,
    List<Food>? gainedCalories,
    List<Exercise>? burnedCalories,
  }) {
    return DailyCalorieRecord(
      date: date ?? this.date,
      gainedCalories: gainedCalories ?? this.gainedCalories,
      burnedCalories: burnedCalories ?? this.burnedCalories,
    );
  }
}