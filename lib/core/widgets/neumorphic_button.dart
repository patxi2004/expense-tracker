import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';

class NeumorphicButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  const NeumorphicButton({
    super.key,
    required this.child,
    this.onPressed,
    this.borderRadius = 12.0,
    this.padding,
    this.backgroundColor,
  });

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
      widget.onPressed?.call();
    }
  }

  void _handleTapCancel() {
    if (widget.onPressed != null) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? _handleTapDown : null,
      onTapUp: enabled ? _handleTapUp : null,
      onTapCancel: enabled ? _handleTapCancel : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? NeumorphicTheme.baseColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: enabled
              ? [
                  if (!_isPressed) ...[
                    BoxShadow(
                      color: NeumorphicTheme.darkShadow,
                      offset: const Offset(4, 4),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                    BoxShadow(
                      color: NeumorphicTheme.lightShadow,
                      offset: const Offset(-4, -4),
                      blurRadius: 8,
                      spreadRadius: -2,
                    ),
                  ],
                  if (_isPressed) ...[
                    BoxShadow(
                      color: NeumorphicTheme.darkShadow,
                      offset: const Offset(2, 2),
                      blurRadius: 4,
                      spreadRadius: -1,
                    ),
                    BoxShadow(
                      color: NeumorphicTheme.lightShadow,
                      offset: const Offset(-2, -2),
                      blurRadius: 4,
                      spreadRadius: -1,
                    ),
                  ],
                ]
              : [],
        ),
        child: Center(
          child: DefaultTextStyle(
            style: TextStyle(
              color: enabled ? null : NeumorphicTheme.textColor.withOpacity(0.5),
            ),
            child: IconTheme(
              data: IconThemeData(
                color: enabled ? null : NeumorphicTheme.textColor.withOpacity(0.5),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}