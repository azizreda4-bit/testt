import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/blacklist_model.dart';

class BlacklistScreen extends StatefulWidget {
  const BlacklistScreen({super.key});

  @override
  State<BlacklistScreen> createState() => _BlacklistScreenState();
}

class _BlacklistScreenState extends State<BlacklistScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadBlacklist();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BlacklistModel> _filtered(List<BlacklistModel> all) {
    if (_searchQuery.isEmpty) return all;
    return all.where((b) => b.value.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final filtered = _filtered(provider.blacklist);

        return Scaffold(
          body: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                floating: true,
                title: const Text('Blacklist'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: () => provider.loadBlacklist(refresh: true),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(64),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search blacklisted entries...',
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
            body: _buildBody(context, provider, filtered),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: ThemeConstants.errorColor,
            foregroundColor: Colors.white,
            onPressed: () => _showAddDialog(context, provider),
            icon: const Icon(Icons.block_rounded),
            label: const Text('Add to Blacklist'),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AppProvider provider, List<BlacklistModel> items) {
    if (provider.blacklistState == LoadState.loading && provider.blacklist.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.block_rounded,
        title: _searchQuery.isNotEmpty ? 'No matches found' : 'Blacklist is empty',
        message: _searchQuery.isNotEmpty
            ? 'Try a different search term'
            : 'Add tracking numbers or addresses to block them',
        actionLabel: 'Add Entry',
        onAction: () => _showAddDialog(context, provider),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadBlacklist(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _BlacklistItem(
          item: items[index],
          onRemove: () => _confirmRemove(context, provider, items[index]),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, AppProvider provider) {
    final valueCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    String selectedType = 'tracking_number';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add to Blacklist'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'tracking_number', child: Text('Tracking Number')),
                  DropdownMenuItem(value: 'address', child: Text('Address')),
                  DropdownMenuItem(value: 'recipient', child: Text('Recipient Name')),
                  DropdownMenuItem(value: 'phone', child: Text('Phone Number')),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedType = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: valueCtrl,
                decoration: const InputDecoration(
                  labelText: 'Value *',
                  hintText: 'Enter the value to blacklist',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  hintText: 'Why is this blacklisted?',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ThemeConstants.errorColor),
              onPressed: () async {
                if (valueCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                final ok = await provider.addToBlacklist(
                  valueCtrl.text.trim(),
                  selectedType,
                  reason: reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok ? 'Added to blacklist' : 'Failed to add'),
                    backgroundColor: ok ? ThemeConstants.errorColor : ThemeConstants.warningColor,
                  ));
                }
              },
              child: const Text('Blacklist'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRemove(BuildContext context, AppProvider provider, BlacklistModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from Blacklist'),
        content: Text('Remove "${item.value}" from the blacklist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await provider.removeFromBlacklist(item.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok ? 'Removed from blacklist' : 'Failed to remove'),
                  backgroundColor:
                      ok ? ThemeConstants.successColor : ThemeConstants.errorColor,
                ));
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _BlacklistItem extends StatelessWidget {
  final BlacklistModel item;
  final VoidCallback onRemove;

  const _BlacklistItem({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    IconData typeIcon;
    switch (item.type) {
      case 'address': typeIcon = Icons.location_on_rounded; break;
      case 'recipient': typeIcon = Icons.person_rounded; break;
      case 'phone': typeIcon = Icons.phone_rounded; break;
      default: typeIcon = Icons.qr_code_rounded;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: ThemeConstants.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(typeIcon, size: 20, color: ThemeConstants.errorColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        item.type.replaceAll('_', ' ').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: ThemeConstants.errorColor,
                          fontFamily: 'Inter',
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (item.reason != null) ...[
                        const Text(' · ', style: TextStyle(color: ThemeConstants.textDisabled)),
                        Expanded(
                          child: Text(
                            item.reason!,
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (item.dateAdded != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Added ${AppDateUtils.timeAgo(item.dateAdded)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: ThemeConstants.textDisabled,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
              color: ThemeConstants.errorColor,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
