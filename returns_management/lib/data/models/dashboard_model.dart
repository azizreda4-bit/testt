class DashboardStats {
  final int totalParcels;
  final int pendingParcels;
  final int processingParcels;
  final int deliveredParcels;
  final int returnedParcels;
  final int failedParcels;
  final int todayParcels;
  final int thisWeekParcels;
  final int thisMonthParcels;
  final int blacklistedCount;
  final double successRate;
  final DateTime? lastSync;
  final List<ChartDataPoint> weeklyData;
  final List<ChartDataPoint> statusDistribution;
  final List<RecentActivity> recentActivity;

  DashboardStats({
    this.totalParcels = 0,
    this.pendingParcels = 0,
    this.processingParcels = 0,
    this.deliveredParcels = 0,
    this.returnedParcels = 0,
    this.failedParcels = 0,
    this.todayParcels = 0,
    this.thisWeekParcels = 0,
    this.thisMonthParcels = 0,
    this.blacklistedCount = 0,
    this.successRate = 0,
    this.lastSync,
    this.weeklyData = const [],
    this.statusDistribution = const [],
    this.recentActivity = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    return DashboardStats(
      totalParcels: _parseInt(data['totalParcels'] ?? data['total'] ?? data['Total']),
      pendingParcels: _parseInt(data['pendingParcels'] ?? data['pending'] ?? data['Pending']),
      processingParcels: _parseInt(data['processingParcels'] ?? data['processing']),
      deliveredParcels: _parseInt(data['deliveredParcels'] ?? data['delivered'] ?? data['Delivered']),
      returnedParcels: _parseInt(data['returnedParcels'] ?? data['returned'] ?? data['Returned']),
      failedParcels: _parseInt(data['failedParcels'] ?? data['failed']),
      todayParcels: _parseInt(data['todayParcels'] ?? data['today']),
      thisWeekParcels: _parseInt(data['thisWeekParcels'] ?? data['thisWeek']),
      thisMonthParcels: _parseInt(data['thisMonthParcels'] ?? data['thisMonth']),
      blacklistedCount: _parseInt(data['blacklistedCount'] ?? data['blacklisted']),
      successRate: _parseDouble(data['successRate'] ?? data['success_rate']),
      lastSync: _parseDate(data['lastSync'] ?? data['last_sync']),
      weeklyData: _parseChartData(data['weeklyData'] ?? data['weekly']),
      statusDistribution: _parseChartData(data['statusDistribution'] ?? data['statusData']),
      recentActivity: _parseRecentActivity(data['recentActivity'] ?? data['recent']),
    );
  }

  static int _parseInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  static double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    try { return DateTime.parse(v.toString()); } catch (_) { return null; }
  }

  static List<ChartDataPoint> _parseChartData(dynamic v) {
    if (v == null) return [];
    if (v is! List) return [];
    return v.whereType<Map>().map((e) => ChartDataPoint.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  static List<RecentActivity> _parseRecentActivity(dynamic v) {
    if (v == null) return [];
    if (v is! List) return [];
    return v.whereType<Map>().map((e) => RecentActivity.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}

class ChartDataPoint {
  final String label;
  final double value;
  final String? color;

  ChartDataPoint({required this.label, required this.value, this.color});

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    return ChartDataPoint(
      label: json['label']?.toString() ?? json['name']?.toString() ?? '',
      value: (json['value'] ?? json['count'] ?? 0).toDouble(),
      color: json['color']?.toString(),
    );
  }
}

class RecentActivity {
  final String id;
  final String trackingNumber;
  final String action;
  final String? status;
  final DateTime? timestamp;

  RecentActivity({
    required this.id,
    required this.trackingNumber,
    required this.action,
    this.status,
    this.timestamp,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      id: json['id']?.toString() ?? '',
      trackingNumber: json['trackingNumber']?.toString() ?? json['tracking']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      status: json['status']?.toString(),
      timestamp: _parseDate(json['timestamp'] ?? json['date']),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    try { return DateTime.parse(v.toString()); } catch (_) { return null; }
  }
}
