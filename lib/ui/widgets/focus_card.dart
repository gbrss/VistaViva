import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Tarjeta utilizable con toque, mouse, teclado y control remoto.
class FocusCard extends StatefulWidget {
  const FocusCard({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.autofocus = false,
    this.zoom = 1.06,
  });

  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool autofocus;

  /// Cuánto crece al tener el foco.
  final double zoom;

  @override
  State<FocusCard> createState() => _FocusCardState();
}

class _FocusCardState extends State<FocusCard> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _focused || _hovered;
    return AnimatedScale(
      scale: active ? widget.zoom : 1,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: active ? Brand.gradient : null,
          boxShadow: [
            if (active)
              BoxShadow(
                  color: Brand.violet.withValues(alpha: 0.55), blurRadius: 24),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Material(
            color: Brand.panel,
            child: InkWell(
              autofocus: widget.autofocus,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onFocusChange: (v) {
                setState(() => _focused = v);
                if (v) {
                  Scrollable.ensureVisible(context,
                      alignment: 0.5,
                      duration: const Duration(milliseconds: 200));
                }
              },
              onHover: (v) => setState(() => _hovered = v),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
