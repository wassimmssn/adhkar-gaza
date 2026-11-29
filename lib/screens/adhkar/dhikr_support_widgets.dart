import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/dhikr.dart';
import '../../providers/settings_provider.dart';
import '../../services/audio_service.dart';

class BienfaitBox extends StatelessWidget {
  final String text;
  final ThemeData theme;
  final bool isDark;

  const BienfaitBox({super.key, required this.text, required this.theme, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final accentColor = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF0D9488);
    final textColor = isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E);
    final bgColors = isDark
        ? const [Color(0x240D9488), Color(0x0D14B8A6)]
        : const [Color(0x140D9488), Color(0x050D9488)];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: _boxDecoration(accentColor, bgColors),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.verified_rounded, size: 18, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: textColor, fontWeight: FontWeight.w600, fontSize: 13.5, height: 1.6),
              textAlign: TextAlign.start,
              textDirection: TextDirection.rtl,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration(Color accentColor, List<Color> bgColors) {
    return BoxDecoration(
      gradient: LinearGradient(colors: bgColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: accentColor.withValues(alpha: isDark ? 0.35 : 0.22), width: 1.2),
      boxShadow: [BoxShadow(color: accentColor.withValues(alpha: isDark ? 0.12 : 0.06), blurRadius: 12, offset: const Offset(0, 3))],
    );
  }
}

class IslamicOrnament extends StatelessWidget {
  final Color color;
  const IslamicOrnament({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 80, height: 12, child: CustomPaint(painter: _OrnamentPainter(color: color)));
  }
}

class _OrnamentPainter extends CustomPainter {
  final Color color;
  const _OrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.0;
    final midY = size.height / 2;
    final midX = size.width / 2;
    canvas.drawLine(Offset(0, midY), Offset(midX - 10, midY), paint);
    canvas.drawLine(Offset(midX + 10, midY), Offset(size.width, midY), paint);
    final diamond = Path()
      ..moveTo(midX, midY - 5)
      ..lineTo(midX + 6, midY)
      ..lineTo(midX, midY + 5)
      ..lineTo(midX - 6, midY)
      ..close();
    canvas.drawPath(diamond, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant _OrnamentPainter oldDelegate) => oldDelegate.color != color;
}

class AudioRecitationPill extends StatelessWidget {
  final Dhikr dhikr;
  final AudioService audioService;
  final ThemeData theme;
  final bool isDark;

  const AudioRecitationPill({
    super.key,
    required this.dhikr,
    required this.audioService,
    required this.theme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaying = audioService.isCurrentPlaying(dhikr.text);
    final lang = Provider.of<SettingsProvider>(context).language;
    return InkWell(
      onTap: () => audioService.playDhikr(id: dhikr.text, arabicText: dhikr.text, audioUrl: dhikr.audioUrl),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: _pillDecoration(isPlaying),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              isPlaying ? AppStrings.get('stop_audio', lang) : AppStrings.get('listen_audio', lang),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _pillDecoration(bool isPlaying) {
    return BoxDecoration(
      color: isPlaying
          ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.25 : 0.15)
          : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.9)),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isPlaying ? theme.colorScheme.primary : theme.colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
        width: isPlaying ? 1.5 : 1,
      ),
      boxShadow: [
        if (isPlaying) BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.25), blurRadius: 12, spreadRadius: 1),
      ],
    );
  }
}

class LanguageBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final ThemeData theme;
  final bool isDark;
  final bool isLtr;

  const LanguageBox({
    super.key,
    required this.icon,
    required this.title,
    required this.content,
    required this.theme,
    required this.isDark,
    this.isLtr = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.08)),
      ),
      child: Column(
        crossAxisAlignment: isLtr ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.6,
              fontStyle: isLtr ? FontStyle.italic : FontStyle.normal,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
            ),
            textAlign: isLtr ? TextAlign.left : TextAlign.right,
            textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
          ),
        ],
      ),
    );
  }
}
