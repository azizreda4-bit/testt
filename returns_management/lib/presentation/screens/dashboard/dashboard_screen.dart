import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/stat_card.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/dashboard_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final dashboard = provider.dashboard;
        final isLoading = provider.dashboardState == LoadState.loading;

        return RefreshIndicator(
          onRefresh: () async {
            await provider.loadDashboard();
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                title: const Text('Dashboard'),
                actions: [
                  if (provider.isSyncing)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.sync_rounded),
                      onPressed: () => provider.sync(),
                      tooltip: 'Sync with Google Sheets',
                    ),
                  IconButton(
                    icon: Icon(
                      provider.themeMode == ThemeMode.dark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                    ),
                    onPressed: provider.toggleTheme,
                  ),
                ],
              ),
              if (isLoading && dashboard == null)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                SliverToBoxAdapter(
                  child: _buildSyncBanner(context, provider),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildStatsGrid(context, dashboard),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildStatusChart(context, dashboard),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: _buildWeeklyChart(context, dashboard),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: _buildRecentActivity(context, dashboard),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSyncBanner(BuildContext context, AppProvider provider) {
    if (provider.syncError != null) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ThemeConstants.errorColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(ThemeConstants.radiusSM),
          border: Border.all(color: ThemeConstants.errorColor.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: ThemeConstants.errorColor, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                provider.syncError!,
                style: const TextStyle(
                  color: ThemeConstants.errorColor,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (provider.lastSync != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                size: 14, color: ThemeConstants.successColor),
            const SizedBox(width: 6),
            Text(
              'Last synced ${AppDateUtils.timeAgo(provider.lastSync)}',
              style: const TextStyle(
                fontSize: 12,
                color: ThemeConstants.successColor,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildStatsGrid(BuildContext context, DashboardStats? d) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        StatCard(
          title: 'Total Parcels',
          value: '${d?.totalParcels ?? 0}',
          icon: Icons.inventory_2_rounded,
          color: ThemeConstants.primaryColor,
        ),
        StatCard(
          title: 'Pending',
          value: '${d?.pendingParcels ?? 0}',
          icon: Icons.schedule_rounded,
          color: ThemeConstants.statusPending,
        ),
        StatCard(
          title: 'Delivered',
          value: '${d?.deliveredParcels ?? 0}',
          icon: Icons.check_circle_rounded,
          color: ThemeConstants.statusDelivered,
          subtitle: d != null && d.totalParcels > 0
              ? '${((d.deliveredParcels / d.totalParcels) * 100).toStringAsFixed(0)}%'
              : null,
        ),
        StatCard(
          title: 'Returned',
          value: '${d?.returnedParcels ?? 0}',
          icon: Icons.assignment_return_rounded,
          color: ThemeConstants.statusReturned,
        ),
        StatCard(
          title: "Today's Arrivals",
          value: '${d?.todayParcels ?? 0}',
          icon: Icons.today_rounded,
          color: ThemeConstants.secondaryColor,
        ),
        StatCard(
          title: 'Blacklisted',
          value: '${d?.blacklistedCount ?? 0}',
          icon: Icons.block_rounded,
          color: ThemeConstants.errorColor,
        ),
      ],
    );
  }

  Widget _buildStatusChart(BuildContext context, DashboardStats? d) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (d == null || d.statusDistribution.isEmpty) {
      final fallback = [
        ChartDataPoint(label: 'Pending', value: (d?.pendingParcels ?? 0).toDouble()),
        ChartDataPoint(label: 'Processing', value: (d?.processingParcels ?? 0).toDouble()),
        ChartDataPoint(label: 'Delivered', value: (d?.deliveredParcels ?? 0).toDouble()),
        ChartDataPoint(label: 'Returned', value: (d?.returnedParcels ?? 0).toDouble()),
        ChartDataPoint(label: 'Failed', value: (d?.failedParcels ?? 0).toDouble()),
      ].where((e) => e.value > 0).toList();

      if (fallback.isEmpty) return const SizedBox.shrink();

      return _buildPieChart(context, fallback, isDark, theme);
    }

    return _buildPieChart(context, d.statusDistribution, isDark, theme);
  }

  Widget _buildPieChart(
    BuildContext context,
    List<ChartDataPoint> data,
    bool isDark,
    ThemeData theme,
  ) {
    final colors = [
      ThemeConstants.statusPending,
      ThemeConstants.statusProcessing,
      ThemeConstants.statusDelivered,
      ThemeConstants.statusReturned,
      ThemeConstants.statusFailed,
      ThemeConstants.statusCancelled,
    ];

    final total = data.fold<double>(0, (sum, e) => sum + e.value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status Distribution', style: theme.textTheme.titleMedium),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 50,
                        sections: data.asMap().entries.map((entry) {
                          final color = colors[entry.key % colors.length];
                          return PieChartSectionData(
                            value: entry.value.value,
                            color: color,
                            radius: 40,
                            showTitle: false,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: data.asMap().entries.map((entry) {
                      final color = colors[entry.key % colors.length];
                      final pct = total > 0
                          ? (entry.value.value / total * 100).toStringAsFixed(0)
                          : '0';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${entry.value.label} ($pct%)',
                              style: const TextStyle(fontSize: 12, fontFamily: 'Inter'),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(BuildContext context, DashboardStats? d) {
    final theme = Theme.of(context);
    if (d == null || d.weeklyData.isEmpty) return const SizedBox.shrink();

    final maxY = d.weeklyData.fold<double>(0, (m, e) => e.value > m ? e.value : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weekly Activity', style: theme.textTheme.titleMedium),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  maxY: maxY + 1,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    show: true,
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= d.weeklyData.length) return const SizedBox();
                          return Text(
                            d.weeklyData[idx].label,
                            style: const TextStyle(fontSize: 11, fontFamily: 'Inter'),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: d.weeklyData.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.value,
                          color: ThemeConstants.primaryColor,
                          width: 20,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, DashboardStats? d) {
    final theme = Theme.of(context);
    if (d == null || d.recentActivity.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Activity', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...d.recentActivity.take(5).map((activity) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: ThemeConstants.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_shipping_outlined,
                          size: 18,
                          color: ThemeConstants.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activity.trackingNumber,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              activity.action,
                              style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppDateUtils.timeAgo(activity.timestamp),
                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
