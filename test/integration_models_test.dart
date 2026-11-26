import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poseidon/core/config/api_config.dart';
import 'package:poseidon/data/models/activity_analytics.dart';
import 'package:poseidon/data/models/app_notification.dart';
import 'package:poseidon/data/models/building.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/data/models/report_item.dart';

void main() {
  group('Model JSON serialization', () {
    test('Building.fromJson & toJson round-trip', () {
      final json = {
        'id': 'tult',
        'name': 'Gedung TULT',
        'code': 'TULT',
        'area': 'Telkom University Landmark Tower',
        'latitude': -6.96925,
        'longitude': 107.62885,
        'entranceLatitude': -6.96951,
        'entranceLongitude': 107.62892,
      };
      final building = Building.fromJson(json);
      expect(building.id, 'tult');
      expect(building.code, 'TULT');
      expect(building.hasValidCoordinates, isTrue);
      expect(building.toJson()['id'], 'tult');
    });

    test('ParkingLocation.fromJson & toJson round-trip', () {
      final json = {
        'id': 'tult_motor',
        'name': 'Parkiran TULT (Motor)',
        'mapName': 'TULT',
        'subArea': 'Kawasan FIF',
        'gateInfo': 'Masuk Dari Gate 1',
        'vehicleType': 'motor',
        'availableSlots': 84,
        'occupiedSlots': 166,
        'totalSlots': 250,
        'status': 'available',
        'isFavorite': true,
        'latitude': -6.969603,
        'longitude': 107.629208,
      };
      final loc = ParkingLocation.fromJson(json);
      expect(loc.vehicleType, VehicleType.motor);
      expect(loc.status, ParkingStatus.available);
      expect(loc.isFavorite, isTrue);
      expect(loc.toJson()['vehicleType'], 'motor');
    });

    test('ReportItem.fromJson parses S3 imageUrl and status', () {
      final report = ReportItem.fromJson({
        'id': 'uuid-1',
        'reportNumber': '#R-12345-261126',
        'title': 'Parkir Menghalangi Akses',
        'description': 'Motor menghalangi pintu keluar',
        'status': 'ditindaklanjuti',
        'timestamp': '26 November 2026, 10:00 WIB',
        'reportDate': '26 November 2026',
        'reportTime': '10:00 WIB',
        'imageUrl': 'https://example.storage.neon.tech/reporting-images/test.jpg',
        'attachmentBadge': '1 Lampiran (JPG)',
      });
      expect(report.status, ReportStatus.ditindaklanjuti);
      expect(report.isNetworkAttachment, isTrue);
      expect(report.hasPhotoEvidence, isTrue);
    });

    test('AppNotification.fromJson parses section and categoryType', () {
      final notif = AppNotification.fromJson({
        'id': 'n1',
        'title': 'Sensor Offline',
        'message': 'Koneksi terputus',
        'fullDetail': 'Detail lengkap',
        'timeLabel': '10 menit lalu',
        'categoryLabel': 'Kondisi Sensor',
        'section': 'today',
        'categoryType': 'sensorStatus',
        'isUnread': true,
      });
      expect(notif.section, NotificationSection.today);
      expect(notif.categoryType, NotificationCategoryType.sensorStatus);
      expect(notif.isUnread, isTrue);
    });

    test('ActivityAnalytics.fromJson parses bars and busySlots', () {
      final analytics = ActivityAnalytics.fromJson({
        'avgOccupancy': 73,
        'avgOccupancyUnit': '%',
        'avgOccupancySub': 'Hari kerja',
        'monitoredAreas': 5,
        'monitoredAreasUnit': 'Lokasi',
        'monitoredAreasSub': 'Sensor valid',
        'peakTime': '09.30 – 11.30',
        'peakTimeSub': 'WIB',
        'chartTitle': 'Tren Okupansi',
        'chartSubtitle': 'Motor',
        'bars': [
          {
            'time': '11:00',
            'percentage': 0.86,
            'isPeak': true,
            'peakBadgeText': 'Puncak',
            'barColorHex': '#E53935',
          },
        ],
        'busySlots': [
          {
            'number': '01',
            'title': 'Pagi',
            'subtitle': 'Kuliah sesi 1',
            'level': 'padat',
            'progress': 0.82,
          },
        ],
      });
      expect(analytics.avgOccupancy, 73);
      expect(analytics.bars.first.barColor, const Color(0xFFE53935));
      expect(analytics.busySlots.first.level, BusyLevel.padat);
    });

    test('ApiConfig.baseUrl returns valid http URL', () {
      expect(ApiConfig.baseUrl, startsWith('http'));
    });
  });
}
