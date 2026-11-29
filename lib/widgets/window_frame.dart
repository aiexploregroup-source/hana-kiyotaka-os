import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

/// Adds a custom Windows title bar with a stable dark style and white controls.
/// Other platforms are returned unchanged.
class DesktopWindowFrame extends StatelessWidget {
  const DesktopWindowFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isWindowsDesktop =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
    if (!isWindowsDesktop) return child;

    return Column(
      children: [
        const _WindowsTitleBar(),
        Expanded(child: child),
      ],
    );
  }
}

class _WindowsTitleBar extends StatefulWidget {
  const _WindowsTitleBar();

  @override
  State<_WindowsTitleBar> createState() => _WindowsTitleBarState();
}

class _WindowsTitleBarState extends State<_WindowsTitleBar>
    with WindowListener {
  bool _maximized = false;

  static const _barColor = Color(0xFF050507);
  static const _dividerColor = Color(0x14FFFFFF);
  static const _labelColor = Color(0xD9FFFFFF);

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _syncMaximized();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _syncMaximized() async {
    try {
      final value = await windowManager.isMaximized();
      if (mounted) setState(() => _maximized = value);
    } catch (_) {
      // Window state is a nicety; controls still work without it.
    }
  }

  Future<void> _toggleMaximize() async {
    try {
      if (await windowManager.isMaximized()) {
        await windowManager.unmaximize();
      } else {
        await windowManager.maximize();
      }
      await _syncMaximized();
    } catch (_) {
      // Ignore unsupported window operations.
    }
  }

  @override
  void onWindowMaximize() => _syncMaximized();

  @override
  void onWindowUnmaximize() => _syncMaximized();

  @override
  void onWindowRestore() => _syncMaximized();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Container(
        height: 38,
        color: _barColor,
        child: Row(
          children: [
            Expanded(
              child: DragToMoveArea(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Hana Kiyotaka Study OS',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: _labelColor,
                        decoration: TextDecoration.none,
                        decorationColor: Colors.transparent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _WindowButton(
              icon: Icons.remove_rounded,
              label: 'Minimize',
              onTap: windowManager.minimize,
            ),
            _WindowButton(
              icon: _maximized
                  ? Icons.filter_none_rounded
                  : Icons.crop_square_rounded,
              label: _maximized ? 'Restore' : 'Maximize',
              onTap: _toggleMaximize,
            ),
            _WindowButton(
              icon: Icons.close_rounded,
              label: 'Close',
              close: true,
              onTap: windowManager.close,
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowButton extends StatefulWidget {
  const _WindowButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.close = false,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() onTap;
  final bool close;

  @override
  State<_WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<_WindowButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final hoverColor = widget.close
        ? const Color(0xFFE81123)
        : const Color(0xFF24242C);

    return Semantics(
      button: true,
      label: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hover ? hoverColor : Colors.transparent,
          width: 46,
          height: 38,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => unawaited(widget.onTap()),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: _WindowsTitleBarState._dividerColor,
                      width: 1,
                    ),
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
