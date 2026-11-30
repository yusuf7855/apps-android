import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Brand-level colors that Material's [ColorScheme] has no slot for.
@immutable
class BrandTheme extends ThemeExtension<BrandTheme> {
  const BrandTheme({
    required this.gradient,
    required this.success,
    required this.warning,
    required this.cardBorder,
    required this.glow,
    required this.blobs,
  });

  /// Main brand gradient (buttons, hero areas, progress rings).
  final List<Color> gradient;
  final Color success;
  final Color warning;
  final Color cardBorder;

  /// Soft colored shadow used under primary elements.
  final Color glow;

  /// Colors for the animated aurora background.
  final List<Color> blobs;

  LinearGradient get linearGradient => LinearGradient(
    colors: gradient,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BrandTheme of(BuildContext context) =>
      Theme.of(context).extension<BrandTheme>()!;

  @override
  BrandTheme copyWith({
    List<Color>? gradient,
    Color? success,
    Color? warning,
    Color? cardBorder,
    Color? glow,
    List<Color>? blobs,
  }) {
    return BrandTheme(
      gradient: gradient ?? this.gradient,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      cardBorder: cardBorder ?? this.cardBorder,
      glow: glow ?? this.glow,
      blobs: blobs ?? this.blobs,
    );
  }

  @override
  BrandTheme lerp(BrandTheme? other, double t) {
    if (other == null) return this;
    List<Color> lerpList(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length && i < b.length; i++)
        Color.lerp(a[i], b[i], t)!,
    ];
    return BrandTheme(
      gradient: lerpList(gradient, other.gradient),
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      blobs: lerpList(blobs, other.blobs),
    );
  }
}

const String kFontFamily = 'packages/app_core/PlusJakartaSans';

/// Builds the full [ThemeData] for an app from its brand colors.
///
/// Every app in the portfolio shares the same component styling and only
/// differs in [seed] and [gradient], which keeps the apps consistent and
/// makes a new app look finished on day one.
ThemeData buildAppTheme({
  required Color seed,
  required List<Color> gradient,
  required Brightness brightness,
  String fontFamily = kFontFamily,
}) {
  final isDark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );

  // Neutral, slightly cool surfaces read more "modern" than tinted M3 ones.
  final scheme = base.copyWith(
    surface: isDark ? const Color(0xFF0E1015) : const Color(0xFFF6F7FB),
    surfaceContainerLowest: isDark
        ? const Color(0xFF0B0C10)
        : const Color(0xFFFFFFFF),
    surfaceContainerLow: isDark
        ? const Color(0xFF15171D)
        : const Color(0xFFFFFFFF),
    surfaceContainer: isDark
        ? const Color(0xFF1A1D24)
        : const Color(0xFFF0F2F7),
    surfaceContainerHigh: isDark
        ? const Color(0xFF21242C)
        : const Color(0xFFE9ECF3),
    surfaceContainerHighest: isDark
        ? const Color(0xFF292D36)
        : const Color(0xFFE2E6EE),
    onSurface: isDark ? const Color(0xFFF2F3F7) : const Color(0xFF12141A),
    onSurfaceVariant: isDark
        ? const Color(0xFFA3A8B5)
        : const Color(0xFF5D6372),
    outlineVariant: isDark ? const Color(0xFF2C3039) : const Color(0xFFE1E4EC),
  );

  final brand = BrandTheme(
    gradient: gradient,
    success: isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A),
    warning: isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
    cardBorder: isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.05),
    glow: gradient.first.withValues(alpha: isDark ? 0.45 : 0.35),
    blobs: [
      for (final c in gradient) c.withValues(alpha: isDark ? 0.28 : 0.20),
    ],
  );

  final textTheme = _textTheme(
    ThemeData(brightness: brightness).textTheme,
    scheme,
    fontFamily,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: fontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: scheme.surface,
    splashFactory: InkSparkle.splashFactory,
    extensions: [brand],
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      foregroundColor: scheme.onSurface,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.lgAll,
        side: BorderSide(color: brand.cardBorder),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
        textStyle: textTheme.titleMedium,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: textTheme.titleSmall,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: textTheme.labelLarge,
        shape: const RoundedRectangleBorder(borderRadius: Radii.smAll),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.md,
      ),
      border: const OutlineInputBorder(
        borderRadius: Radii.mdAll,
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: Radii.mdAll,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: Radii.mdAll,
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      hintStyle: textTheme.bodyLarge?.copyWith(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: scheme.surfaceContainerLow.withValues(alpha: 0.92),
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
      indicatorShape: const StadiumBorder(),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelSmall?.copyWith(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? scheme.onSurface
              : scheme.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: scheme.onSurfaceVariant.withValues(alpha: 0.35),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: Radii.xlAll),
      titleTextStyle: textTheme.titleLarge,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark
          ? const Color(0xFF2A2E38)
          : const Color(0xFF1B1E26),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
      elevation: 0,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? scheme.primary : null,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      labelStyle: textTheme.labelLarge,
      showCheckmark: false,
      selectedColor: scheme.primary.withValues(alpha: 0.16),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all(const StadiumBorder()),
        side: WidgetStateProperty.all(BorderSide(color: scheme.outlineVariant)),
        textStyle: WidgetStateProperty.all(textTheme.labelLarge),
      ),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.md),
      shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
      titleTextStyle: textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      subtitleTextStyle: textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      iconColor: scheme.onSurfaceVariant,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

TextTheme _textTheme(TextTheme base, ColorScheme scheme, String fontFamily) {
  TextStyle? s(TextStyle? t, FontWeight w, {double? ls, double? h}) =>
      t?.copyWith(
        fontFamily: fontFamily,
        fontWeight: w,
        letterSpacing: ls,
        height: h,
        color: scheme.onSurface,
      );

  return base.copyWith(
    displayLarge: s(base.displayLarge, FontWeight.w800, ls: -1.5),
    displayMedium: s(base.displayMedium, FontWeight.w800, ls: -1.2),
    displaySmall: s(base.displaySmall, FontWeight.w800, ls: -1.0),
    headlineLarge: s(base.headlineLarge, FontWeight.w800, ls: -0.8),
    headlineMedium: s(base.headlineMedium, FontWeight.w800, ls: -0.6),
    headlineSmall: s(base.headlineSmall, FontWeight.w700, ls: -0.4),
    titleLarge: s(base.titleLarge, FontWeight.w700, ls: -0.3),
    titleMedium: s(base.titleMedium, FontWeight.w700, ls: -0.1),
    titleSmall: s(base.titleSmall, FontWeight.w700),
    bodyLarge: s(base.bodyLarge, FontWeight.w500, h: 1.45),
    bodyMedium: s(base.bodyMedium, FontWeight.w500, h: 1.45),
    bodySmall: s(
      base.bodySmall,
      FontWeight.w500,
      h: 1.4,
    )?.copyWith(color: scheme.onSurfaceVariant),
    labelLarge: s(base.labelLarge, FontWeight.w700),
    labelMedium: s(base.labelMedium, FontWeight.w600),
    labelSmall: s(base.labelSmall, FontWeight.w600, ls: 0.2),
  );
}
