import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/services/database_service.dart';
import '../core/services/ai_service.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  final TextEditingController _amountController = TextEditingController();
  final DateTime _entryDate = DateTime.now();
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
      'water',
      DateFormat('yyyy-MM-dd').format(_range.start),
      DateFormat('yyyy-MM-dd').format(_range.end),
    );
    setState(() => _chartData = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Water Intake")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDateRangePicker(),
            const SizedBox(height: 20),
            _buildBarChart(),
            const Divider(height: 40),

            // MANUAL ENTRY SECTION
            const Text(
              "Log Water Intake",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: "Liters Drunk",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await DatabaseService().logData('water', {
                    'date': DateFormat('yyyy-MM-dd').format(_entryDate),
                    'liters': double.tryParse(_amountController.text) ?? 0.0,
                  });
                  _loadData();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Hydration logged!")),
                  );
                },
                child: const Text("Log Water"),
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
      avatar: const Icon(Icons.water_drop, size: 18),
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
                      toY: (e.value['liters'] ?? 0).toDouble(),
                      color: Colors.cyan,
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
    double total = _chartData.fold(
      0.0,
      (sum, item) => sum + (item['liters'] ?? 0),
    );
    return FutureBuilder<String>(
      future: AIService.getLiveTip(
        "Hydration",
        "User drank $total liters in this period.",
      ),
      builder: (context, snap) => Card(
        color: Colors.cyan[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            snap.data ?? "Loading AI Tip...",
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }
}
