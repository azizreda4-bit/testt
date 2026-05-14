import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/parcel_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../data/models/parcel_model.dart';
import 'parcel_detail_screen.dart';
import 'add_edit_parcel_screen.dart';

class ParcelsScreen extends StatefulWidget {
  const ParcelsScreen({super.key});

  @override
  State<ParcelsScreen> createState() => _ParcelsScreenState();
}

class _ParcelsScreenState extends State<ParcelsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadParcels(refresh: true);
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<AppProvider>().loadParcels();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          body: NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                floating: true,
                title: const Text('Parcels'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.filter_list_rounded),
                    onPressed: () => _showFilterSheet(context, provider),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(64),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search tracking number or recipient...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.setParcelSearch(null);
                                },
                              )
                            : null,
                      ),
                      onChanged: (v) {
                        setState(() {});
                        if (v.length > 2 || v.isEmpty) {
                          provider.setParcelSearch(v);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
            body: Column(
              children: [
                if (provider.parcelStatusFilter != null) _buildFilterChip(context, provider),
                Expanded(
                  child: _buildParcelList(context, provider),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddParcel(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Parcel'),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(BuildContext context, AppProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Text('Filter:', style: TextStyle(fontSize: 13, fontFamily: 'Inter')),
          const SizedBox(width: 8),
          Chip(
            label: Text(provider.parcelStatusFilter!),
            deleteIcon: const Icon(Icons.close_rounded, size: 16),
            onDeleted: () => provider.setParcelFilter(null),
          ),
        ],
      ),
    );
  }

  Widget _buildParcelList(BuildContext context, AppProvider provider) {
    if (provider.parcelsState == LoadState.loading && provider.parcels.isEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => const ShimmerCard(height: 100),
      );
    }

    if (provider.parcels.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No parcels found',
        message: provider.parcelStatusFilter != null || _searchController.text.isNotEmpty
            ? 'Try clearing your filters'
            : 'Add your first parcel to get started',
        actionLabel: 'Add Parcel',
        onAction: () => _openAddParcel(context),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadParcels(refresh: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        itemCount: provider.parcels.length + (provider.hasMoreParcels ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == provider.parcels.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final parcel = provider.parcels[index];
          return ParcelCard(
            parcel: parcel,
            onTap: () => _openParcelDetail(context, parcel),
            onEdit: () => _openEditParcel(context, parcel),
            onDelete: () => _confirmDelete(context, provider, parcel),
          );
        },
      ),
    );
  }

  void _showFilterSheet(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter by Status', style: Theme.of(context).textTheme.titleMedium),
                  TextButton(
                    onPressed: () {
                      provider.setParcelFilter(null);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Clear'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in AppConstants.parcelStatuses)
                    ChoiceChip(
                      label: Text(status),
                      selected: provider.parcelStatusFilter == status,
                      onSelected: (selected) {
                        provider.setParcelFilter(selected ? status : null);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openParcelDetail(BuildContext context, ParcelModel parcel) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ParcelDetailScreen(parcel: parcel)),
    );
  }

  void _openAddParcel(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditParcelScreen()),
    );
  }

  void _openEditParcel(BuildContext context, ParcelModel parcel) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditParcelScreen(parcel: parcel)),
    );
  }

  void _confirmDelete(BuildContext context, AppProvider provider, ParcelModel parcel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Parcel'),
        content: Text('Delete parcel ${parcel.trackingNumber}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ThemeConstants.errorColor),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await provider.deleteParcel(parcel.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok ? 'Parcel deleted' : 'Failed to delete parcel'),
                  backgroundColor: ok ? ThemeConstants.successColor : ThemeConstants.errorColor,
                ));
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
