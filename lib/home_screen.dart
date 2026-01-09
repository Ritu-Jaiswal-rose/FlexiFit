// lib/home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'core/services/database_service.dart';
import 'core/services/ai_service.dart';
import 'screens/steps_screen.dart';
import 'screens/sleep_screen.dart';
import 'screens/workout_screen.dart';
import 'screens/water_screen.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTimeRange _selectedRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 0)), // Today
    end: DateTime.now(),
  );

  Map<String, double> _totals = {
    "steps": 0,
    "sleep": 0,
    "workout": 0,
    "water": 0,
  };
  List<Map<String, dynamic>> _healthTrends = [];

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final db = DatabaseService();
    String start = DateFormat('yyyy-MM-dd').format(_selectedRange.start);
    String end = DateFormat('yyyy-MM-dd').format(_selectedRange.end);

    double steps = await db.getSumRange('steps', 'count', start, end);
    double sleep = await db.getSumRange('sleep', 'hours', start, end);
    double workout = await db.getSumRange('workout', 'duration', start, end);
    double water = await db.getSumRange('water', 'liters', start, end);

    final trends = await db.getDataRange('health_status', start, end);

    setState(() {
      _totals = {
        "steps": steps,
        "sleep": sleep,
        "workout": workout,
        "water": water,
      };
      _healthTrends = trends;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Welcome, User"),
        actions: [IconButton(icon: Icon(Icons.logout), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Date Range Selector
            _buildDateSelector(),
            const SizedBox(height: 20),

            // Section 1: Quick Access
            _buildSectionHeader("Quick Access", Icons.grid_view),
            GridView.count(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.4,
              children: [
                _statCard(
                  "Steps",
                  "${_totals['steps']!.toInt()}",
                  "Steps",
                  Colors.blue,
                  StepsScreen(),
                ),
                _statCard(
                  "Sleep Time",
                  "${_totals['sleep']}",
                  "Hrs",
                  Colors.indigo,
                  SleepScreen(),
                ),
                _statCard(
                  "Water Intake",
                  "${_totals['water']} L",
                  "Litres",
                  Colors.cyan,
                  WaterScreen(),
                ),
                _statCard(
                  "Workouts",
                  "${_totals['workout']}",
                  "Hrs",
                  Colors.orange,
                  WorkoutScreen(),
                ),
              ],
            ),

            // Section 2: Mental & Physical Health Trends
            const SizedBox(height: 20),
            _buildSectionHeader(
              "Mental & Physical Health Status",
              Icons.trending_up,
            ),
            _buildTrendChart(),

            // Section 3: AI Combined Tips
            const SizedBox(height: 20),
            _buildSectionHeader("AI Tips & Suggestions", Icons.auto_awesome),
            _buildCombinedAITips(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime.now().subtract(Duration(days: 90)),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          setState(() => _selectedRange = picked);
          _loadAllData();
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "From: ${DateFormat('MMM dd, yyyy').format(_selectedRange.start)}",
            ),
            Icon(Icons.arrow_drop_down),
            Text(
              "To: ${DateFormat('MMM dd, yyyy').format(_selectedRange.end)}",
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    String title,
    String val,
    String unit,
    Color col,
    Widget screen,
  ) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (c) => screen),
        ).then((_) => _loadAllData()),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, color: col),
              ),
              const Spacer(),
              Text(
                val,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(unit, style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendChart() {
    return Container(
      height: 200,
      margin: EdgeInsets.symmetric(vertical: 10),
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: _healthTrends
                  .asMap()
                  .entries
                  .map(
                    (e) => FlSpot(
                      e.key.toDouble(),
                      e.value['physical'].toDouble(),
                    ),
                  )
                  .toList(),
              color: Colors.green,
            ),
            LineChartBarData(
              spots: _healthTrends
                  .asMap()
                  .entries
                  .map(
                    (e) =>
                        FlSpot(e.key.toDouble(), e.value['mental'].toDouble()),
                  )
                  .toList(),
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  // Fitness Trend Chart Added

  Widget _buildCombinedAITips() {
    String contextStr =
        "Steps: ${_totals['steps']}, Sleep: ${_totals['sleep']}, Water: ${_totals['water']}";
    return FutureBuilder<String>(
      future: AIService.getLiveTip("General Health", contextStr),
      builder: (context, snap) => Card(
        color: Colors.blue[50],
        child: ListTile(title: Text(snap.data ?? "Gathering insights...")),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20),
          SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
