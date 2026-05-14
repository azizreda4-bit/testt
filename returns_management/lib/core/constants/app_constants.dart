class AppConstants {
  static const String appName = 'Returns Management';
  static const String appVersion = '1.0.0';

  // Apps Script Web App URL
  static const String appsScriptBaseUrl =
      'https://script.google.com/macros/s/AKfycbzS0BCXMjJXlqu5Hmj7px9XgH4PZ1UtP_2IolYNIR2-QkPZaNQ_UCs6Difc--TLM7Yf/exec';

  // Actions
  static const String actionGetDashboard = 'getDashboard';
  static const String actionGetParcels = 'getParcels';
  static const String actionAddParcel = 'addParcel';
  static const String actionUpdateParcel = 'updateParcel';
  static const String actionDeleteParcel = 'deleteParcel';
  static const String actionGetHistory = 'getHistory';
  static const String actionGetStatistics = 'getStatistics';
  static const String actionGetBlacklist = 'getBlacklist';
  static const String actionAddBlacklist = 'addBlacklist';
  static const String actionRemoveBlacklist = 'removeBlacklist';
  static const String actionSyncData = 'syncData';
  static const String actionSearchParcel = 'searchParcel';
  static const String actionGetParcelById = 'getParcelById';

  // Cache keys
  static const String cacheParcels = 'cache_parcels';
  static const String cacheDashboard = 'cache_dashboard';
  static const String cacheHistory = 'cache_history';
  static const String cacheStatistics = 'cache_statistics';
  static const String cacheBlacklist = 'cache_blacklist';
  static const String cacheLastSync = 'cache_last_sync';

  // Hive boxes
  static const String boxParcels = 'parcels_box';
  static const String boxHistory = 'history_box';
  static const String boxBlacklist = 'blacklist_box';
  static const String boxSettings = 'settings_box';

  // Sync interval (minutes)
  static const int syncIntervalMinutes = 5;

  // Request timeout (seconds)
  static const int requestTimeoutSeconds = 30;

  // Parcel statuses
  static const List<String> parcelStatuses = [
    'Pending',
    'Processing',
    'Delivered',
    'Returned',
    'Failed',
    'Cancelled',
  ];

  // Date formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
}
