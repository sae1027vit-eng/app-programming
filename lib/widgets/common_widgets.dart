import 'package:flutter/material.dart';
import 'package:namgimeopsi/theme/app_theme.dart';

/// 배지 색 종류. 좋음(초록) / 주의(주황) / 지남·비활성(회색)
enum BadgeTone { good, warn, off }

/// 오른쪽에 붙는 작은 상태 배지. 예: D-3, 매칭 75%, 구매 완료
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.tone});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      BadgeTone.good => (AppColors.goodBg, AppColors.goodFg),
      BadgeTone.warn => (AppColors.warnBg, AppColors.warnFg),
      BadgeTone.off => (AppColors.offBg, AppColors.offFg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text(
        label,
        style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// 목록 한 줄. 재료, 레시피, 장보기 항목 모두 이 카드로 보여 준다.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;

  /// 부제목을 강조할 때만 지정한다. 없으면 테마 기본색.
  final Color? subtitleColor;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleText = subtitle;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.xs,
        ),
        leading: leading,
        title: Text(title),
        subtitle: subtitleText == null
            ? null
            : Text(subtitleText, style: TextStyle(color: subtitleColor)),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

/// 목록이 비었을 때 가운데에 보여 주는 안내.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.s),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// 화면 맨 아래에 두는 주 버튼(저장, 요리 완료, 구매 완료 등). 가로 꽉 차게.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(onPressed: onPressed, child: Text(label));
  }
}

/// 화면 안의 작은 소제목. 예: '재료', '조리 순서', '자주 버리는 재료'
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m, bottom: AppSpacing.s),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
