import 'package:flutter/material.dart';

class NeumorphicTheme {
  // Light theme colors
  static const lightBaseColor = Color(0xFFE0E5EC);
  static final lightDarkShadow = Colors.grey[500]!.withOpacity(0.5);
  static final lightLightShadow = Colors.white.withOpacity(0.8);
  static const lightTextColor = Color(0xFF2D3436);
  static final lightSubtitleColor = Colors.grey[600]!;

  // Dark theme colors
  static const darkBaseColor = Color(0xFF23272C);
  static final darkDarkShadow = const Color(0xFF16181B).withOpacity(0.7);
  static final darkLightShadow = const Color(0xFF3A3F46).withOpacity(0.3);
  static const darkTextColor = Color(0xFFE4E6EB);
  static final darkSubtitleColor = Colors.grey[400]!;

  // Accent color - a soft purple that matches the app's theme
  static const accentColor = Color(0xFF6B4AA3);
  static const accentColorDark = Color(0xFF8E6CC7);

  // Current theme getters
  static bool _isDark = false;
  static bool get isDark => _isDark;
  static set isDark(bool value) => _isDark = value;

  static Color get baseColor => _isDark ? darkBaseColor : lightBaseColor;
  static Color get darkShadow => _isDark ? darkDarkShadow : lightDarkShadow;
  static Color get lightShadow => _isDark ? darkLightShadow : lightLightShadow;
  static Color get textColor => _isDark ? darkTextColor : lightTextColor;
  static Color get subtitleColor => _isDark ? darkSubtitleColor : lightSubtitleColor;
  static Color get accent => _isDark ? accentColorDark : accentColor;
  
  static BoxDecoration buttonDecoration({bool isPressed = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: baseColor,
      boxShadow: isPressed ? [
        BoxShadow(
          color: darkShadow,
          offset: const Offset(2, 2),
          blurRadius: 2,
          spreadRadius: -2,
        ),
        BoxShadow(
          color: lightShadow,
          offset: const Offset(-2, -2),
          blurRadius: 2,
          spreadRadius: -2,
        ),
      ] : [
        BoxShadow(
          color: darkShadow,
          offset: const Offset(3, 3),
          blurRadius: 5,
          spreadRadius: -3,
        ),
        BoxShadow(
          color: lightShadow,
          offset: const Offset(-3, -3),
          blurRadius: 5,
          spreadRadius: -3,
        ),
      ],
    );
  }

  static BoxDecoration insetDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: baseColor,
      boxShadow: [
        BoxShadow(
          color: darkShadow,
          offset: const Offset(-3, -3),
          blurRadius: 5,
          spreadRadius: -3,
        ),
        BoxShadow(
          color: lightShadow,
          offset: const Offset(3, 3),
          blurRadius: 5,
          spreadRadius: -3,
        ),
      ],
    );
  }

  static BoxDecoration containerDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      color: baseColor,
      boxShadow: [
        BoxShadow(
          color: darkShadow,
          offset: const Offset(5, 5),
          blurRadius: 10,
          spreadRadius: -5,
        ),
        BoxShadow(
          color: lightShadow,
          offset: const Offset(-5, -5),
          blurRadius: 10,
          spreadRadius: -5,
        ),
      ],
    );
  }

  static InputDecoration textFieldDecoration({String? labelText}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: TextStyle(color: subtitleColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: baseColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accentColor.withOpacity(0.5)),
      ),
    );
  }
}

class NeumorphicButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;
  final EdgeInsets padding;
  final double borderRadius;
  final Color? color;

  const NeumorphicButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 12,
    this.color,
  });

  @override
  State<NeumorphicButton> createState() => _NeumorphicButtonState();
}

class _NeumorphicButtonState extends State<NeumorphicButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: widget.padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          color: widget.color ?? NeumorphicTheme.baseColor,
          boxShadow: _isPressed ? [
            BoxShadow(
              color: NeumorphicTheme.darkShadow,
              offset: const Offset(2, 2),
              blurRadius: 2,
              spreadRadius: -2,
            ),
            BoxShadow(
              color: NeumorphicTheme.lightShadow,
              offset: const Offset(-2, -2),
              blurRadius: 2,
              spreadRadius: -2,
            ),
          ] : [
            BoxShadow(
              color: NeumorphicTheme.darkShadow,
              offset: const Offset(3, 3),
              blurRadius: 5,
              spreadRadius: -3,
            ),
            BoxShadow(
              color: NeumorphicTheme.lightShadow,
              offset: const Offset(-3, -3),
              blurRadius: 5,
              spreadRadius: -3,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

class NeumorphicCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final bool inset;

  const NeumorphicCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.inset = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: inset 
          ? NeumorphicTheme.insetDecoration()
          : NeumorphicTheme.containerDecoration(),
      child: child,
    );
  }
}

class NeumorphicTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefix;
  final Widget? suffix;
  final int? maxLines;

  const NeumorphicTextField({
    super.key,
    this.controller,
    this.labelText,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.prefix,
    this.suffix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: NeumorphicTheme.insetDecoration(),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        obscureText: obscureText,
        maxLines: maxLines,
        style: TextStyle(color: NeumorphicTheme.textColor),
        decoration: NeumorphicTheme.textFieldDecoration(labelText: labelText).copyWith(
          prefixIcon: prefix,
          suffixIcon: suffix,
        ),
      ),
    );
  }
}