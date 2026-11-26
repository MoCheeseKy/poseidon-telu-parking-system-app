import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:poseidon/core/storage/local_cache_storage.dart';
import 'package:poseidon/data/mock/mock_notification_data.dart';
import 'package:poseidon/data/mock/mock_report_data.dart';
import 'package:poseidon/data/models/report_item.dart';
import 'package:poseidon/data/repositories/report_repository.dart';

class ReportStore extends ChangeNotifier {
  static final ReportStore sharedStore = ReportStore();

  final ReportRepository _repository;
  final LocalCacheStorage _cache;

  ReportStore({
    ReportRepository? repository,
    LocalCacheStorage? cache,
  }) : _repository = repository ?? ReportRepository(),
       _cache = cache ?? LocalCacheStorage.instance,
       _reports = List<ReportItem>.from(MockReportData.initialReports);

  List<ReportItem> _reports;
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasLoadedOnce = false;
  String? _errorMessage;

  List<ReportItem> get reports => List.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String? get errorMessage => _errorMessage;

  Future<void> _persistReports() async {
    await _cache.writeJsonList(
      LocalCacheStorage.reportsCacheKey,
      _reports.map((r) => r.toJson()).toList(),
    );
  }

  Future<void> loadReports({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (!forceRefresh && _hasLoadedOnce) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (!_hasLoadedOnce) {
      final cached = await _cache.readJsonList(LocalCacheStorage.reportsCacheKey);
      if (cached != null) {
        _reports = cached.map(ReportItem.fromJson).toList();
        notifyListeners();
      }
    }

    try {
      final fetched = await _repository.getReports();
      _reports = fetched;
      _hasLoadedOnce = true;
      await _persistReports();
    } catch (e) {
      _errorMessage = e.toString();
      _hasLoadedOnce = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ReportItem> createReport({
    required String category,
    required String locationName,
    String? title,
    String? specificLocation,
    String? description,
    Uint8List? photoBytes,
    String? photoFileName,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createReport(
        category: category,
        locationName: locationName,
        title: title,
        specificLocation: specificLocation,
        description: description,
        photoBytes: photoBytes,
        photoFileName: photoFileName,
      );
      _reports = [created, ..._reports];
      notifyListeners();
      await _persistReports();
      unawaited(MockNotificationData.sharedStore.loadNotifications());
      return created;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> addLocalReport(ReportItem report) async {
    _reports = [report, ..._reports];
    notifyListeners();
    await _persistReports();
  }

  Future<void> cancelReport(String id) async {
    final previous = List<ReportItem>.from(_reports);
    try {
      await _repository.cancelReport(id);
      _reports = _reports.where((r) => r.id != id).toList();
      notifyListeners();
      await _persistReports();
    } catch (e) {
      _reports = previous;
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
