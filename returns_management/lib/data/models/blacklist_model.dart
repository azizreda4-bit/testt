import 'package:hive/hive.dart';

part 'blacklist_model.g.dart';

@HiveType(typeId: 2)
class BlacklistModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String value;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final String? reason;

  @HiveField(4)
  final DateTime? dateAdded;

  @HiveField(5)
  final String? addedBy;

  @HiveField(6)
  final bool isActive;

  BlacklistModel({
    required this.id,
    required this.value,
    required this.type,
    this.reason,
    this.dateAdded,
    this.addedBy,
    this.isActive = true,
  });

  factory BlacklistModel.fromJson(Map<String, dynamic> json) {
    return BlacklistModel(
      id: json['id']?.toString() ?? json['row']?.toString() ?? '',
      value: json['value']?.toString() ??
          json['Value']?.toString() ??
          json['trackingNumber']?.toString() ??
          json['Tracking Number']?.toString() ??
          '',
      type: json['type']?.toString() ?? json['Type']?.toString() ?? 'tracking_number',
      reason: json['reason']?.toString() ?? json['Reason']?.toString(),
      dateAdded: _parseDate(json['dateAdded'] ?? json['date_added'] ?? json['Date']),
      addedBy: json['addedBy']?.toString() ?? json['User']?.toString(),
      isActive: json['isActive'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'value': value,
      'type': type,
      'reason': reason,
      'dateAdded': dateAdded?.toIso8601String(),
      'addedBy': addedBy,
      'isActive': isActive,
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
