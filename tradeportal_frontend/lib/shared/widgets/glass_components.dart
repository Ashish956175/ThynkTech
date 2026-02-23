import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';

enum GlassIntensity { low, medium, high }

class GlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final Color? color;
  final GlassIntensity intensity;
  final bool hasBorder;
  final double? opacity;

  const GlassBox({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.color,
    this.intensity = GlassIntensity.low,
    this.hasBorder = true,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    double blur;
    double effectiveOpacity = opacity ?? (isDark ? 0.1 : 0.05);

    switch (intensity) {
      case GlassIntensity.low:
        blur = 5;
        break;
      case GlassIntensity.medium:
        blur = 10;
        break;
      case GlassIntensity.high:
        blur = 20;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 10,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
              color: (color ?? (isDark ? Colors.white : Colors.black)).withOpacity(effectiveOpacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: hasBorder ? Border.all(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.1),
                width: 1.0,
              ) : null,
              gradient: intensity == GlassIntensity.high ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                  (isDark ? Colors.white : Colors.black).withOpacity(0.01),
                ],
              ) : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassTextField extends StatelessWidget {
  final String hintText;
  final String? label;
  final IconData? prefixIcon;
  final bool isPassword;
  final TextEditingController? controller;

  const GlassTextField({
    super.key,
    required this.hintText,
    this.label,
    this.prefixIcon,
    this.isPassword = false,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
        GlassBox(
          opacity: 0.05,
          borderRadius: 15,
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.white70) : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            ),
          ),
        ),
      ],
    );
  }
}

class GlassButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? color;

  const GlassButton({
    super.key,
    required this.text,
    this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: GlassBox(
        opacity: 0.2,
        borderRadius: 15,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                (color ?? AppTheme.saffronAccent).withOpacity(0.5),
                (color ?? AppTheme.saffronAccent).withOpacity(0.2),
              ],
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
