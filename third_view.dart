import 'package:flutter/material.dart';
import 'package:nombre_x/data/calorie_repository.dart';
import 'package:nombre_x/data/models.dart';
import 'package:intl/intl.dart';

class ThirdRoute extends StatefulWidget {
  const ThirdRoute({super.key});

  @override
  State<ThirdRoute> createState() => _ThirdRouteState();
}

class _ThirdRouteState extends State<ThirdRoute> {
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

  Future<void> _addFood(Food food) async {
    if (_currentDayRecord != null) {
      final updatedGainedCalories = List<Food>.from(_currentDayRecord!.gainedCalories)..add(food);
      final updatedRecord = _currentDayRecord!.copyWith(
        gainedCalories: updatedGainedCalories,
      );
      await _repository.saveDailyRecord(updatedRecord);
      _loadDailyRecord();
    }
  }

  Future<void> _removeFood(Food foodToRemove) async {
    if (_currentDayRecord != null) {
      final updatedGainedCalories = _currentDayRecord!.gainedCalories
          .where((food) => food.id != foodToRemove.id)
          .toList();
      final updatedRecord = _currentDayRecord!.copyWith(
        gainedCalories: updatedGainedCalories,
      );
      await _repository.saveDailyRecord(updatedRecord);
      _loadDailyRecord();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalGainedCalories = _currentDayRecord?.gainedCalories
            .fold(0, (sum, food) => sum + food.calories) ??
        0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comidas y Bebidas'),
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
              final selectedFood = await showModalBottomSheet<Food?>(
                context: context,
                builder: (context) =>  _ComidasModal(),
              );
              if (selectedFood != null) {
                _addFood(selectedFood);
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
                    child: _currentDayRecord!.gainedCalories.isEmpty
                        ? const Center(
                            child: Text(
                                'Aún no has registrado comidas para hoy.',
                                style: TextStyle(color: Colors.grey)))
                        : ListView.separated(
                            itemCount: _currentDayRecord!.gainedCalories.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, i) {
                              final food = _currentDayRecord!.gainedCalories[i];
                              return ListTile(
                                leading: const Icon(Icons.fastfood),
                                title: Text(food.name),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${food.calories} kcal'),
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle,
                                          color: Colors.red),
                                      onPressed: () => _removeFood(food),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  const Divider(),
                  Text(
                    'Total Consumido Hoy: ${totalGainedCalories} kcal',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ComidasModal extends StatelessWidget {
   _ComidasModal({super.key});

  // Eliminado 'const' de la lista porque los objetos Food no tienen un constructor const
  final List<Food> predefinedFoods = [
    Food(name: 'Manzana', calories: 80),
    Food(name: 'Sandwich de Pavo', calories: 250),
    Food(name: 'Café solo', calories: 50),
    Food(name: 'Agua', calories: 0),
    Food(name: 'Porción de Pizza', calories: 300),
    Food(name: 'Ensalada Mixta', calories: 150),
    Food(name: 'Arroz con Pollo', calories: 400),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Agregar Comida',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: predefinedFoods.length,
            itemBuilder: (context, i) {
              final food = predefinedFoods[i];
              return ListTile(
                title: Text(food.name),
                trailing: Text('${food.calories} kcal'),
                onTap: () {
                  Navigator.pop(context, food);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}