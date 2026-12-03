import 'package:chengpian/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const wenKai = 'WenKai';

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: AppColors.ink,
      onPrimary: AppColors.paper,
      secondary: AppColors.moss,
      onSecondary: AppColors.paper,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.paperSunken,
      outline: AppColors.hairline,
      error: AppColors.clay,
      onError: AppColors.paper,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.paper,
      canvasColor: AppColors.paper,
      splashFactory: InkRipple.splashFactory,
      splashColor: AppColors.ink.withValues(alpha: 0.05),
      highlightColor: AppColors.ink.withValues(alpha: 0.03),
      dividerColor: AppColors.hairline,
      visualDensity: VisualDensity.standard,
      fontFamily: null,
      textTheme: _textTheme,
      iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return AppColors.paper;
          return AppColors.paper;
        }),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return AppColors.moss;
          return AppColors.hairline;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.ink,
        inactiveTrackColor: AppColors.hairline,
        thumbColor: AppColors.ink,
        overlayColor: Color(0x1A2A2926),
        trackHeight: 2,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        hintStyle: TextStyle(color: AppColors.inkFaint, fontSize: 16, height: 1.6),
        isDense: true,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.ink,
        selectionColor: AppColors.moss.withValues(alpha: 0.18),
        selectionHandleColor: AppColors.moss,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(color: AppColors.paper, fontSize: 14, height: 1.4),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      ),
    );
  }

  static const _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: wenKai,
      fontSize: 36,
      height: 1.25,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
    ),
    headlineMedium: TextStyle(
      fontFamily: wenKai,
      fontSize: 24,
      height: 1.35,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
    ),
    titleLarge: TextStyle(
      fontFamily: wenKai,
      fontSize: 22,
      height: 1.4,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.45,
      color: AppColors.ink,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      fontFamily: wenKai,
      fontSize: 18,
      height: 1.9,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      height: 1.65,
      color: AppColors.ink,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      height: 1.5,
      color: AppColors.inkMuted,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.3,
      color: AppColors.ink,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      height: 1.3,
      color: AppColors.inkMuted,
      fontWeight: FontWeight.w400,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      height: 1.3,
      color: AppColors.inkFaint,
      fontWeight: FontWeight.w400,
    ),
  );
}
