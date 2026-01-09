import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/services/database_service.dart';
import '../core/services/ai_service.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  String _selectedWorkout = 'Cardio';
  final TextEditingController _durationController = TextEditingController();
  DateTimeRange _range = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 6)),
    end: DateTime.now(),
  );
  List<Map<String, dynamic>> _chartData = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DatabaseService().getDataRange(
      'workout',
      DateFormat('yyyy-MM-dd').format(_range.start),
      DateFormat('yyyy-MM-dd').format(_range.end),
    );
    setState(() => _chartData = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Workouts")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildDateRangePicker(),
            const SizedBox(height: 20),
            _buildBarChart(),
            const Divider(height: 40),

            // MANUAL ENTRY SECTION (PRESERVED)
            const Text(
              "Log Manual Workout",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            DropdownButtonFormField<String>(
              value: _selectedWorkout,
              decoration: const InputDecoration(labelText: "Workout Type"),
              items: <String>['Cardio', 'Strength', 'Yoga'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) =>
                  setState(() => _selectedWorkout = newValue!),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: "Duration (mins)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
                  await DatabaseService().logData('workout', {
                    'date': today,
                    'type': _selectedWorkout,
                    'duration':
                        (double.tryParse(_durationController.text) ?? 0) /
                        60, // Hours
                  });
                  _loadData();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Workout logged!")),
                  );
                },
                child: const Text("Log Workout"),
              ),
            ),
            const SizedBox(height: 30),
            _buildAITipSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return ActionChip(
      avatar: const Icon(Icons.fitness_center, size: 18),
      label: Text(
        "${DateFormat('MMM d').format(_range.start)} - ${DateFormat('MMM d').format(_range.end)}",
      ),
      onPressed: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() => _range = picked);
          _loadData();
        }
      },
    );
  }

  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          barGroups: _chartData
              .asMap()
              .entries
              .map(
                (e) => BarChartGroupData(
                  x: e.key,
                  barRods: [
                    BarChartRodData(
                      toY: (e.value['duration'] ?? 0).toDouble(),
                      color: Colors.orange,
                      width: 15,
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildAITipSection() {
    return FutureBuilder<String>(
      future: AIService.getLiveTip(
        "Workout",
        "Focusing on $_selectedWorkout type workouts.",
      ),
      builder: (context, snapshot) => Card(
        color: Colors.orange[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            snapshot.data ?? "Loading advice...",
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }
}
