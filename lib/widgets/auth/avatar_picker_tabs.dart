import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../services/auth_service.dart';
import '../user_avatar.dart';

class AvatarGalleryTab extends StatelessWidget {
  final bool isAr;
  final void Function(String avatarId) onSelect;

  const AvatarGalleryTab({super.key, required this.isAr, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 14,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: kSpiritualPresets.length,
      itemBuilder: (context, index) => _buildPresetItem(kSpiritualPresets[index]),
    );
  }

  Widget _buildPresetItem(SpiritualAvatarPreset preset) {
    return InkWell(
      onTap: () => onSelect(preset.id),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          UserAvatar(size: 52, photoUrl: preset.id),
          const SizedBox(height: 6),
          Text(
            isAr ? preset.labelAr : preset.labelFr,
            style: TextStyle(fontFamily: isAr ? 'Cairo' : 'Roboto', fontSize: 10.5, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class AvatarInitialsTab extends StatelessWidget {
  final bool isAr;
  final bool isDark;
  final String displayName;
  final void Function(String avatarId) onSelect;

  const AvatarInitialsTab({
    super.key,
    required this.isAr,
    required this.isDark,
    required this.displayName,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final themes = [
      ('initial:0', isAr ? 'زمردي ذهبي' : 'Émeraude'),
      ('initial:1', isAr ? 'أزرق ليلي' : 'Bleu Nuit'),
      ('initial:2', isAr ? 'عنبر ملكي' : 'Ambre Doré'),
      ('initial:3', isAr ? 'أرجواني' : 'Pourpre'),
    ];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 1.4,
        ),
        itemCount: themes.length,
        itemBuilder: (context, index) => _buildInitialCard(themes[index].$1, themes[index].$2),
      ),
    );
  }

  Widget _buildInitialCard(String id, String name) {
    return InkWell(
      onTap: () => onSelect(id),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            UserAvatar(size: 46, photoUrl: id, displayName: displayName, isLoggedIn: true),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(fontFamily: isAr ? 'Cairo' : 'Roboto', fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AvatarUrlTab extends StatelessWidget {
  final bool isAr;
  final String lang;
  final TextEditingController urlController;
  final AuthService authService;
  final void Function(String avatarId) onSelect;

  const AvatarUrlTab({
    super.key,
    required this.isAr,
    required this.lang,
    required this.urlController,
    required this.authService,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildUrlField(),
          const SizedBox(height: 14),
          _buildApplyButton(),
          const SizedBox(height: 24),
          if (authService.isLoggedIn) ...[
            const Divider(),
            const SizedBox(height: 12),
            _buildResetGoogleButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildUrlField() {
    return TextField(
      controller: urlController,
      decoration: InputDecoration(
        labelText: AppStrings.get('avatar_url_hint', lang),
        prefixIcon: const Icon(Icons.link_rounded),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        icon: const Icon(Icons.check_rounded, size: 18),
        label: Text(AppStrings.get('avatar_url_apply', lang), style: const TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () {
          final url = urlController.text.trim();
          if (url.startsWith('http')) onSelect(url);
        },
      ),
    );
  }

  Widget _buildResetGoogleButton() {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.account_circle_rounded, size: 20),
      label: Text(
        AppStrings.get('avatar_google_photo', lang),
        style: TextStyle(fontFamily: isAr ? 'Cairo' : 'Roboto', fontWeight: FontWeight.w600),
      ),
      onPressed: () => onSelect('initial:0'),
    );
  }
}
