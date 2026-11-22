import 'package:flutter/material.dart';

/// 남김없이 팀 공통 색상.
/// 화면에서 Color(0xFF...)를 직접 쓰지 말고 여기 있는 이름을 쓴다.
abstract final class AppColors {
  /// 메인 색 (버튼, 선택된 탭, 강조)
  static const primary = Color(0xFF2F7D5B);

  /// 제목 글자, 진한 배경
  static const dark = Color(0xFF1F3D2E);

  /// 화면 배경
  static const background = Color(0xFFF5F3EA);

  /// 카드·입력창 배경
  static const surface = Color(0xFFFFFDF7);

  /// 본문 보조 글자 (설명, 부제목)
  static const textMuted = Color(0xFF5C6A61);

  /// 테두리·구분선
  static const border = Color(0xFFDCD8C8);

  /// 기능별 대표 색 (A 냉장고 / B 레시피 / C 장보기·리포트)
  static const featureA = Color(0xFF2F7D5B);
  static const featureB = Color(0xFFC4621C);
  static const featureC = Color(0xFF3D6FA8);

  /// 상태 배지: 좋음 / 주의 / 지남·비활성
  static const goodBg = Color(0xFFDCEBDF);
  static const goodFg = Color(0xFF2F5D45);
  static const warnBg = Color(0xFFFBE0CC);
  static const warnFg = Color(0xFF8A3F0F);
  static const offBg = Color(0xFFE2E2E2);
  static const offFg = Color(0xFF555555);
}

/// 여백 크기. 이 네 가지만 쓴다.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;

  /// 화면 좌우 기본 여백
  static const page = EdgeInsets.all(m);
}

/// 모서리 둥글기
abstract final class AppRadius {
  static const card = 16.0;
  static const input = 12.0;
  static const badge = 12.0;
}

/// 앱 전체 테마. main.dart의 MaterialApp(theme: buildAppTheme())에서만 쓴다.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.background,
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.dark,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.dark,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textMuted),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
