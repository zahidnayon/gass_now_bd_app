import 'package:flutter/material.dart';

/// Responsive Helper for responsive design across all devices
class ResponsiveHelper {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late bool isPortrait;
  static late bool isMobilePortrait;
  static late bool isMobileLandscape;
  static late bool isTabletPortrait;
  static late bool isTabletLandscape;

  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;
    isPortrait = _mediaQueryData.orientation == Orientation.portrait;
    isMobilePortrait = isPortrait && screenWidth < 600;
    isMobileLandscape = !isPortrait && screenWidth < 900;
    isTabletPortrait = isPortrait && screenWidth >= 600;
    isTabletLandscape = !isPortrait && screenWidth >= 900;
  }

  // Device type detection
  static bool get isMobile => screenWidth < 600;
  static bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  static bool get isDesktop => screenWidth >= 1200;

  // Responsive padding
  static EdgeInsets responsivePadding({
    double mobile = 16,
    double tablet = 24,
    double desktop = 32,
  }) {
    double value = mobile;
    if (isTablet) value = tablet;
    if (isDesktop) value = desktop;
    return EdgeInsets.all(value);
  }

  // Responsive font size
  static double responsiveFontSize({
    required double mobile,
    double tablet = 0,
    double desktop = 0,
  }) {
    double tabletSize = tablet == 0 ? mobile * 1.2 : tablet;
    double desktopSize = desktop == 0 ? mobile * 1.5 : desktop;

    if (isDesktop) return desktopSize;
    if (isTablet) return tabletSize;
    return mobile;
  }

  // Grid column count
  static int get gridColumns {
    if (isDesktop) return 4;
    if (isTablet) return 2;
    return 1;
  }

  // List item height
  static double get listItemHeight {
    if (isTablet) return 140;
    return 120;
  }

  // Safe margins
  static EdgeInsets get safePadding => EdgeInsets.all(blockSizeHorizontal * 4);
  static EdgeInsets get safeMargin => EdgeInsets.symmetric(
    horizontal: blockSizeHorizontal * 4,
    vertical: blockSizeVertical * 2,
  );
}

/// Responsive Widget - Simplifies responsive building
class ResponsiveWidget extends StatelessWidget {
  final Widget Function(BuildContext, BoxConstraints) builder;

  const ResponsiveWidget({
    Key? key,
    required this.builder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        ResponsiveHelper.init(context);
        return builder(context, constraints);
      },
    );
  }
}

/// Responsive Container
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsets? padding;
  final Color? color;
  final BoxDecoration? decoration;

  const ResponsiveContainer({
    Key? key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.color,
    this.decoration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ResponsiveWidget(
      builder: (context, constraints) {
        final defaultMaxWidth = ResponsiveHelper.isMobile ? double.infinity : 600.0;
        final max = maxWidth ?? defaultMaxWidth;

        return Container(
          constraints: BoxConstraints(maxWidth: max),
          padding: padding ?? ResponsiveHelper.responsivePadding(),
          color: color,
          decoration: decoration,
          child: child,
        );
      },
    );
  }
}