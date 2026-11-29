import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';

class PrayerInfo {
  final String id;
  final IconData icon;
  final List<Color> gradientColors;
  final Color glowColor;

  const PrayerInfo({
    required this.id,
    required this.icon,
    required this.gradientColors,
    required this.glowColor,
  });

  String getName(String lang) => AppStrings.get('prayer_${id}_name', lang);
  String getSubtitle(String lang) => AppStrings.get('prayer_${id}_sub', lang);
}

const List<PrayerInfo> kDailyPrayers = [
  PrayerInfo(
    id: 'fajr',
    icon: Icons.wb_twilight_rounded,
    gradientColors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    glowColor: Color(0xFFF59E0B),
  ),
  PrayerInfo(
    id: 'dhuhr',
    icon: Icons.wb_sunny_rounded,
    gradientColors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
    glowColor: Color(0xFF0EA5E9),
  ),
  PrayerInfo(
    id: 'asr',
    icon: Icons.wb_shade_rounded,
    gradientColors: [Color(0xFFF97316), Color(0xFFEA580C)],
    glowColor: Color(0xFFF97316),
  ),
  PrayerInfo(
    id: 'maghrib',
    icon: Icons.nights_stay_rounded,
    gradientColors: [Color(0xFFA855F7), Color(0xFF7C3AED)],
    glowColor: Color(0xFFA855F7),
  ),
  PrayerInfo(
    id: 'isha',
    icon: Icons.dark_mode_rounded,
    gradientColors: [Color(0xFF3B82F6), Color(0xFF1E3A5F)],
    glowColor: Color(0xFF3B82F6),
  ),
];
