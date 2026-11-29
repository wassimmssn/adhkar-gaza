import 'package:flutter/material.dart';
import 'spiritual_avatar_presets.dart';

class UserAvatar extends StatelessWidget {
  final double size;
  final String? photoUrl;
  final String displayName;
  final bool isLoggedIn;
  final bool showEditBadge;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.size = 40,
    this.photoUrl,
    this.displayName = '',
    this.isLoggedIn = false,
    this.showEditBadge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = displayName.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : (isLoggedIn ? 'U' : '');
    final avatarContent = _resolveAvatarContent(context, initial);

    if (!showEditBadge && onTap == null) return avatarContent;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomRight,
        children: [
          avatarContent,
          if (showEditBadge) _buildEditBadge(context),
        ],
      ),
    );
  }

  Widget _resolveAvatarContent(BuildContext context, String initial) {
    if (photoUrl != null && photoUrl!.startsWith('preset:')) {
      return _buildPresetAvatar();
    }
    if (photoUrl != null && photoUrl!.startsWith('initial:')) {
      return _buildGradientInitialAvatar(initial);
    }
    if (photoUrl != null && photoUrl!.startsWith('http')) {
      return _buildNetworkAvatar(initial);
    }
    if (isLoggedIn && initial.isNotEmpty) {
      return _buildGradientCircle([const Color(0xFF0D9488), const Color(0xFF0F766E)],
          Text(initial, style: _initialStyle()));
    }
    return _buildGuestPlaceholder(context);
  }

  Widget _buildPresetAvatar() {
    final preset = kSpiritualPresets.firstWhere(
      (p) => p.id == photoUrl,
      orElse: () => kSpiritualPresets.first,
    );
    return _buildGradientCircle(
      preset.gradientColors,
      Icon(preset.icon, size: size * 0.52, color: Colors.white),
    );
  }

  Widget _buildGradientInitialAvatar(String initial) {
    final parts = photoUrl!.split(':');
    final gradIndex = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    final colors = kInitialGradients[gradIndex % kInitialGradients.length];
    return _buildGradientCircle(
      colors,
      Text(initial.isNotEmpty ? initial : 'G', style: _initialStyle()),
    );
  }

  Widget _buildNetworkAvatar(String initial) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: size * 0.2, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          photoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildGradientCircle(
            const [Color(0xFF0D9488), Color(0xFF0F766E)],
            Text(initial.isNotEmpty ? initial : 'A', style: _initialStyle()),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestPlaceholder(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withValues(alpha: 0.12)),
      child: Center(child: Icon(Icons.person_rounded, size: size * 0.55, color: primary)),
    );
  }

  Widget _buildGradientCircle(List<Color> colors, Widget child) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [
          BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: size * 0.25, offset: const Offset(0, 2)),
        ],
      ),
      child: Center(child: child),
    );
  }

  TextStyle _initialStyle() {
    return TextStyle(fontFamily: 'Cairo', fontSize: size * 0.48, fontWeight: FontWeight.w800, color: Colors.white);
  }

  Widget _buildEditBadge(BuildContext context) {
    return Positioned(
      right: -2,
      bottom: -2,
      child: Container(
        padding: EdgeInsets.all(size * 0.08),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
        ),
        child: Icon(Icons.edit_rounded, size: size * 0.28, color: Colors.white),
      ),
    );
  }
}
