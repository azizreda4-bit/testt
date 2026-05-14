import 'package:flutter/material.dart';
import '../../core/storage/local_storage.dart';
import '../../data/models/parcel_model.dart';
import '../../data/models/dashboard_model.dart';
import '../../data/models/history_model.dart';
import '../../data/models/blacklist_model.dart';
import '../../data/repositories/parcel_repository.dart';

enum LoadState { idle, loading, loaded, error }

class AppProvider extends ChangeNotifier {
  final ParcelRepository _repo;
  final LocalStorage _storage;

  AppProvider({ParcelRepository? repo, LocalStorage? storage})
      : _repo = repo ?? ParcelRepository(),
        _storage = storage ?? LocalStorage();

  // ─── Theme ───────────────────────────────────────────────────
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _storage.setBool('dark_mode', _themeMode == ThemeMode.dark);
    notifyListeners();
  }

  void loadTheme() {
    final isDark = _storage.getBool('dark_mode');
    if (isDark != null) {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    }
  }

  // ─── Dashboard ───────────────────────────────────────────────
  DashboardStats? _dashboard;
  LoadState _dashboardState = LoadState.idle;
  String? _dashboardError;

  DashboardStats? get dashboard => _dashboard;
  LoadState get dashboardState => _dashboardState;
  String? get dashboardError => _dashboardError;

  Future<void> loadDashboard() async {
    _dashboardState = LoadState.loading;
    _dashboardError = null;
    notifyListeners();
    try {
      _dashboard = await _repo.getDashboard();
      _dashboardState = LoadState.loaded;
    } catch (e) {
      _dashboardError = e.toString();
      _dashboardState = LoadState.error;
    }
    notifyListeners();
  }

  // ─── Parcels ─────────────────────────────────────────────────
  List<ParcelModel> _parcels = [];
  LoadState _parcelsState = LoadState.idle;
  String? _parcelsError;
  String? _parcelStatusFilter;
  String? _parcelSearch;
  int _parcelPage = 1;
  bool _hasMoreParcels = true;

  List<ParcelModel> get parcels => _parcels;
  LoadState get parcelsState => _parcelsState;
  String? get parcelsError => _parcelsError;
  String? get parcelStatusFilter => _parcelStatusFilter;
  bool get hasMoreParcels => _hasMoreParcels;

  Future<void> loadParcels({bool refresh = false}) async {
    if (refresh) {
      _parcelPage = 1;
      _hasMoreParcels = true;
      _parcels = [];
    }
    if (!_hasMoreParcels) return;

    _parcelsState = LoadState.loading;
    if (refresh) notifyListeners();

    try {
      final list = await _repo.getParcels(
        status: _parcelStatusFilter,
        search: _parcelSearch,
        page: _parcelPage,
      );
      if (refresh) {
        _parcels = list;
      } else {
        _parcels.addAll(list);
      }
      _hasMoreParcels = list.length >= 50;
      _parcelPage++;
      _parcelsState = LoadState.loaded;
    } catch (e) {
      _parcelsError = e.toString();
      _parcelsState = LoadState.error;
    }
    notifyListeners();
  }

  void setParcelFilter(String? status) {
    _parcelStatusFilter = status;
    loadParcels(refresh: true);
  }

  void setParcelSearch(String? query) {
    _parcelSearch = query?.isEmpty == true ? null : query;
    loadParcels(refresh: true);
  }

  Future<bool> addParcel(Map<String, dynamic> data) async {
    final ok = await _repo.addParcel(data);
    if (ok) await loadParcels(refresh: true);
    return ok;
  }

  Future<bool> updateParcel(String id, Map<String, dynamic> data) async {
    final ok = await _repo.updateParcel(id, data);
    if (ok) await loadParcels(refresh: true);
    return ok;
  }

  Future<bool> deleteParcel(String id) async {
    final ok = await _repo.deleteParcel(id);
    if (ok) await loadParcels(refresh: true);
    return ok;
  }

  Future<ParcelModel?> searchParcel(String tracking) async {
    return _repo.searchParcel(tracking);
  }

  // ─── History ─────────────────────────────────────────────────
  List<HistoryModel> _history = [];
  LoadState _historyState = LoadState.idle;
  String? _historyError;

  List<HistoryModel> get history => _history;
  LoadState get historyState => _historyState;
  String? get historyError => _historyError;

  Future<void> loadHistory({bool refresh = false}) async {
    _historyState = LoadState.loading;
    if (refresh) notifyListeners();
    try {
      _history = await _repo.getHistory();
      _historyState = LoadState.loaded;
    } catch (e) {
      _historyError = e.toString();
      _historyState = LoadState.error;
    }
    notifyListeners();
  }

  // ─── Statistics ───────────────────────────────────────────────
  Map<String, dynamic> _statistics = {};
  LoadState _statsState = LoadState.idle;
  String _statsPeriod = 'month';

  Map<String, dynamic> get statistics => _statistics;
  LoadState get statsState => _statsState;
  String get statsPeriod => _statsPeriod;

  Future<void> loadStatistics({String? period}) async {
    _statsPeriod = period ?? _statsPeriod;
    _statsState = LoadState.loading;
    notifyListeners();
    try {
      _statistics = await _repo.getStatistics(period: _statsPeriod);
      _statsState = LoadState.loaded;
    } catch (e) {
      _statsState = LoadState.error;
    }
    notifyListeners();
  }

  // ─── Blacklist ────────────────────────────────────────────────
  List<BlacklistModel> _blacklist = [];
  LoadState _blacklistState = LoadState.idle;
  String? _blacklistError;

  List<BlacklistModel> get blacklist => _blacklist;
  LoadState get blacklistState => _blacklistState;
  String? get blacklistError => _blacklistError;

  Future<void> loadBlacklist({bool refresh = false}) async {
    _blacklistState = LoadState.loading;
    if (refresh) notifyListeners();
    try {
      _blacklist = await _repo.getBlacklist();
      _blacklistState = LoadState.loaded;
    } catch (e) {
      _blacklistError = e.toString();
      _blacklistState = LoadState.error;
    }
    notifyListeners();
  }

  Future<bool> addToBlacklist(String value, String type, {String? reason}) async {
    final ok = await _repo.addToBlacklist(value, type, reason: reason);
    if (ok) await loadBlacklist(refresh: true);
    return ok;
  }

  Future<bool> removeFromBlacklist(String id) async {
    final ok = await _repo.removeFromBlacklist(id);
    if (ok) await loadBlacklist(refresh: true);
    return ok;
  }

  // ─── Sync ─────────────────────────────────────────────────────
  bool _isSyncing = false;
  DateTime? _lastSync;
  String? _syncError;

  bool get isSyncing => _isSyncing;
  DateTime? get lastSync => _lastSync;
  String? get syncError => _syncError;

  Future<void> sync() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _syncError = null;
    notifyListeners();

    try {
      final ok = await _repo.syncData();
      if (ok) {
        _lastSync = DateTime.now();
        await loadDashboard();
        await loadParcels(refresh: true);
      } else {
        _syncError = 'Sync failed. Please try again.';
      }
    } catch (e) {
      _syncError = e.toString();
    }

    _isSyncing = false;
    notifyListeners();
  }

  void initLastSync() {
    _lastSync = _repo.getLastSyncTime();
  }
}
