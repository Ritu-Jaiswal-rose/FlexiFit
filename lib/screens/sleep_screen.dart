import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/services/database_service.dart';
import '../core/services/ai_service.dart';

class SleepScreen extends StatefulWidget {
  const SleepScreen({super.key});

  @override
  State<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends State<SleepScreen> {
  final TextEditingController _hoursController = TextEditingController();
  DateTime _entryDate = DateTime.now();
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
      'sleep',
      DateFormat('yyyy-MM-dd').format(_range.start),
      DateFormat('yyyy-MM-dd').format(_range.end),
    );
    setState(() => _chartData = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sleep Analysis")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 1. DATE RANGE SELECTOR
            _buildDateRangePicker(),
            const SizedBox(height: 20),

            // 2. TREND GRAPH
            _buildBarChart(),
            const Divider(height: 40),

            // 3. MANUAL DATA ENTRY (PRESERVED)
            const Text(
              "Log Sleep Hours",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ListTile(
              title: Text(
                "Date: ${DateFormat('yyyy-MM-dd').format(_entryDate)}",
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                DateTime? d = await showDatePicker(
                  context: context,
                  initialDate: _entryDate,
                  firstDate: DateTime(2024),
                  lastDate: DateTime.now(),
                );
                if (d != null) setState(() => _entryDate = d);
              },
            ),
            TextField(
              controller: _hoursController,
              decoration: const InputDecoration(
                labelText: "Hours Slept",
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await DatabaseService().logData('sleep', {
                    'date': DateFormat('yyyy-MM-dd').format(_entryDate),
                    'hours': double.tryParse(_hoursController.text) ?? 0.0,
                  });
                  _loadData(); // Refresh graph
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Sleep data saved!")),
                  );
                },
                child: const Text("Save Entry"),
              ),
            ),
            const SizedBox(height: 30),

            // 4. AI TIPS (PRESERVED)
            _buildAITipSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return ActionChip(
      avatar: const Icon(Icons.date_range, size: 18),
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
                      toY: (e.value['hours'] ?? 0).toDouble(),
                      color: Colors.indigo,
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
      (sum, item) => sum + (item['hours'] ?? 0),
    );
    return FutureBuilder<String>(
      future: AIService.getLiveTip(
        "Sleep",
        "Recorded $total total hours in selected range.",
      ),
      builder: (context, snap) => Card(
        color: Colors.indigo[50],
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
