import 'package:flutter/material.dart';
import '../../providers/settings_provider.dart';

class LanguageOnboardingDialog extends StatefulWidget {
  final SettingsProvider settingsProvider;
  const LanguageOnboardingDialog({super.key, required this.settingsProvider});

  @override
  State<LanguageOnboardingDialog> createState() => _LanguageOnboardingDialogState();
}

class _LanguageOnboardingDialogState extends State<LanguageOnboardingDialog> {
  String _selectedLanguage = 'fr';
  bool _selectedPhonetic = true;
  bool _selectedAudio = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.all(26),
        decoration: _dialogDecoration(theme, isDark),
        child: _buildDialogColumn(context, theme, isDark),
      ),
    );
  }

  BoxDecoration _dialogDecoration(ThemeData theme, bool isDark) {
    return BoxDecoration(
      color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.96) : Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.25 : 0.15), width: 1.5),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15), blurRadius: 30, offset: const Offset(0, 10))],
    );
  }

  Widget _buildDialogColumn(BuildContext context, ThemeData theme, bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildGreetingHeader(theme),
        const SizedBox(height: 18),
        _buildOptionCard(
          theme: theme,
          isDark: isDark,
          isSelected: _selectedLanguage == 'fr',
          title: 'Français (avec phonétique)',
          subtitle: 'Interface en français + aide textuelle à la lecture',
          onTap: () => setState(() {
            _selectedLanguage = 'fr';
            _selectedPhonetic = true;
          }),
        ),
        const SizedBox(height: 10),
        _buildOptionCard(
          theme: theme,
          isDark: isDark,
          isSelected: _selectedLanguage == 'ar',
          title: 'العربية (Arabe classique)',
          subtitle: 'واجهة عربية كاملة للقراءة المباشرة',
          onTap: () => setState(() {
            _selectedLanguage = 'ar';
            _selectedPhonetic = false;
          }),
        ),
        const SizedBox(height: 16),
        _buildAssistanceBox(theme, isDark),
        const SizedBox(height: 20),
        _buildStartButton(context, theme),
      ],
    );
  }

  Widget _buildGreetingHeader(ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.25)),
          ),
          child: Icon(Icons.translate_rounded, color: theme.colorScheme.primary, size: 28),
        ),
        const SizedBox(height: 16),
        Text('مرحباً بك في أذكار غزة', style: TextStyle(fontFamily: 'Cairo', fontSize: 21, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface), textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text('Bienvenue sur Adhkar Gaza', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: theme.colorScheme.primary), textAlign: TextAlign.center),
        const SizedBox(height: 14),
        Text(
          _selectedLanguage == 'fr'
              ? 'Choisissez votre mode d’affichage préféré\n(modifiable à tout moment dans les paramètres) :'
              : 'اختر طريقة العرض المفضلة لديك لقراءة الأذكار\n(يمكنك تغييرها دائماً من الإعدادات) :',
          style: theme.textTheme.bodySmall?.copyWith(height: 1.5, fontSize: 12.5),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAssistanceBox(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _selectedLanguage == 'fr' ? 'Options d’aide (modifiables à tout moment) :' : 'خيارات المساعدة (يمكن تغييرها دائماً) :',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 8),
          _buildToggleRow(theme, Icons.volume_up_rounded, _selectedLanguage == 'fr' ? 'Écoute audio vocale' : 'زر الاستماع الصوتي', _selectedAudio, (v) => setState(() => _selectedAudio = v)),
          const Divider(height: 12, thickness: 0.5),
          _buildToggleRow(theme, Icons.record_voice_over_rounded, _selectedLanguage == 'fr' ? 'Aide phonétique latine' : 'المساعدة الصوتية اللاتينية', _selectedPhonetic, (v) => setState(() => _selectedPhonetic = v)),
        ],
      ),
    );
  }

  Widget _buildToggleRow(ThemeData theme, IconData icon, String label, bool val, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!val),
      child: Row(
        children: [
          Icon(icon, size: 18, color: val ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w600))),
          Switch.adaptive(value: val, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _buildStartButton(BuildContext context, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: () {
          widget.settingsProvider.completeOnboarding(language: _selectedLanguage, showPhonetic: _selectedPhonetic, showAudio: _selectedAudio);
          Navigator.of(context).pop();
        },
        style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('ابدأ الآن — Commencer', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(width: 8),
            Transform.scale(scaleX: Directionality.of(context) == TextDirection.rtl ? -1 : 1, child: const Icon(Icons.arrow_forward_rounded, size: 18)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required ThemeData theme,
    required bool isDark,
    required bool isSelected,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final bg = isSelected ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.1) : (isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.02));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.1), width: isSelected ? 1.8 : 1),
        ),
        child: Row(
          children: [
            Icon(isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.4), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13.5, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurface.withValues(alpha: 0.7))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
