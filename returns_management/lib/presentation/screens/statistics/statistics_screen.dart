import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../../core/constants/theme_constants.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                floating: true,
                title: const Text('Statistics'),
                actions: [
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.calendar_today_rounded),
                    onSelected: (period) => provider.loadStatistics(period: period),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'week', child: Text('This Week')),
                      const PopupMenuItem(value: 'month', child: Text('This Month')),
                      const PopupMenuItem(value: 'year', child: Text('This Year')),
                      const PopupMenuItem(value: 'all', child: Text('All Time')),
                    ],
                  ),
                ],
              ),
            ],
            body: _buildContent(context, provider),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AppProvider provider) {
    if (provider.statsState == LoadState.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.statistics.isEmpty) {
      return EmptyState(
        icon: Icons.analytics_outlined,
        title: 'No statistics yet',
        message: 'Statistics will populate as you add parcels',
      );
    }

    final stats = provider.statistics;
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => provider.loadStatistics(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // Period selector chip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ThemeConstants.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: ThemeConstants.primaryColor),
                    const SizedBox(width: 6),
                    Text(
                      _periodLabel(provider.statsPeriod),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ThemeConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary cards
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildMetricCard(
                context,
                'Total Processed',
                _safeStr(stats['total'] ?? stats['totalParcels']),
                Icons.inventory_2_rounded,
                ThemeConstants.primaryColor,
              ),
              _buildMetricCard(
                context,
                'Success Rate',
                '${_safeDouble(stats['successRate'] ?? stats['success_rate']).toStringAsFixed(1)}%',
                Icons.trending_up_rounded,
                ThemeConstants.successColor,
              ),
              _buildMetricCard(
                context,
                'Avg. Processing',
                '${_safeStr(stats['avgProcessingDays'] ?? stats['avg_days'])} days',
                Icons.timer_rounded,
                ThemeConstants.secondaryColor,
              ),
              _buildMetricCard(
                context,
                'Returns',
                _safeStr(stats['returned'] ?? stats['returnedParcels']),
                Icons.assignment_return_rounded,
                ThemeConstants.statusReturned,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Monthly trend chart
          if (_hasList(stats['monthlyData'] ?? stats['monthly']))
            _buildMonthlyChart(context, theme, stats),
          const SizedBox(height: 20),

          // Carrier breakdown
          if (_hasMap(stats['carriers'] ?? stats['byCarrier']))
            _buildCarrierBreakdown(context, theme, stats),
          const SizedBox(height: 20),

          // Category breakdown
          if (_hasMap(stats['categories'] ?? stats['byCategory']))
            _buildCategoryBreakdown(context, theme, stats),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                  ),
                ),
                Text(label, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyChart(
      BuildContext context, ThemeData theme, Map<String, dynamic> stats) {
    final raw = (stats['monthlyData'] ?? stats['monthly']) as List;
    final data = raw.whereType<Map>().toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Monthly Trend', style: theme.textTheme.titleMedium),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (v) => const FlLine(
                      color: Color(0xFFE8ECF0),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= data.length) return const SizedBox();
                          return Text(
                            data[idx]['label']?.toString() ?? '',
                            style: const TextStyle(fontSize: 10, fontFamily: 'Inter'),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data.asMap().entries.map((e) {
                        final v = (e.value['value'] ?? e.value['count'] ?? 0) as num;
                        return FlSpot(e.key.toDouble(), v.toDouble());
                      }).toList(),
                      isCurved: true,
                      color: ThemeConstants.primaryColor,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: ThemeConstants.primaryColor.withOpacity(0.08),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarrierBreakdown(
      BuildContext context, ThemeData theme, Map<String, dynamic> stats) {
    final raw = (stats['carriers'] ?? stats['byCarrier']) as Map;
    final carriers = Map<String, dynamic>.from(raw);
    final total = carriers.values
        .fold<num>(0, (s, v) => s + (v is num ? v : num.tryParse(v.toString()) ?? 0));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('By Carrier', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            ...carriers.entries.take(6).map((entry) {
              final count = (entry.value is num ? entry.value as num : num.tryParse(entry.value.toString()) ?? 0);
              final pct = total > 0 ? count / total : 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key, style: const TextStyle(fontSize: 13, fontFamily: 'Inter')),
                        Text(
                          '${count.toInt()} (${(pct * 100).toStringAsFixed(0)}%)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'Inter',
                            color: ThemeConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct.toDouble(),
                        backgroundColor: ThemeConstants.primaryColor.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(ThemeConstants.primaryColor),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(
      BuildContext context, ThemeData theme, Map<String, dynamic> stats) {
    final raw = (stats['categories'] ?? stats['byCategory']) as Map;
    final categories = Map<String, dynamic>.from(raw);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('By Category', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...categories.entries.take(6).map((entry) {
              final count = entry.value is num
                  ? (entry.value as num).toInt()
                  : int.tryParse(entry.value.toString()) ?? 0;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: ThemeConstants.secondaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.category_rounded,
                      size: 16, color: ThemeConstants.secondaryColor),
                ),
                title: Text(entry.key,
                    style: const TextStyle(fontSize: 13, fontFamily: 'Inter')),
                trailing: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _periodLabel(String period) {
    switch (period) {
      case 'week': return 'This Week';
      case 'month': return 'This Month';
      case 'year': return 'This Year';
      default: return 'All Time';
    }
  }

  String _safeStr(dynamic v) => v?.toString() ?? '0';
  double _safeDouble(dynamic v) {
    if (v == null) return 0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }
  bool _hasList(dynamic v) => v is List && (v as List).isNotEmpty;
  bool _hasMap(dynamic v) => v is Map && (v as Map).isNotEmpty;
}
