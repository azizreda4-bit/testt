import 'dart:convert';
import '../models/parcel_model.dart';
import '../models/dashboard_model.dart';
import '../models/history_model.dart';
import '../models/blacklist_model.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/local_storage.dart';
import '../../core/constants/app_constants.dart';

class ParcelRepository {
  final ApiClient _api;
  final LocalStorage _storage;

  ParcelRepository({ApiClient? api, LocalStorage? storage})
      : _api = api ?? ApiClient(),
        _storage = storage ?? LocalStorage();

  // ─── Dashboard ───────────────────────────────────────────────

  Future<DashboardStats> getDashboard() async {
    try {
      final response = await _api.get(AppConstants.actionGetDashboard);
      final stats = DashboardStats.fromJson(response);
      await _storage.setJson(AppConstants.cacheDashboard, response);
      return stats;
    } catch (_) {
      final cached = _storage.getJson(AppConstants.cacheDashboard);
      if (cached != null) return DashboardStats.fromJson(cached as Map<String, dynamic>);
      return DashboardStats();
    }
  }

  // ─── Parcels ─────────────────────────────────────────────────

  Future<List<ParcelModel>> getParcels({
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final params = <String, dynamic>{
        if (status != null) 'status': status,
        if (search != null) 'search': search,
        'page': page,
        'limit': limit,
      };
      final response = await _api.get(AppConstants.actionGetParcels, params: params);
      final list = _parseParcels(response);
      if (page == 1 && search == null && status == null) {
        await _storage.setJson(AppConstants.cacheParcels, response);
      }
      return list;
    } catch (_) {
      final cached = _storage.getJson(AppConstants.cacheParcels);
      if (cached != null) return _parseParcels(cached as Map<String, dynamic>);
      return [];
    }
  }

  Future<ParcelModel?> getParcelById(String id) async {
    try {
      final response = await _api.get(
        AppConstants.actionGetParcelById,
        params: {'id': id},
      );
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic>) {
        return ParcelModel.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<ParcelModel?> searchParcel(String trackingNumber) async {
    try {
      final response = await _api.get(
        AppConstants.actionSearchParcel,
        params: {'query': trackingNumber},
      );
      final data = response['data'] ?? response;
      if (data is Map<String, dynamic> && data.isNotEmpty) {
        return ParcelModel.fromJson(data);
      }
      if (data is List && (data as List).isNotEmpty) {
        return ParcelModel.fromJson(Map<String, dynamic>.from(data[0] as Map));
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> addParcel(Map<String, dynamic> data) async {
    try {
      final response = await _api.post(AppConstants.actionAddParcel, data: data);
      return response['success'] == true || response['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateParcel(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.post(
        AppConstants.actionUpdateParcel,
        data: {'id': id, ...data},
      );
      return response['success'] == true || response['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteParcel(String id) async {
    try {
      final response = await _api.post(
        AppConstants.actionDeleteParcel,
        data: {'id': id},
      );
      return response['success'] == true || response['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  // ─── History ─────────────────────────────────────────────────

  Future<List<HistoryModel>> getHistory({
    int page = 1,
    int limit = 50,
    String? parcelId,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (parcelId != null) 'parcelId': parcelId,
      };
      final response = await _api.get(AppConstants.actionGetHistory, params: params);
      final list = _parseHistory(response);
      if (parcelId == null && page == 1) {
        await _storage.setJson(AppConstants.cacheHistory, response);
      }
      return list;
    } catch (_) {
      final cached = _storage.getJson(AppConstants.cacheHistory);
      if (cached != null) return _parseHistory(cached as Map<String, dynamic>);
      return [];
    }
  }

  // ─── Statistics ───────────────────────────────────────────────

  Future<Map<String, dynamic>> getStatistics({String? period}) async {
    try {
      final response = await _api.get(
        AppConstants.actionGetStatistics,
        params: period != null ? {'period': period} : null,
      );
      await _storage.setJson(AppConstants.cacheStatistics, response);
      return response;
    } catch (_) {
      final cached = _storage.getJson(AppConstants.cacheStatistics);
      return (cached as Map<String, dynamic>?) ?? {};
    }
  }

  // ─── Blacklist ────────────────────────────────────────────────

  Future<List<BlacklistModel>> getBlacklist() async {
    try {
      final response = await _api.get(AppConstants.actionGetBlacklist);
      final list = _parseBlacklist(response);
      await _storage.setJson(AppConstants.cacheBlacklist, response);
      return list;
    } catch (_) {
      final cached = _storage.getJson(AppConstants.cacheBlacklist);
      if (cached != null) return _parseBlacklist(cached as Map<String, dynamic>);
      return [];
    }
  }

  Future<bool> addToBlacklist(String value, String type, {String? reason}) async {
    try {
      final response = await _api.post(
        AppConstants.actionAddBlacklist,
        data: {'value': value, 'type': type, if (reason != null) 'reason': reason},
      );
      return response['success'] == true || response['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  Future<bool> removeFromBlacklist(String id) async {
    try {
      final response = await _api.post(
        AppConstants.actionRemoveBlacklist,
        data: {'id': id},
      );
      return response['success'] == true || response['status'] == 'success';
    } catch (_) {
      return false;
    }
  }

  // ─── Sync ─────────────────────────────────────────────────────

  Future<bool> syncData() async {
    try {
      final response = await _api.post(AppConstants.actionSyncData);
      final success = response['success'] == true || response['status'] == 'success';
      if (success) {
        await _storage.setString(
          AppConstants.cacheLastSync,
          DateTime.now().toIso8601String(),
        );
      }
      return success;
    } catch (_) {
      return false;
    }
  }

  DateTime? getLastSyncTime() {
    final str = _storage.getString(AppConstants.cacheLastSync);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // ─── Private helpers ──────────────────────────────────────────

  List<ParcelModel> _parseParcels(Map<String, dynamic> response) {
    final raw = response['data'] ?? response['parcels'] ?? response['rows'] ?? response;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => ParcelModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  List<HistoryModel> _parseHistory(Map<String, dynamic> response) {
    final raw = response['data'] ?? response['history'] ?? response['rows'] ?? response;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => HistoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }

  List<BlacklistModel> _parseBlacklist(Map<String, dynamic> response) {
    final raw = response['data'] ?? response['blacklist'] ?? response['rows'] ?? response;
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => BlacklistModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return [];
  }
}
