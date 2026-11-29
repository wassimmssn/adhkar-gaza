import 'dart:ui';
import 'package:flutter/material.dart';

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final double scrollOffset;
  final Widget? bottom;
  final double bottomHeight;

  const GlassAppBar({
    super.key,
    this.title = '',
    this.titleWidget,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.scrollOffset = 0.0,
    this.bottom,
    this.bottomHeight = 0.0,
  });

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight + bottomHeight);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ratio = (scrollOffset / 40.0).clamp(0.0, 1.0);
    final bgAlpha = (ratio * (isDark ? 0.78 : 0.85)).clamp(0.0, 0.85);
    final borderAlpha = (ratio * (isDark ? 0.25 : 0.18)).clamp(0.0, 0.25);

    final bgColor = isDark
        ? Color.fromRGBO(9, 13, 22, bgAlpha)
        : Color.fromRGBO(250, 248, 245, bgAlpha);
    final borderColor = isDark
        ? Color.fromRGBO(45, 212, 191, borderAlpha)
        : Color.fromRGBO(17, 94, 84, borderAlpha);

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: ratio * 16.0, sigmaY: ratio * 16.0),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            border: Border(bottom: BorderSide(color: borderColor, width: 1.0)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: kToolbarHeight, child: _buildToolbar(context, isDark)),
                ?bottom,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, bool isDark) {
    final canPop = showBackButton && Navigator.canPop(context);
    final backBtn = canPop
        ? IconButton(
            icon: Transform.scale(
              scaleX: Directionality.of(context) == TextDirection.rtl ? -1 : 1,
              child: const Icon(Icons.arrow_back_rounded),
            ),
            onPressed: () => Navigator.pop(context),
          )
        : null;

    return NavigationToolbar(
      leading: leading ?? backBtn,
      middle: titleWidget ??
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1A2A2A),
            ),
          ),
      trailing: actions != null
          ? Row(mainAxisSize: MainAxisSize.min, children: actions!)
          : null,
    );
  }
}
