import 'dart:math' as math;
import 'package:flutter/material.dart';

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) => MediaQuery.sizeOf(context).height;

  static bool isSmallPhone(BuildContext context) => width(context) < 380;

  static bool isMobile(BuildContext context) => width(context) < 650;

  static bool isTablet(BuildContext context) =>
      width(context) >= 650 && width(context) < 1100;

  static bool isDesktop(BuildContext context) => width(context) >= 1100;

  static bool isShortScreen(BuildContext context) => height(context) < 640;

  static double horizontalPadding(BuildContext context) {
    final w = width(context);
    if (w >= 1100) return 32.0;
    if (w >= 650) return 24.0;
    if (w < 380) return 14.0;
    return 18.0;
  }

  static int gridColumns(
    BuildContext context, {
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
  }) {
    final w = width(context);
    if (w >= 1100) return desktop;
    if (w >= 650) return tablet;
    if (w < 340 && mobile > 1) return mobile - 1;
    return mobile;
  }

  static double adaptiveFont(
    BuildContext context,
    double baseSize, {
    double minScale = 0.85,
    double maxScale = 1.2,
  }) {
    final w = width(context);
    final scale = (w / 390.0).clamp(minScale, maxScale);
    return baseSize * scale;
  }

  static double clampSize(
    BuildContext context,
    double fractionOfMinDimension, {
    double min = 0,
    double max = double.infinity,
  }) {
    final size = MediaQuery.sizeOf(context);
    final basis = math.min(size.width, size.height) * fractionOfMinDimension;
    return basis.clamp(min, max).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1100) {
          return desktop;
        } else if (constraints.maxWidth >= 650 && tablet != null) {
          return tablet!;
        } else {
          return mobile;
        }
      },
    );
  }
}

class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 900,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );

    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }

    return Align(
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}
