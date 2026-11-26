import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:poseidon/core/network/api_client.dart';
import 'package:poseidon/data/models/report_item.dart';

class ReportRepository {
  final ApiClient _client;

  ReportRepository({ApiClient? client})
    : _client = client ?? ApiClient.instance;

  Future<List<ReportItem>> getReports({bool mineOnly = false}) async {
    final response = await _client.get<List<dynamic>>(
      '/reports',
      queryParameters: mineOnly ? {'mine': 'true'} : null,
    );
    return (response.data ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ReportItem.fromJson)
        .toList();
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
    final formMap = <String, dynamic>{
      'category': category,
      'locationName': locationName,
      if (title != null && title.isNotEmpty) 'title': title,
      if (specificLocation != null && specificLocation.isNotEmpty)
        'specificLocation': specificLocation,
      if (description != null && description.isNotEmpty)
        'description': description,
    };

    if (photoBytes != null && photoBytes.isNotEmpty) {
      formMap['photo'] = MultipartFile.fromBytes(
        photoBytes,
        filename: photoFileName ?? 'evidence.jpg',
      );
    }

    final response = await _client.post<Map<String, dynamic>>(
      '/reports',
      data: FormData.fromMap(formMap),
    );
    return ReportItem.fromJson(response.data ?? <String, dynamic>{});
  }

  Future<void> cancelReport(String id) async {
    await _client.delete<Map<String, dynamic>>('/reports/$id');
  }
}
