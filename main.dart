import 'package:flutter/material.dart';
import 'package:nombre_x/second_view.dart';
import 'package:nombre_x/third_view.dart';
import 'package:nombre_x/fourth_view.dart';
import 'package:nombre_x/data/calorie_repository.dart';
import 'package:nombre_x/data/models.dart';
import 'package:intl/intl.dart'; // Para formatear números

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Navegación Flutter',
    home: FirstRoute(),
  ));
}

class FirstRoute extends StatefulWidget {
  const FirstRoute({super.key});

  @override
  State<FirstRoute> createState() => _FirstRouteState();
}

class _FirstRouteState extends State<FirstRoute> {
  int _currentDayNetCalories = 0;
  final CalorieRepository _repository = CalorieRepository();

  @override
  void initState() {
    super.initState();
    _loadCurrentDayCalories();
  }

  Future<void> _loadCurrentDayCalories() async {
    final today = DateTime.now();
    final record = await _repository.getRecordForDate(today);
    setState(() {
      _currentDayNetCalories = record?.netCalories ?? 0;
    });
  }

  // Este método se llamará cuando se regrese de una vista que modificó las calorías
  Future<void> _refreshCalories() async {
    await _loadCurrentDayCalories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pantalla Principal')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔹 Texto con las calorías netas del día actual
            Align(
              alignment: Alignment.topCenter,
              child: Text(
                '${NumberFormat.compact().format(_currentDayNetCalories)} Kcal', // Formateo
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _currentDayNetCalories >= 0 ? Colors.green : Colors.red, // Color dinámico
                ),
              ),
            ),
            const SizedBox(height: 40),

            // 🔹 Botones existentes
            ElevatedButton.icon(
              icon: const Icon(Icons.pie_chart),
              label: const Text('Ver Gráfico y Calendario'),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NavigationExample()),
                );
                _refreshCalories(); // Refresca al regresar
              },
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              icon: const Icon(Icons.restaurant),
              label: const Text('Ver Comidas'),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ThirdRoute()),
                );
                _refreshCalories(); // Refresca al regresar
              },
            ),
            const SizedBox(height: 16),

            ElevatedButton.icon(
              icon: const Icon(Icons.fitness_center),
              label: const Text('Ver Ejercicio'),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const FourthRoute()),
                );
                _refreshCalories(); // Refresca al regresar
              },
            ),
          ],
        ),
      ),
    );
  }
}