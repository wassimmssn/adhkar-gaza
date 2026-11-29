import 'package:flutter/material.dart';

class SpiritualAvatarPreset {
  final String id;
  final String labelFr;
  final String labelAr;
  final IconData icon;
  final List<Color> gradientColors;

  const SpiritualAvatarPreset({
    required this.id,
    required this.labelFr,
    required this.labelAr,
    required this.icon,
    required this.gradientColors,
  });
}

const List<SpiritualAvatarPreset> kSpiritualPresets = [
  SpiritualAvatarPreset(
    id: 'preset:mosque',
    labelFr: 'Mosquée Al-Aqsa',
    labelAr: 'المسجد المبارك',
    icon: Icons.mosque_rounded,
    gradientColors: [Color(0xFF0F766E), Color(0xFF14B8A6)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:crescent',
    labelFr: 'Croissant de Lune',
    labelAr: 'هلال رمضان',
    icon: Icons.nightlight_round,
    gradientColors: [Color(0xFF1E3A8A), Color(0xFF38BDF8)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:kaaba',
    labelFr: 'Kaaba Sacrée',
    labelAr: 'الكعبة المشرفة',
    icon: Icons.account_balance_rounded,
    gradientColors: [Color(0xFF18181B), Color(0xFFD97706)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:quran',
    labelFr: 'Saint Coran',
    labelAr: 'المصحف الشريف',
    icon: Icons.menu_book_rounded,
    gradientColors: [Color(0xFF047857), Color(0xFF34D399)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:lantern',
    labelFr: 'Lanterne Fanous',
    labelAr: 'فانوس الإيمان',
    icon: Icons.light_mode_rounded,
    gradientColors: [Color(0xFFB45309), Color(0xFFFBBF24)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:peace',
    labelFr: 'Rameau de Paix',
    labelAr: 'غصن الزيتون',
    icon: Icons.spa_rounded,
    gradientColors: [Color(0xFF15803D), Color(0xFF86EFAC)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:tasbih',
    labelFr: 'Tasbih & Dhikr',
    labelAr: 'تسبيح وذكر',
    icon: Icons.adjust_rounded,
    gradientColors: [Color(0xFF4338CA), Color(0xFF818CF8)],
  ),
  SpiritualAvatarPreset(
    id: 'preset:star',
    labelFr: 'Étoile Céleste',
    labelAr: 'نجمة ساطعة',
    icon: Icons.star_rate_rounded,
    gradientColors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
  ),
];

const List<List<Color>> kInitialGradients = [
  [Color(0xFF065F46), Color(0xFF10B981)],
  [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
  [Color(0xFF7C2D12), Color(0xFFF59E0B)],
  [Color(0xFF581C87), Color(0xFFA855F7)],
];
