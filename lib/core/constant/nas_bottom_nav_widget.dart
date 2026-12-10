import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:nas_flutter_sdk/core/constant/nas_colors_custom.dart';

/// Data model describing a single tab in [NasBottomNavBar] / [NasBottomNavWidget].
class NasBottomNavItem {
  final IconData icon;
  final String label;
  final int badgeCount;

  const NasBottomNavItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });
}

/// Reusable bottom navigation shell using [ValueNotifier] + [ValueListenableBuilder].
///
/// Works without `Provider`, external `ChangeNotifier` controllers, or `setState`.
/// Optionally accepts an external [controller] if a parent needs to switch tabs
/// programmatically; otherwise it manages an internal [ValueNotifier<int>].
class NasBottomNavWidget extends StatefulWidget {
  final List<Widget> pages;
  final List<NasBottomNavItem> items;
  final ValueNotifier<int>? controller;
  final int initialIndex;
  final bool keepPagesAlive;
  final FutureOr<bool> Function(int newIndex)? onBeforeTabChange;
  final ValueChanged<int>? onTabChanged;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;

  const NasBottomNavWidget({
    super.key,
    required this.pages,
    required this.items,
    this.controller,
    this.initialIndex = 0,
    this.keepPagesAlive = true,
    this.onBeforeTabChange,
    this.onTabChanged,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
  }) : assert(pages.length == items.length, 'pages and items must have the same length');

  @override
  State<NasBottomNavWidget> createState() => _NasBottomNavWidgetState();
}

class _NasBottomNavWidgetState extends State<NasBottomNavWidget> {
  late final ValueNotifier<int> _notifier;
  late final bool _ownsNotifier;

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.controller == null;
    _notifier = widget.controller ?? ValueNotifier<int>(widget.initialIndex);
  }

  @override
  void dispose() {
    if (_ownsNotifier) {
      _notifier.dispose();
    }
    super.dispose();
  }

  Future<void> _handleTap(int index) async {
    if (_notifier.value == index) return;

    if (widget.onBeforeTabChange != null) {
      final allowed = await widget.onBeforeTabChange!(index);
      if (!allowed) return;
    }

    _notifier.value = index;
    widget.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _notifier,
      builder: (context, currentIndex, _) {
        return Column(
          children: [
            Expanded(
              child: widget.keepPagesAlive
                  ? IndexedStack(index: currentIndex, children: widget.pages)
                  : widget.pages[currentIndex],
            ),
            NasBottomNavBar(
              currentIndex: currentIndex,
              onTap: _handleTap,
              items: widget.items,
              backgroundColor: widget.backgroundColor,
              selectedColor: widget.selectedColor,
              unselectedColor: widget.unselectedColor,
            ),
          ],
        );
      },
    );
  }
}

/// Pure stateless bottom navigation bar widget with badge support.
class NasBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NasBottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedColor;
  final Color? unselectedColor;

  const NasBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = selectedColor ?? Colors.yellow;
    final inactiveColor = unselectedColor ?? Colors.grey[200] ?? Colors.white70;

    return Container(
      decoration: BoxDecoration(color: backgroundColor ?? nasPrimaryColor(context)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final selected = i == currentIndex;
              final itemColor = selected ? activeColor : inactiveColor;
              final labelStyle = nasTextTheme(context).bodySmall?.copyWith(
                fontSize: 10,
                height: 1.1,
                color: itemColor,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
              );

              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NasNavIconWithBadge(
                        icon: item.icon,
                        color: itemColor,
                        badgeCount: item.badgeCount,
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 22,
                        child: Center(
                          child: Text(
                            item.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NasNavIconWithBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int badgeCount;

  const _NasNavIconWithBadge({
    required this.icon,
    required this.color,
    required this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 24, color: color);
    if (badgeCount <= 0) return iconWidget;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        iconWidget,
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: nasRed,
              borderRadius: BorderRadius.circular(10),
            ),
            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
            child: Text(
              badgeCount > 99 ? '99+' : '$badgeCount',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
