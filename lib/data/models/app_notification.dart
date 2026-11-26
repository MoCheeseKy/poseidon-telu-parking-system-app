import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

enum NotificationSection {
  today,
  yesterday,
}

enum NotificationCategoryType {
  parkingReportPending,
  sensorStatus,
  campusInfo,
  parkingReportResolved,
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String fullDetail;
  final String timeLabel;
  final String categoryLabel;
  final NotificationSection section;
  final NotificationCategoryType categoryType;
  final bool isUnread;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.fullDetail,
    required this.timeLabel,
    required this.categoryLabel,
    required this.section,
    required this.categoryType,
    this.isUnread = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final sectionStr = (json['section'] ?? 'today').toString();
    final catStr = (json['categoryType'] ?? 'campusInfo').toString();
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      fullDetail: (json['fullDetail'] ?? '').toString(),
      timeLabel: (json['timeLabel'] ?? '').toString(),
      categoryLabel: (json['categoryLabel'] ?? '').toString(),
      section: sectionStr == 'yesterday'
          ? NotificationSection.yesterday
          : NotificationSection.today,
      categoryType: NotificationCategoryType.values.firstWhere(
        (e) => e.name == catStr,
        orElse: () => NotificationCategoryType.campusInfo,
      ),
      isUnread: json['isUnread'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'fullDetail': fullDetail,
      'timeLabel': timeLabel,
      'categoryLabel': categoryLabel,
      'section': section.name,
      'categoryType': categoryType.name,
      'isUnread': isUnread,
    };
  }

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    String? fullDetail,
    String? timeLabel,
    String? categoryLabel,
    NotificationSection? section,
    NotificationCategoryType? categoryType,
    bool? isUnread,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      fullDetail: fullDetail ?? this.fullDetail,
      timeLabel: timeLabel ?? this.timeLabel,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      section: section ?? this.section,
      categoryType: categoryType ?? this.categoryType,
      isUnread: isUnread ?? this.isUnread,
    );
  }

  IconData get leadingIcon {
    switch (categoryType) {
      case NotificationCategoryType.parkingReportPending:
        return IconsaxPlusBold.flag;
      case NotificationCategoryType.sensorStatus:
        return IconsaxPlusBold.wifi_square;
      case NotificationCategoryType.campusInfo:
        return IconsaxPlusBold.notification_bing;
      case NotificationCategoryType.parkingReportResolved:
        return IconsaxPlusBold.tick_circle;
    }
  }

  IconData get badgeIcon {
    switch (categoryType) {
      case NotificationCategoryType.parkingReportPending:
        return IconsaxPlusBold.car;
      case NotificationCategoryType.sensorStatus:
        return IconsaxPlusBold.radar_2;
      case NotificationCategoryType.campusInfo:
        return IconsaxPlusBold.buildings_2;
      case NotificationCategoryType.parkingReportResolved:
        return IconsaxPlusBold.tick_circle;
    }
  }

  Color get accentColor {
    switch (categoryType) {
      case NotificationCategoryType.parkingReportPending:
        return const Color(0xFFC8102E);
      case NotificationCategoryType.sensorStatus:
        return const Color(0xFFB45309);
      case NotificationCategoryType.campusInfo:
        return const Color(0xFF4B5563);
      case NotificationCategoryType.parkingReportResolved:
        return const Color(0xFF15803D);
    }
  }

  Color get softBackgroundColor {
    switch (categoryType) {
      case NotificationCategoryType.parkingReportPending:
        return const Color(0xFFFDECEC);
      case NotificationCategoryType.sensorStatus:
        return const Color(0xFFF6EFE2);
      case NotificationCategoryType.campusInfo:
        return const Color(0xFFEEF0F3);
      case NotificationCategoryType.parkingReportResolved:
        return const Color(0xFFE6F4EA);
    }
  }
}

