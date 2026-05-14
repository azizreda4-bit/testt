import 'package:hive/hive.dart';

part 'parcel_model.g.dart';

@HiveType(typeId: 0)
class ParcelModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String trackingNumber;

  @HiveField(2)
  final String? barcode;

  @HiveField(3)
  final String recipientName;

  @HiveField(4)
  final String? recipientPhone;

  @HiveField(5)
  final String? recipientAddress;

  @HiveField(6)
  final String status;

  @HiveField(7)
  final String? carrier;

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final DateTime? dateAdded;

  @HiveField(10)
  final DateTime? dateUpdated;

  @HiveField(11)
  final DateTime? dateDelivered;

  @HiveField(12)
  final bool isBlacklisted;

  @HiveField(13)
  final String? weight;

  @HiveField(14)
  final String? dimensions;

  @HiveField(15)
  final String? category;

  @HiveField(16)
  final double? value;

  @HiveField(17)
  final String? imageUrl;

  @HiveField(18)
  final List<String>? tags;

  @HiveField(19)
  final Map<String, dynamic>? extraData;

  ParcelModel({
    required this.id,
    required this.trackingNumber,
    this.barcode,
    required this.recipientName,
    this.recipientPhone,
    this.recipientAddress,
    required this.status,
    this.carrier,
    this.notes,
    this.dateAdded,
    this.dateUpdated,
    this.dateDelivered,
    this.isBlacklisted = false,
    this.weight,
    this.dimensions,
    this.category,
    this.value,
    this.imageUrl,
    this.tags,
    this.extraData,
  });

  factory ParcelModel.fromJson(Map<String, dynamic> json) {
    return ParcelModel(
      id: json['id']?.toString() ?? json['row']?.toString() ?? '',
      trackingNumber: json['trackingNumber']?.toString() ??
          json['tracking_number']?.toString() ??
          json['Tracking Number']?.toString() ??
          '',
      barcode: json['barcode']?.toString() ?? json['Barcode']?.toString(),
      recipientName: json['recipientName']?.toString() ??
          json['recipient_name']?.toString() ??
          json['Name']?.toString() ??
          '',
      recipientPhone: json['recipientPhone']?.toString() ??
          json['phone']?.toString() ??
          json['Phone']?.toString(),
      recipientAddress: json['recipientAddress']?.toString() ??
          json['address']?.toString() ??
          json['Address']?.toString(),
      status: json['status']?.toString() ?? json['Status']?.toString() ?? 'Pending',
      carrier: json['carrier']?.toString() ?? json['Carrier']?.toString(),
      notes: json['notes']?.toString() ?? json['Notes']?.toString(),
      dateAdded: _parseDate(json['dateAdded'] ?? json['date_added'] ?? json['Date']),
      dateUpdated: _parseDate(json['dateUpdated'] ?? json['date_updated']),
      dateDelivered: _parseDate(json['dateDelivered'] ?? json['date_delivered']),
      isBlacklisted: json['isBlacklisted'] == true ||
          json['blacklisted']?.toString() == 'true' ||
          json['Blacklisted']?.toString() == 'TRUE',
      weight: json['weight']?.toString() ?? json['Weight']?.toString(),
      dimensions: json['dimensions']?.toString(),
      category: json['category']?.toString() ?? json['Category']?.toString(),
      value: _parseDouble(json['value'] ?? json['Value']),
      imageUrl: json['imageUrl']?.toString(),
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList(),
      extraData: json['extra'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trackingNumber': trackingNumber,
      'barcode': barcode,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'recipientAddress': recipientAddress,
      'status': status,
      'carrier': carrier,
      'notes': notes,
      'dateAdded': dateAdded?.toIso8601String(),
      'dateUpdated': dateUpdated?.toIso8601String(),
      'dateDelivered': dateDelivered?.toIso8601String(),
      'isBlacklisted': isBlacklisted,
      'weight': weight,
      'dimensions': dimensions,
      'category': category,
      'value': value,
      'imageUrl': imageUrl,
      'tags': tags,
    };
  }

  ParcelModel copyWith({
    String? id,
    String? trackingNumber,
    String? barcode,
    String? recipientName,
    String? recipientPhone,
    String? recipientAddress,
    String? status,
    String? carrier,
    String? notes,
    DateTime? dateAdded,
    DateTime? dateUpdated,
    DateTime? dateDelivered,
    bool? isBlacklisted,
    String? weight,
    String? dimensions,
    String? category,
    double? value,
    String? imageUrl,
    List<String>? tags,
    Map<String, dynamic>? extraData,
  }) {
    return ParcelModel(
      id: id ?? this.id,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      barcode: barcode ?? this.barcode,
      recipientName: recipientName ?? this.recipientName,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      recipientAddress: recipientAddress ?? this.recipientAddress,
      status: status ?? this.status,
      carrier: carrier ?? this.carrier,
      notes: notes ?? this.notes,
      dateAdded: dateAdded ?? this.dateAdded,
      dateUpdated: dateUpdated ?? this.dateUpdated,
      dateDelivered: dateDelivered ?? this.dateDelivered,
      isBlacklisted: isBlacklisted ?? this.isBlacklisted,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
      category: category ?? this.category,
      value: value ?? this.value,
      imageUrl: imageUrl ?? this.imageUrl,
      tags: tags ?? this.tags,
      extraData: extraData ?? this.extraData,
    );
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

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
