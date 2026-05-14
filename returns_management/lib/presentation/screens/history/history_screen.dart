import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/history_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadHistory();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HistoryModel> _filteredHistory(List<HistoryModel> all) {
    if (_searchQuery.isEmpty) return all;
    return all
        .where((h) =>
            h.trackingNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            h.action.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final filtered = _filteredHistory(provider.history);

        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                floating: true,
                title: const Text('History'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: () => provider.loadHistory(refresh: true),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(64),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search history...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ),
                ),
              ),
            ],
            body: _buildContent(context, provider, filtered),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AppProvider provider, List<HistoryModel> items) {
    if (provider.historyState == LoadState.loading && provider.history.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const ShimmerCard(height: 80),
      );
    }

    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.history_rounded,
        title: _searchQuery.isNotEmpty ? 'No results found' : 'No history yet',
        message: _searchQuery.isNotEmpty
            ? 'Try a different search'
            : 'Activity history will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadHistory(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _HistoryItem(item: items[index]),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final HistoryModel item;

  const _HistoryItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    IconData icon;
    Color color;
    switch (item.action.toLowerCase()) {
      case 'add':
      case 'added':
      case 'create':
        icon = Icons.add_circle_rounded;
        color = ThemeConstants.successColor;
        break;
      case 'update':
      case 'updated':
      case 'edit':
        icon = Icons.edit_rounded;
        color = ThemeConstants.infoColor;
        break;
      case 'delete':
      case 'deleted':
        icon = Icons.delete_rounded;
        color = ThemeConstants.errorColor;
        break;
      case 'status_change':
      case 'status':
        icon = Icons.swap_horiz_rounded;
        color = ThemeConstants.warningColor;
        break;
      case 'scan':
      case 'scanned':
        icon = Icons.qr_code_scanner_rounded;
        color = ThemeConstants.primaryColor;
        break;
      default:
        icon = Icons.history_rounded;
        color = ThemeConstants.textSecondary;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.trackingNumber,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _buildActionText(item),
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  AppDateUtils.timeAgo(item.timestamp),
                  style: const TextStyle(
                    fontSize: 11,
                    color: ThemeConstants.textSecondary,
                    fontFamily: 'Inter',
                  ),
                ),
                if (item.performedBy != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.performedBy!,
                    style: const TextStyle(
                      fontSize: 10,
                      color: ThemeConstants.textDisabled,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _buildActionText(HistoryModel item) {
    if (item.oldStatus != null && item.newStatus != null) {
      return '${item.action}: ${item.oldStatus} → ${item.newStatus}';
    }
    if (item.newStatus != null) return '${item.action}: ${item.newStatus}';
    return item.action;
  }
}
