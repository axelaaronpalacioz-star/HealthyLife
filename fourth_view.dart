import 'package:flutter/material.dart';
// import 'package:your_app_name/main.dart'; // Eliminada
import 'package:nombre_x/data/calorie_repository.dart';
import 'package:nombre_x/data/models.dart';
import 'package:intl/intl.dart';

class FourthRoute extends StatefulWidget {
  const FourthRoute({super.key});

  @override
  State<FourthRoute> createState() => _FourthRouteState();
}

class _FourthRouteState extends State<FourthRoute> {
  final CalorieRepository _repository = CalorieRepository();
  DailyCalorieRecord? _currentDayRecord;
  final DateTime _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadDailyRecord();
  }

  Future<void> _loadDailyRecord() async {
    final record = await _repository.getRecordForDate(_today);
    setState(() {
      _currentDayRecord = record ?? DailyCalorieRecord(date: _today);
    });
  }

  Future<void> _addExercise(Exercise exercise) async {
    if (_currentDayRecord != null) {
      final updatedBurnedCalories = List<Exercise>.from(_currentDayRecord!.burnedCalories)..add(exercise);
      final updatedRecord = _currentDayRecord!.copyWith(
        burnedCalories: updatedBurnedCalories,
      );
      await _repository.saveDailyRecord(updatedRecord);
      _loadDailyRecord();
    }
  }

  Future<void> _removeExercise(Exercise exerciseToRemove) async {
    if (_currentDayRecord != null) {
      final updatedBurnedCalories = _currentDayRecord!.burnedCalories
          .where((exercise) => exercise.id != exerciseToRemove.id)
          .toList();
      final updatedRecord = _currentDayRecord!.copyWith(
        burnedCalories: updatedBurnedCalories,
      );
      await _repository.saveDailyRecord(updatedRecord);
      _loadDailyRecord();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBurnedCalories = _currentDayRecord?.burnedCalories
            .fold(0, (sum, exercise) => sum + exercise.caloriesBurned) ??
        0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ejercicio'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Usa Navigator.pop para simplemente volver a la pantalla anterior
            // (que debería ser FirstRoute si se navegó desde allí).
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final selectedExercise = await showModalBottomSheet<Exercise?>(
                context: context,
                builder: (context) =>  _EjercicioModal(),
              );
              if (selectedExercise != null) {
                _addExercise(selectedExercise);
              }
            },
          ),
        ],
      ),
      body: _currentDayRecord == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Expanded(
                    child: _currentDayRecord!.burnedCalories.isEmpty
                        ? const Center(
                            child: Text(
                                'Aún no has registrado ejercicios para hoy.',
                                style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            itemCount:
                                _currentDayRecord!.burnedCalories.length,
                            itemBuilder: (context, i) {
                              final exercise =
                                  _currentDayRecord!.burnedCalories[i];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: const Icon(Icons.fitness_center),
                                  title: Text(exercise.name),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('-${exercise.caloriesBurned} kcal'),
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle,
                                            color: Colors.red),
                                        onPressed: () =>
                                            _removeExercise(exercise),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const Divider(),
                  Text(
                    'Total Quemado Hoy: ${totalBurnedCalories} kcal',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
    );
  }
}

class _EjercicioModal extends StatelessWidget {
   _EjercicioModal({super.key});

  // Eliminado 'const' de la lista porque los objetos Exercise no tienen un constructor const
  final List<Exercise> predefinedExercises = [
    Exercise(name: 'Correr (30 min)', caloriesBurned: 300),
    Exercise(name: 'Nadar (30 min)', caloriesBurned: 250),
    Exercise(name: 'Bicicleta (30 min)', caloriesBurned: 200),
    Exercise(name: 'Saltar cuerda (15 min)', caloriesBurned: 150),
    Exercise(name: 'Pesas (45 min)', caloriesBurned: 280),
    Exercise(name: 'Yoga (60 min)', caloriesBurned: 180),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Agregar Ejercicio',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: predefinedExercises.length,
            itemBuilder: (context, i) {
              final exercise = predefinedExercises[i];
              return ListTile(
                title: Text(exercise.name),
                trailing: Text('-${exercise.caloriesBurned} kcal'),
                onTap: () {
                  Navigator.pop(context, exercise);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}