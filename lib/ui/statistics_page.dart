// J:/flutter/Boszikoszt/lib/ui/statistics_page.dart
// FINAL VERSION WITH THE GRID/COLUMN LAYOUT

import 'package:flutter/material.dart';
import 'dart:math';
import '../data/people_repository.dart';
import 'app_drawer.dart';
import '../main.dart';

// =================================================================================
// SECTION 1: PAINTER AND WIDGET FOR THE TOP BAR CHART (No changes here)
// =================================================================================
class BarChartPainter extends CustomPainter {
  final List<int> dailyCounts;
  final TextStyle labelStyle;
  final Color barColor;
  final List<String> weekdays = const ['H', 'K', 'Sze', 'Cs', 'P'];

  BarChartPainter({
    required this.dailyCounts,
    required this.labelStyle,
    required this.barColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double leftOffset = 30.0;
    final double bottomOffset = 20.0;
    final double topOffset = 20.0;
    final double rightOffset = 10.0;
    final double drawableWidth = size.width - leftOffset - rightOffset;
    final double drawableHeight = size.height - bottomOffset - topOffset;
    final int maxValue = dailyCounts.isEmpty ? 1 : dailyCounts.reduce((a, b) => a > b ? a : b);
    final int yAxisMax = (maxValue < 5) ? 5 : (maxValue + 2);
    final yLabelPaint = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    );
    for (int i = 0; i <= yAxisMax; i++) {
      if (i % 1 == 0 && i != 0) {
        final y = topOffset + drawableHeight - (i / yAxisMax) * drawableHeight;
        yLabelPaint.text = TextSpan(text: '$i', style: labelStyle);
        yLabelPaint.layout();
        yLabelPaint.paint(canvas, Offset(0, y - yLabelPaint.height / 2));
        final gridPaint = Paint()
          ..color = Colors.white.withOpacity(0.2)
          ..strokeWidth = 1.0;
        canvas.drawLine(Offset(leftOffset, y), Offset(size.width - rightOffset, y), gridPaint);
      }
    }
    final barWidth = (drawableWidth / dailyCounts.length) * 0.5;
    final barPaint = Paint()..color = barColor;
    final xLabelPaint = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    final barValuePaint = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    for (int i = 0; i < dailyCounts.length; i++) {
      final barHeight = (dailyCounts[i] / yAxisMax) * drawableHeight;
      final x = leftOffset + (i / dailyCounts.length) * drawableWidth + (drawableWidth / dailyCounts.length) / 2;
      final y = topOffset + drawableHeight - barHeight;
      final barRect = Rect.fromLTWH(x - barWidth / 2, y, barWidth, barHeight);
      canvas.drawRRect(RRect.fromRectAndRadius(barRect, const Radius.circular(4)), barPaint);
      if (dailyCounts[i] > 0) {
        barValuePaint.text = TextSpan(
          text: '${dailyCounts[i]}',
          style: labelStyle.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        );
        barValuePaint.layout();
        barValuePaint.paint(canvas, Offset(x - barValuePaint.width / 2, y - barValuePaint.height - 4));
      }
      xLabelPaint.text = TextSpan(text: weekdays[i], style: labelStyle);
      xLabelPaint.layout();
      xLabelPaint.paint(canvas, Offset(x - xLabelPaint.width / 2, size.height - bottomOffset + 5));
    }
  }

  @override
  bool shouldRepaint(covariant BarChartPainter oldDelegate) {
    return oldDelegate.dailyCounts != dailyCounts;
  }
}

class DailyOrdersBarChart extends StatelessWidget {
  final List<int> dailyCounts;
  const DailyOrdersBarChart({super.key, required this.dailyCounts});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BarChartPainter(
        dailyCounts: dailyCounts,
        labelStyle: Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
        barColor: Colors.deepOrange,
      ),
      size: const Size(double.infinity, 250),
    );
  }
}

// =================================================================================
// ✅ SECTION 2: NEW WIDGET FOR THE GRID CELLS
// =================================================================================
class CountBar extends StatelessWidget {
  final int count;
  final int maxCount;
  final Color color;

  const CountBar({
    super.key,
    required this.count,
    required this.maxCount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final double barHeight = maxCount > 0 ? (count / maxCount) * 60 : 0; // Max height of 60px

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // The count label
        Text(
          '$count',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        // The container for the bar
        Container(
          height: 60,
          width: 25,
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          // This FractionallySizedBox is what creates the bar effect
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: barHeight,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


// =================================================================================
// SECTION 3: DATA HOLDER CLASS (No changes here)
// =================================================================================
class DailyStatistics {
  final List<int> totalOrdersPerDay;
  final Map<String, List<int>> menuOrdersPerDay;

  DailyStatistics({
    required this.totalOrdersPerDay,
    required this.menuOrdersPerDay,
  });
}

// =================================================================================
// SECTION 4: THE MAIN PAGE WIDGET (Logic is updated for the Grid)
// =================================================================================
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  late Future<DailyStatistics> _statisticsFuture;

  final List<String> menuTypes = const ['Leves', 'A menu', 'B menu', 'C menu'];
  final List<String> weekdays = ['Hétfő', 'Kedd', 'Szerda', 'Csütörtök', 'Péntek'];

  @override
  void initState() {
    super.initState();
    _statisticsFuture = _calculateAllStatistics();
  }

  Future<DailyStatistics> _calculateAllStatistics() async {
    final allPeople = await PeopleRepository.instance.getAllPeople();
    final activePeople = allPeople.where((p) => p.active).toList();
    final totalCounts = List<int>.filled(5, 0);
    final Map<String, List<int>> menuCounts = {
      for (var type in menuTypes) type: List<int>.filled(5, 0),
    };
    final slotIndexToMenu = {0: 'Leves', 1: 'A menu', 2: 'B menu', 3: 'C menu'};
    for (final person in activePeople) {
      for (int dayIndex = 0; dayIndex < 5; dayIndex++) {
        if (person.hasOrderOnDay(dayIndex)) {
          totalCounts[dayIndex]++;
          for (int slotIndex = 0; slotIndex < 4; slotIndex++) {
            if (person.getValue(dayIndex, slotIndex) > 0) {
              final menuName = slotIndexToMenu[slotIndex]!;
              menuCounts[menuName]![dayIndex]++;
              break;
            }
          }
        }
      }
    }
    return DailyStatistics(
      totalOrdersPerDay: totalCounts,
      menuOrdersPerDay: menuCounts,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: Routes.statistics),
      appBar: AppBar(
        title: const Text('Statisztikák'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
      ),
      body: FutureBuilder<DailyStatistics>(
        future: _statisticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Hiba az adatok betöltése közben: ${snapshot.error}'));
          }
          final stats = snapshot.data;
          if (stats == null) {
            return const Center(child: Text('Nincsenek megjeleníthető adatok.'));
          }

          // Find the max value across all menu items for consistent bar scaling
          int maxMenuCount = 1;
          stats.menuOrdersPerDay.forEach((key, value) {
            if (value.isNotEmpty) {
              maxMenuCount = max(maxMenuCount, value.reduce(max));
            }
          });

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildContainer(
                title: 'Napi rendelések száma',
                child: DailyOrdersBarChart(dailyCounts: stats.totalOrdersPerDay),
              ),
              const SizedBox(height: 24),

              // ✅ THIS IS THE NEW GRID LAYOUT
              _buildContainer(
                title: 'Rendelések menütípus szerint',
                child: Column(
                  children: [
                    // Header Row (Weekdays)
                    Row(
                      children: [
                        const Expanded(flex: 2, child: SizedBox()), // Spacer for menu names column
                        ...List.generate(5, (index) => Expanded(
                          flex: 3,
                          child: Center(
                            child: Text(
                              weekdays[index],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )),
                      ],
                    ),
                    const Divider(height: 20),
                    // Data Rows (One for each menu type)
                    ...List.generate(menuTypes.length, (menuIndex) {
                      final menuName = menuTypes[menuIndex];
                      final dailyCounts = stats.menuOrdersPerDay[menuName] ?? [];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            // Menu Name Column
                            Expanded(
                              flex: 2,
                              child: Text(
                                menuName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            // Bar Columns for each day
                            ...List.generate(5, (dayIndex) => Expanded(
                              flex: 3,
                              child: Center(
                                child: CountBar(
                                  count: dailyCounts[dayIndex],
                                  maxCount: maxMenuCount,
                                  color: Colors.blue.shade300,
                                ),
                              ),
                            )),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContainer({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}
