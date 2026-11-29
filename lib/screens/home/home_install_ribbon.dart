import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/settings_provider.dart';

class HomeInstallRibbon extends StatefulWidget {
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const HomeInstallRibbon({super.key, required this.onTap, required this.onDismiss});

  @override
  State<HomeInstallRibbon> createState() => _HomeInstallRibbonState();
}

class _HomeInstallRibbonState extends State<HomeInstallRibbon> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(duration: const Duration(milliseconds: 600), vsync: this)..forward();
  late final Animation<double> _slideAnimation = Tween<double>(begin: -1.0, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  late final Animation<double> _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<SettingsProvider>(context).language;
    final isDark = theme.brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => FractionalTranslation(
        translation: Offset(0.0, _slideAnimation.value),
        child: Opacity(opacity: _opacityAnimation.value, child: child),
      ),
      child: _buildRibbonSurface(theme, isDark, lang),
    );
  }

  Widget _buildRibbonSurface(ThemeData theme, bool isDark, String lang) {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
              theme.colorScheme.primary.withValues(alpha: isDark ? 0.04 : 0.02),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border(bottom: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.1), width: 1)),
        ),
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: _buildRibbonRow(theme, lang),
          ),
        ),
      ),
    );
  }

  Widget _buildRibbonRow(ThemeData theme, String lang) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: theme.colorScheme.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
          child: Icon(Icons.download_for_offline, color: theme.colorScheme.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.get('install_banner_title', lang), style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary, fontSize: 14)),
              Text(AppStrings.get('install_banner_subtitle', lang), style: TextStyle(fontSize: 12, color: theme.colorScheme.secondary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded, size: 20),
          onPressed: widget.onDismiss,
          color: theme.colorScheme.onSurfaceVariant,
          tooltip: AppStrings.get('dismiss', lang),
        ),
      ],
    );
  }
}

void showManualInstallDialog(BuildContext context, {required bool isIos}) {
  final lang = Provider.of<SettingsProvider>(context, listen: false).language;
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(AppStrings.get('install_app_title', lang)),
      content: Text(AppStrings.get(isIos ? 'install_ios_desc' : 'install_manual_desc', lang)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.get('ok', lang))),
      ],
    ),
  );
}
