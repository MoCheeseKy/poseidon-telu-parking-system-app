import 'package:flutter/material.dart';

enum TimeRangeFilter {
  days7,
  days30,
}

extension TimeRangeFilterExtension on TimeRangeFilter {
  String get label {
    switch (this) {
      case TimeRangeFilter.days7:
        return '7 Hari Terakhir';
      case TimeRangeFilter.days30:
        return '30 Hari Terakhir';
    }
  }
}

enum BusyLevel {
  padat,
  menengah,
  rendah,
}

extension BusyLevelExtension on BusyLevel {
  String get label {
    switch (this) {
      case BusyLevel.padat:
        return 'Padat';
      case BusyLevel.menengah:
        return 'Menengah';
      case BusyLevel.rendah:
        return 'Rendah';
    }
  }

  Color get badgeBg {
    switch (this) {
      case BusyLevel.padat:
        return const Color(0xFFFEE2E2);
      case BusyLevel.menengah:
        return const Color(0xFFFEF3C7);
      case BusyLevel.rendah:
        return const Color(0xFFD1FAE5);
    }
  }

  Color get badgeText {
    switch (this) {
      case BusyLevel.padat:
        return const Color(0xFFDC2626);
      case BusyLevel.menengah:
        return const Color(0xFFB45309);
      case BusyLevel.rendah:
        return const Color(0xFF059669);
    }
  }

  Color get barColor {
    switch (this) {
      case BusyLevel.padat:
        return const Color(0xFFE53935);
      case BusyLevel.menengah:
        return const Color(0xFFD97706);
      case BusyLevel.rendah:
        return const Color(0xFF10B981);
    }
  }
}

class OccupancyBarData {
  final String time;
  final double percentage; // 0.0 to 1.0 (e.g. 0.86)
  final bool isPeak;
  final String? peakBadgeText;
  final Color barColor;

  const OccupancyBarData({
    required this.time,
    required this.percentage,
    this.isPeak = false,
    this.peakBadgeText,
    required this.barColor,
  });

  factory OccupancyBarData.fromJson(Map<String, dynamic> json) {
    return OccupancyBarData(
      time: (json['time'] ?? '').toString(),
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      isPeak: json['isPeak'] as bool? ?? false,
      peakBadgeText: json['peakBadgeText'] as String?,
      barColor: _parseHexColor(
        (json['barColorHex'] ?? '#8896A6').toString(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    final hex = barColor.toARGB32().toRadixString(16).padLeft(8, '0');
    return {
      'time': time,
      'percentage': percentage,
      'isPeak': isPeak,
      'peakBadgeText': peakBadgeText,
      'barColorHex': '#${hex.substring(2).toUpperCase()}',
    };
  }

  static Color _parseHexColor(String hex) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    if (cleaned.length == 8) {
      return Color(int.parse(cleaned, radix: 16));
    }
    return const Color(0xFF8896A6);
  }
}

class BusyTimeSlot {
  final String number;
  final String title;
  final String subtitle;
  final BusyLevel level;
  final double progress; // 0.0 to 1.0

  const BusyTimeSlot({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.progress,
  });

  factory BusyTimeSlot.fromJson(Map<String, dynamic> json) {
    final levelStr = (json['level'] ?? 'rendah').toString();
    return BusyTimeSlot(
      number: (json['number'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      level: BusyLevel.values.firstWhere(
        (e) => e.name == levelStr,
        orElse: () => BusyLevel.rendah,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'title': title,
      'subtitle': subtitle,
      'level': level.name,
      'progress': progress,
    };
  }
}

class ActivityAnalytics {
  final int avgOccupancy;
  final String avgOccupancyUnit;
  final String avgOccupancySub;
  final int monitoredAreas;
  final String monitoredAreasUnit;
  final String monitoredAreasSub;
  final String peakTime;
  final String peakTimeSub;
  final String chartTitle;
  final String chartSubtitle;
  final List<OccupancyBarData> bars;
  final List<BusyTimeSlot> busySlots;

  const ActivityAnalytics({
    required this.avgOccupancy,
    this.avgOccupancyUnit = '%',
    required this.avgOccupancySub,
    required this.monitoredAreas,
    this.monitoredAreasUnit = 'Lokasi',
    required this.monitoredAreasSub,
    required this.peakTime,
    required this.peakTimeSub,
    required this.chartTitle,
    required this.chartSubtitle,
    required this.bars,
    required this.busySlots,
  });

  factory ActivityAnalytics.fromJson(Map<String, dynamic> json) {
    final rawBars = (json['bars'] as List<dynamic>? ?? []);
    final rawSlots = (json['busySlots'] as List<dynamic>? ?? []);
    return ActivityAnalytics(
      avgOccupancy: (json['avgOccupancy'] as num?)?.toInt() ?? 0,
      avgOccupancyUnit: (json['avgOccupancyUnit'] ?? '%').toString(),
      avgOccupancySub: (json['avgOccupancySub'] ?? '').toString(),
      monitoredAreas: (json['monitoredAreas'] as num?)?.toInt() ?? 0,
      monitoredAreasUnit:
          (json['monitoredAreasUnit'] ?? 'Lokasi').toString(),
      monitoredAreasSub: (json['monitoredAreasSub'] ?? '').toString(),
      peakTime: (json['peakTime'] ?? '').toString(),
      peakTimeSub: (json['peakTimeSub'] ?? '').toString(),
      chartTitle: (json['chartTitle'] ?? '').toString(),
      chartSubtitle: (json['chartSubtitle'] ?? '').toString(),
      bars: rawBars
          .whereType<Map<String, dynamic>>()
          .map(OccupancyBarData.fromJson)
          .toList(),
      busySlots: rawSlots
          .whereType<Map<String, dynamic>>()
          .map(BusyTimeSlot.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'avgOccupancy': avgOccupancy,
      'avgOccupancyUnit': avgOccupancyUnit,
      'avgOccupancySub': avgOccupancySub,
      'monitoredAreas': monitoredAreas,
      'monitoredAreasUnit': monitoredAreasUnit,
      'monitoredAreasSub': monitoredAreasSub,
      'peakTime': peakTime,
      'peakTimeSub': peakTimeSub,
      'chartTitle': chartTitle,
      'chartSubtitle': chartSubtitle,
      'bars': bars.map((b) => b.toJson()).toList(),
      'busySlots': busySlots.map((s) => s.toJson()).toList(),
    };
  }
}
