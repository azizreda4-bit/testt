import 'package:flutter/material.dart';
import '../../../data/models/parcel_model.dart';
import '../../../core/constants/theme_constants.dart';
import '../../../core/utils/date_utils.dart';
import 'status_badge.dart';

class ParcelCard extends StatelessWidget {
  final ParcelModel parcel;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool compact;

  const ParcelCard({
    super.key,
    required this.parcel,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ThemeConstants.radiusMD),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (parcel.isBlacklisted) ...[
                              const Icon(Icons.block_rounded, size: 14, color: ThemeConstants.errorColor),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                parcel.trackingNumber,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          parcel.recipientName,
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: parcel.status),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (parcel.carrier != null) ...[
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 14,
                        color: isDark ? Colors.white54 : ThemeConstants.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        parcel.carrier!,
                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                      ),
                      const SizedBox(width: 16),
                    ],
                    if (parcel.dateAdded != null) ...[
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: isDark ? Colors.white54 : ThemeConstants.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        AppDateUtils.timeAgo(parcel.dateAdded),
                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                      ),
                    ],
                    const Spacer(),
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          size: 18,
                          color: isDark ? Colors.white54 : ThemeConstants.textSecondary,
                        ),
                        padding: EdgeInsets.zero,
                        itemBuilder: (ctx) => [
                          if (onEdit != null)
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 16),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                          if (onDelete != null)
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded, size: 16,
                                      color: ThemeConstants.errorColor),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: ThemeConstants.errorColor)),
                                ],
                              ),
                            ),
                        ],
                        onSelected: (val) {
                          if (val == 'edit') onEdit?.call();
                          if (val == 'delete') onDelete?.call();
                        },
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
