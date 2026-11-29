import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/settings_provider.dart';

class GlassSheetFrame extends StatelessWidget {
  final List<Widget> children;

  const GlassSheetFrame({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF115E54);
    return SafeArea(
      child: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: _sheetDecoration(isDark, primaryColor),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHandle(isDark),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _sheetDecoration(bool isDark, Color primaryColor) {
    return BoxDecoration(
      color: isDark ? const Color(0xFF131B2E) : Colors.white,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.35 : 0.25), width: 1.5),
      boxShadow: [
        BoxShadow(
          color: isDark ? Colors.black.withValues(alpha: 0.5) : const Color(0x24115E54),
          blurRadius: 32,
          offset: const Offset(0, -6),
        ),
      ],
    );
  }

  Widget _buildHandle(bool isDark) {
    return Container(
      width: 44,
      height: 5,
      decoration: BoxDecoration(
        color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class ShareGlassSheet extends StatelessWidget {
  const ShareGlassSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF115E54);
    final lang = Provider.of<SettingsProvider>(context, listen: false).language;

    return GlassSheetFrame(
      children: [
        _buildHeaderIcon(isDark, primaryColor),
        const SizedBox(height: 14),
        _buildTitleAndDesc(isDark, lang),
        const SizedBox(height: 24),
        _buildCopyButton(context, primaryColor, lang),
      ],
    );
  }

  Widget _buildHeaderIcon(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.10),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.share_rounded, size: 32, color: primaryColor),
    );
  }

  Widget _buildTitleAndDesc(bool isDark, String lang) {
    return Column(
      children: [
        Text(
          AppStrings.get('share_modal_title', lang),
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF115E54),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.get('share_modal_desc', lang),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildCopyButton(BuildContext context, Color primaryColor, String lang) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
      ),
      icon: const Icon(Icons.copy_rounded, color: Colors.white),
      label: Text(
        AppStrings.get('share_copy_link', lang),
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      onPressed: () {
        Clipboard.setData(const ClipboardData(text: 'https://adhkar-gaza.pages.dev'));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.get('share_copied_success', lang)),
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }
}
