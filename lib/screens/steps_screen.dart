// lib/screens/steps_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/services/database_service.dart';
import '../core/services/ai_service.dart';

class StepsScreen extends StatefulWidget {
  const StepsScreen({super.key});
  @override
  State<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends State<StepsScreen> {
  DateTimeRange _range = DateTimeRange(
    start: DateTime.now().subtract(Duration(days: 6)),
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
      'steps',
      DateFormat('yyyy-MM-dd').format(_range.start),
      DateFormat('yyyy-MM-dd').format(_range.end),
    );
    setState(() => _chartData = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Step Tracker")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildDateRangePicker(),
            const SizedBox(height: 20),
            _buildBarChart(),
            const SizedBox(height: 20),
            _buildAITipSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return ActionChip(
      label: Text(
        "${DateFormat('MMMd').format(_range.start)} - ${DateFormat('MMMd').format(_range.end)}",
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
      height: 250,
      child: BarChart(
        BarChartData(
          barGroups: _chartData.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: (e.value['count'] ?? 0).toDouble(),
                  color: Colors.blue,
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAITipSection() {
    double total = _chartData.fold(
      0,
      (sum, item) => sum + (item['count'] ?? 0),
    );
    return FutureBuilder<String>(
      future: AIService.getLiveTip(
        "Steps/Activity",
        "User walked $total steps in this period.",
      ),
      builder: (context, snap) => Card(
        color: Colors.blue[50],
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            snap.data ?? "Loading AI Tip...",
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }
}
