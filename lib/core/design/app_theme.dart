import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_page_transitions.dart';
import 'tokens.dart';

/// Builds the two `ThemeData`s from the token set.
///
/// Every Material default that could leak through — scheme colours,
/// elevation, splash, page transitions, text styles — is overridden here.
/// Widgets then read tokens off `context` rather than off `ColorScheme`;
/// the scheme exists only so the Material widgets we still use (dialogs,
/// `TextField`, `Scaffold`) inherit the right colours instead of purple.
abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, AppElevation.light);
  static ThemeData get dark => _build(AppColors.dark, AppElevation.dark);

  /// System bars tinted to match the surface behind them. Called from the
  /// root widget on every theme change, because the Android status bar is
  /// outside the Flutter tree and will not follow a `ThemeData` lerp.
  static SystemUiOverlayStyle overlayStyleFor(AppColors colors) {
    final iconsLight = colors.isDark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconsLight ? Brightness.light : Brightness.dark,
      statusBarBrightness: iconsLight ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: colors.background,
      systemNavigationBarIconBrightness:
          iconsLight ? Brightness.light : Brightness.dark,
    );
  }

  static ThemeData _build(AppColors colors, AppElevation elevation) {
    final type = AppTypography.forColors(
      primaryText: colors.textPrimary,
      secondaryText: colors.textSecondary,
    );
    const space = AppSpacing.standard;
    const shape = AppShape.standard;
    const motion = AppMotion.standardSet;

    final scheme = ColorScheme(
      brightness: colors.brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryMuted,
      onPrimaryContainer: colors.primary,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      secondaryContainer: colors.muted(colors.accent),
      onSecondaryContainer: colors.accentText,
      tertiary: colors.water,
      onTertiary: colors.onAccent,
      error: colors.error,
      onError: colors.onAccent,
      errorContainer: colors.muted(colors.error),
      onErrorContainer: colors.errorText,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.background,
      surfaceContainerLow: colors.surfaceAlt,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surfaceElevated,
      surfaceContainerHighest: colors.surfaceElevated,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.border,
      outlineVariant: colors.border,
      shadow: colors.shadow,
      scrim: colors.shadow,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      textTheme: type.toTextTheme(),
      primaryTextTheme: type.toTextTheme(),
      iconTheme: IconThemeData(color: colors.textSecondary, size: shape.iconMedium),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[
        colors,
        space,
        shape,
        elevation,
        type,
        motion,
      ],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.macOS: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.windows: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.linux: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.fuchsia: SharedAxisPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: space.lg,
        titleTextStyle: type.headline,
        iconTheme: IconThemeData(color: colors.textPrimary, size: shape.iconMedium),
        systemOverlayStyle: overlayStyleFor(colors),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: shape.hairline,
        space: 0,
      ),
      // Material's own `Card` is not used by any screen — `AppCard` is —
      // but a package or a dialog may still reach for it.
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: colors.shadow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: shape.radiusCard),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: shape.radiusSheet),
        titleTextStyle: type.title,
        contentTextStyle: type.body.copyWith(color: colors.textSecondary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: colors.surfaceElevated,
        elevation: 0,
        modalElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: shape.radiusSheetTop),
        dragHandleColor: colors.textTertiary,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceElevated,
        contentTextStyle: type.body,
        actionTextColor: colors.primary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: shape.radiusSmall,
          side: BorderSide(color: colors.border, width: shape.hairline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceAlt,
        hintStyle: type.body.copyWith(color: colors.textTertiary),
        labelStyle: type.label,
        floatingLabelStyle: type.label.copyWith(color: colors.primary),
        errorStyle: type.caption.copyWith(color: colors.error),
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        contentPadding: EdgeInsets.symmetric(
          horizontal: space.lg,
          vertical: space.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.border, width: shape.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.border, width: shape.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.primary, width: shape.hairline * 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.error, width: shape.hairline),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.error, width: shape.hairline * 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: shape.radiusSmall,
          borderSide: BorderSide(color: colors.border, width: shape.hairline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.primary,
          textStyle: type.button,
          minimumSize: Size(shape.minTapTarget, shape.minTapTarget),
          shape: RoundedRectangleBorder(borderRadius: shape.radiusSmall),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primaryMuted,
        selectionHandleColor: colors.primary,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.primary,
        inactiveTrackColor: colors.track(colors.primary),
        thumbColor: colors.primary,
        overlayColor: colors.primaryMuted,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : colors.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : colors.border,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: shape.radiusSmall,
          border: Border.all(color: colors.border, width: shape.hairline),
        ),
        textStyle: type.caption.copyWith(color: colors.textPrimary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.primary,
        linearTrackColor: colors.surfaceAlt,
        circularTrackColor: colors.surfaceAlt,
      ),
    );
  }
}
