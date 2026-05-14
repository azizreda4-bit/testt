import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../data/models/parcel_model.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../widgets/common/status_badge.dart';
import '../../providers/app_provider.dart';
import 'add_edit_parcel_screen.dart';

class ParcelDetailScreen extends StatelessWidget {
  final ParcelModel parcel;

  const ParcelDetailScreen({super.key, required this.parcel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parcel Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddEditParcelScreen(parcel: parcel)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                parcel.trackingNumber,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              if (parcel.barcode != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.qr_code_rounded, size: 14,
                                        color: ThemeConstants.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      parcel.barcode!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: ThemeConstants.textSecondary,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            StatusBadge(status: parcel.status),
                            if (parcel.isBlacklisted) ...[
                              const SizedBox(height: 8),
                              const StatusBadge(status: 'Blacklisted'),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: parcel.trackingNumber));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Tracking number copied')),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy Tracking'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickStatusButton(parcel: parcel),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Recipient info
            _buildSection(
              context: context,
              title: 'Recipient',
              icon: Icons.person_outline_rounded,
              children: [
                _buildRow('Name', parcel.recipientName, Icons.person_rounded),
                if (parcel.recipientPhone != null)
                  _buildRow('Phone', parcel.recipientPhone!, Icons.phone_rounded),
                if (parcel.recipientAddress != null)
                  _buildRow('Address', parcel.recipientAddress!, Icons.location_on_rounded),
              ],
            ),
            const SizedBox(height: 16),

            // Parcel info
            _buildSection(
              context: context,
              title: 'Parcel Info',
              icon: Icons.inventory_2_outlined,
              children: [
                if (parcel.carrier != null)
                  _buildRow('Carrier', parcel.carrier!, Icons.local_shipping_rounded),
                if (parcel.category != null)
                  _buildRow('Category', parcel.category!, Icons.category_rounded),
                if (parcel.weight != null)
                  _buildRow('Weight', parcel.weight!, Icons.scale_rounded),
                if (parcel.dimensions != null)
                  _buildRow('Dimensions', parcel.dimensions!, Icons.straighten_rounded),
                if (parcel.value != null)
                  _buildRow('Value', '\$${parcel.value!.toStringAsFixed(2)}', Icons.attach_money_rounded),
              ],
            ),
            const SizedBox(height: 16),

            // Dates
            _buildSection(
              context: context,
              title: 'Timeline',
              icon: Icons.timeline_rounded,
              children: [
                if (parcel.dateAdded != null)
                  _buildRow('Added', AppDateUtils.formatDateTime(parcel.dateAdded), Icons.add_circle_outline_rounded),
                if (parcel.dateUpdated != null)
                  _buildRow('Updated', AppDateUtils.formatDateTime(parcel.dateUpdated), Icons.update_rounded),
                if (parcel.dateDelivered != null)
                  _buildRow('Delivered', AppDateUtils.formatDateTime(parcel.dateDelivered), Icons.check_circle_outline_rounded),
              ],
            ),

            if (parcel.notes != null && parcel.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notes_rounded, size: 16, color: ThemeConstants.textSecondary),
                          const SizedBox(width: 8),
                          Text('Notes', style: theme.textTheme.titleSmall),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        parcel.notes!,
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    if (children.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: ThemeConstants.textSecondary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: ThemeConstants.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: ThemeConstants.textSecondary,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatusButton extends StatelessWidget {
  final ParcelModel parcel;

  const _QuickStatusButton({required this.parcel});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _showStatusPicker(context),
      icon: const Icon(Icons.swap_horiz_rounded, size: 16),
      label: const Text('Update Status'),
    );
  }

  void _showStatusPicker(BuildContext context) {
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
              Text('Update Status', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              ...AppConstants.parcelStatuses.map(
                (status) => ListTile(
                  title: Text(status),
                  leading: Icon(
                    StatusBadge.iconForStatus(status),
                    color: StatusBadge.colorForStatus(status),
                  ),
                  selected: parcel.status == status,
                  onTap: () async {
                    Navigator.pop(ctx);
                    final ok = await context
                        .read<AppProvider>()
                        .updateParcel(parcel.id, {'status': status});
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ok ? 'Status updated to $status' : 'Failed to update'),
                        backgroundColor: ok ? ThemeConstants.successColor : ThemeConstants.errorColor,
                      ));
                      if (ok) Navigator.pop(context);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
