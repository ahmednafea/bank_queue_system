import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/statistics.dart';

class ComparisonChart extends StatelessWidget {
  final SimulationStatistics singleQueueStats;
  final SimulationStatistics multipleQueuesStats;
  final double singleQueueUtilization;
  final double multipleQueuesUtilization;

  const ComparisonChart({
    super.key,
    required this.singleQueueStats,
    required this.multipleQueuesStats,
    required this.singleQueueUtilization,
    required this.multipleQueuesUtilization,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.multiline_chart,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                Text(
                  'Performance Comparison',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 8),
            _buildChartSection(
              'Average Waiting Time Comparison',
              _buildWaitingTimeChart(),
              context,
            ),
            const SizedBox(height: 24),
            _buildChartSection(
              'Teller Utilization Comparison',
              _buildUtilizationChart(),
              context,
            ),
            const SizedBox(height: 16),
            _buildInsightsCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildChartSection(String title, Widget chart, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 200,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: chart,
        ),
      ],
    );
  }

  Widget _buildWaitingTimeChart() {
    final double maxY = _getMaxYForWaitingTime();
    
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const style = TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
                switch (value.toInt()) {
                  case 0:
                    return Text('Single\nQueue', style: style, textAlign: TextAlign.center);
                  case 1:
                    return Text('Multiple\nQueues', style: style, textAlign: TextAlign.center);
                  default:
                    return const Text('');
                }
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {

                if (value == 0 || value == maxY * 0.25 || value == maxY * 0.5 || 
                    value == maxY * 0.75 || value == maxY) {
                  return Text(
                    '${value.toInt()}s',
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: FlGridData(show: true),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: singleQueueStats.averageWaitingTime,
                color: Colors.blue,
                width: 40,
                borderRadius: BorderRadius.circular(4),
                rodStackItems: [
                  BarChartRodStackItem(
                    0,
                    singleQueueStats.averageWaitingTime,
                    Colors.blue.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: multipleQueuesStats.averageWaitingTime,
                color: Colors.orange,
                width: 40,
                borderRadius: BorderRadius.circular(4),
                rodStackItems: [
                  BarChartRodStackItem(
                    0,
                    multipleQueuesStats.averageWaitingTime,
                    Colors.orange.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      duration: const Duration(milliseconds: 150),
    );
  }

  Widget _buildUtilizationChart() {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 100,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const style = TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                );
                switch (value.toInt()) {
                  case 0:
                    return Text('Single\nQueue', style: style, textAlign: TextAlign.center);
                  case 1:
                    return Text('Multiple\nQueues', style: style, textAlign: TextAlign.center);
                  default:
                    return const Text('');
                }
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == 25 || value == 50 || value == 75 || value == 100) {
                  return Text('${value.toInt()}%', style: const TextStyle(fontSize: 10));
                }
                return const Text('');
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        gridData: FlGridData(show: true),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: singleQueueUtilization,
                color: Colors.blue,
                width: 40,
                borderRadius: BorderRadius.circular(4),
                rodStackItems: [
                  BarChartRodStackItem(
                    0,
                    singleQueueUtilization,
                    Colors.blue.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: multipleQueuesUtilization,
                color: Colors.orange,
                width: 40,
                borderRadius: BorderRadius.circular(4),
                rodStackItems: [
                  BarChartRodStackItem(
                    0,
                    multipleQueuesUtilization,
                    Colors.orange.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      duration: const Duration(milliseconds: 150),
    );
  }

  Widget _buildInsightsCard(BuildContext context) {
    final double waitingTimeDiff = multipleQueuesStats.averageWaitingTime - singleQueueStats.averageWaitingTime;
    final double utilizationDiff = singleQueueUtilization - multipleQueuesUtilization;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'Key Insights',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '• Single queue reduces average waiting time by ${waitingTimeDiff.toStringAsFixed(1)} seconds',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '• Single queue improves teller utilization by ${utilizationDiff.toStringAsFixed(1)}%',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  double _getMaxYForWaitingTime() {
    double maxWaitingTime = [
      singleQueueStats.averageWaitingTime,
      multipleQueuesStats.averageWaitingTime
    ].reduce((a, b) => a > b ? a : b);
    
    return maxWaitingTime * 1.2;
  }
}