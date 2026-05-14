import 'package:flutter/material.dart';
import '../../../core/constants/theme_constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool small;

  const StatusBadge({super.key, required this.status, this.small = false});

  static Color colorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return ThemeConstants.statusPending;
      case 'processing':
        return ThemeConstants.statusProcessing;
      case 'delivered':
        return ThemeConstants.statusDelivered;
      case 'returned':
        return ThemeConstants.statusReturned;
      case 'failed':
        return ThemeConstants.statusFailed;
      case 'cancelled':
        return ThemeConstants.statusCancelled;
      default:
        return ThemeConstants.textSecondary;
    }
  }

  static IconData iconForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'processing':
        return Icons.local_shipping_rounded;
      case 'delivered':
        return Icons.check_circle_rounded;
      case 'returned':
        return Icons.assignment_return_rounded;
      case 'failed':
        return Icons.error_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorForStatus(status);
    final fontSize = small ? 10.0 : 12.0;
    final padding = small
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 5);
    final iconSize = small ? 11.0 : 13.0;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconForStatus(status), size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: color,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }
}
