import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
// import 'package:your_app_name/main.dart'; // Eliminada, ya que FirstRoute solo se usa en Navigator.pushAndRemoveUntil
import 'package:nombre_x/data/calorie_repository.dart';
import 'package:nombre_x/data/models.dart';
import 'package:intl/intl.dart';

// Necesitamos la referencia a FirstRoute para el Navigator.pushAndRemoveUntil
// La mejor práctica es que FirstRoute sea accesible sin importar todo main.dart
// Pero por ahora, ya que FirstRoute es el home, puedes importarlo directamente si lo necesitas.
// Para evitar un warning de importación no utilizada, si FirstRoute no fuera 'home' y solo una ruta,
// podríamos quitar la importación aquí y pasar FirstRoute por parámetro si se necesitara.
// Pero dado que es tu 'home' inicial, la referencia es necesaria para la navegación hacia atrás.
// Sin embargo, si FirstRoute es solo una 'route' y no la aplicación completa,
// la mejor práctica es pasar el tipo de widget o un Callback.
// Por ahora, para que compile, la mantendremos así si no genera conflicto.
// Si deseas limpiar más, podrías necesitar una referencia global o un RouteGenerator.

import 'main.dart'; // Mantenemos la importación de main.dart por la referencia a FirstRoute

class NavigationExample extends StatefulWidget {
  const NavigationExample({super.key});

  @override
  State<NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationExample> {
  int currentPageIndex = 0;
  DateTime _selectedDate = DateTime.now();
  DailyCalorieRecord? _currentDayRecord;
  final CalorieRepository _repository = CalorieRepository();

  @override
  void initState() {
    super.initState();
    _loadRecordForSelectedDate();
  }

  Future<void> _loadRecordForSelectedDate() async {
    final record = await _repository.getRecordForDate(_selectedDate);
    setState(() {
      _currentDayRecord = record;
    });
  }

  void _goToMain(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const FirstRoute()), // Necesita FirstRoute
      (route) => false,
    );
  }

  void _onDateSelected(DateTime newDate) {
    setState(() {
      _selectedDate = newDate;
    });
    _loadRecordForSelectedDate();
  }

  @override
  Widget build(BuildContext context) {
    final totalGained = _currentDayRecord?.gainedCalories
            .fold<int>(0, (sum, food) => sum + food.calories) ??
        0;
    final totalBurned = _currentDayRecord?.burnedCalories
            .fold<int>(0, (sum, exercise) => sum + exercise.caloriesBurned) ??
        0;
    final netCalories = totalGained - totalBurned;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kcal diarias + Calendario + Gráfico'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Volver al inicio',
          onPressed: () => _goToMain(context),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentPageIndex,
        onDestinationSelected: (index) {
          setState(() => currentPageIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today),
            label: 'Calendario',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart),
            label: 'Gráfico',
          ),
        ],
      ),
      body: [
        Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Fecha: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Calorías Ganadas: ${totalGained} Kcal',
              style: const TextStyle(fontSize: 18, color: Colors.green),
            ),
            Text(
              'Calorías Perdidas: ${totalBurned} Kcal',
              style: const TextStyle(fontSize: 18, color: Colors.red),
            ),
            const SizedBox(height: 20),
            Text(
              'Calorías Netas: ${netCalories} Kcal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: netCalories >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        )),
        Center(
            child: DatePickerExample(
          initialDate: _selectedDate,
          onDateSelected: _onDateSelected,
        )),
        Center(
            child: PieChartExample(
          gainedCalories: totalGained,
          burnedCalories: totalBurned,
        )),
      ][currentPageIndex],
    );
  }
}

class DatePickerExample extends StatefulWidget {
  final DateTime initialDate;
  final Function(DateTime) onDateSelected;

  const DatePickerExample({
    super.key,
    required this.initialDate,
    required this.onDateSelected,
  });
  @override
  State<DatePickerExample> createState() => _DatePickerExampleState();
}

class _DatePickerExampleState extends State<DatePickerExample> {
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      widget.onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _selectedDate != null
              ? 'Fecha seleccionada: ${DateFormat('dd/MM/yyyy').format(_selectedDate!)}'
              : 'No date selected',
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _selectDate,
          child: const Text('Seleccionar fecha'),
        ),
      ],
    );
  }
}

class PieChartExample extends StatelessWidget {
  final int gainedCalories;
  final int burnedCalories;

  const PieChartExample({
    super.key,
    required this.gainedCalories,
    required this.burnedCalories,
  });

  @override
  Widget build(BuildContext context) {
    if (gainedCalories == 0 && burnedCalories == 0) {
      return const Text(
        'No hay datos de calorías para esta fecha.',
        style: TextStyle(fontSize: 16, color: Colors.grey),
      );
    }

    final totalCalories = gainedCalories + burnedCalories;
    final gainedPercentage =
        totalCalories == 0 ? 0 : (gainedCalories / totalCalories) * 100;
    final burnedPercentage =
        totalCalories == 0 ? 0 : (burnedCalories / totalCalories) * 100;

    return SizedBox(
      width: 250,
      height: 250,
      child: PieChart(
        PieChartData(
          sectionsSpace: 4,
          centerSpaceRadius: 60,
          sections: [
            PieChartSectionData(
              color: Colors.green,
              value: gainedCalories.toDouble(),
              title: '${gainedPercentage.toStringAsFixed(1)}%',
              radius: 60,
              titleStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
              badgeWidget: const Icon(Icons.restaurant, color: Colors.white),
              badgePositionPercentageOffset: .98,
            ),
            PieChartSectionData(
              color: Colors.red,
              value: burnedCalories.toDouble(),
              title: '${burnedPercentage.toStringAsFixed(1)}%',
              radius: 60,
              titleStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
              badgeWidget: const Icon(Icons.fitness_center, color: Colors.white),
              badgePositionPercentageOffset: .98,
            ),
          ],
        ),
      ),
    );
  }
}