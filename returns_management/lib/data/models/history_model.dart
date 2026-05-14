import 'package:hive/hive.dart';

part 'history_model.g.dart';

@HiveType(typeId: 1)
class HistoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String parcelId;

  @HiveField(2)
  final String trackingNumber;

  @HiveField(3)
  final String action;

  @HiveField(4)
  final String? oldStatus;

  @HiveField(5)
  final String? newStatus;

  @HiveField(6)
  final String? performedBy;

  @HiveField(7)
  final DateTime? timestamp;

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final Map<String, dynamic>? changes;

  HistoryModel({
    required this.id,
    required this.parcelId,
    required this.trackingNumber,
    required this.action,
    this.oldStatus,
    this.newStatus,
    this.performedBy,
    this.timestamp,
    this.notes,
    this.changes,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id']?.toString() ?? json['row']?.toString() ?? '',
      parcelId: json['parcelId']?.toString() ?? json['parcel_id']?.toString() ?? '',
      trackingNumber: json['trackingNumber']?.toString() ??
          json['tracking_number']?.toString() ??
          json['Tracking Number']?.toString() ??
          '',
      action: json['action']?.toString() ?? json['Action']?.toString() ?? '',
      oldStatus: json['oldStatus']?.toString() ?? json['old_status']?.toString(),
      newStatus: json['newStatus']?.toString() ?? json['new_status']?.toString() ?? json['Status']?.toString(),
      performedBy: json['performedBy']?.toString() ?? json['User']?.toString(),
      timestamp: _parseDate(json['timestamp'] ?? json['Timestamp'] ?? json['Date']),
      notes: json['notes']?.toString() ?? json['Notes']?.toString(),
      changes: json['changes'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parcelId': parcelId,
      'trackingNumber': trackingNumber,
      'action': action,
      'oldStatus': oldStatus,
      'newStatus': newStatus,
      'performedBy': performedBy,
      'timestamp': timestamp?.toIso8601String(),
      'notes': notes,
      'changes': changes,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }
}
