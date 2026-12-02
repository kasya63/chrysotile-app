import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Tabs in the order of MainShell; «Видео» only in the video test build.
const _items = [
  (Icons.home_outlined, Icons.home_rounded, 'Главная'),
  if (AppConfig.videoTest)
    (Icons.smart_display_outlined, Icons.smart_display, 'Видео'),
  (Icons.bookmark_border_rounded, Icons.bookmark_rounded, 'Закладки'),
  (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Ещё'),
];

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : Colors.white;
    final inactive =
        isDark ? AppColors.darkTextSoft : Colors.black.withValues(alpha: 0.45);
    final active = isDark ? AppColors.blueSoft : AppColors.blue;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Material(
      elevation: 0,
      color: bg,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.25),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final (i, item) in _items.indexed)
                  _NavItem(
                    icon: item.$1,
                    selectedIcon: item.$2,
                    label: item.$3,
                    selected: selectedIndex == i,
                    activeColor: active,
                    inactiveColor: inactive,
                    animate: !disableAnimations,
                    onTap: () => onSelected(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.animate,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : inactiveColor;
    final duration =
        animate ? const Duration(milliseconds: 180) : Duration.zero;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: SizedBox(
          width: 76,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: duration,
                child: Icon(
                  selected ? selectedIcon : icon,
                  key: ValueKey<bool>(selected),
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
