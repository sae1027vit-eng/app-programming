import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/report/report_stats.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:provider/provider.dart';

/// 화면 너비가 이 값 이상이면 요약 카드 3개를 한 줄에 놓는다 (태블릿·PC).
const double _wideBreakpoint = 600;

/// 낭비율이 이 값(%) 이하이면 '좋음'(초록), 넘으면 '주의'(주황) 배지.
const int _goodWastePercent = 20;

/// ⑧ 월간 리포트 화면 (담당: C)
/// 이번 달 다 먹은 개수, 버린 개수, 낭비율과 자주 버리는 카테고리 TOP 3를 보여 준다.
class ReportPage extends StatelessWidget {
  const ReportPage({super.key, this.today = DateTime.now});

  /// 오늘 날짜를 돌려주는 함수. 테스트에서 '이번 달'을 고정할 때 바꿔 넣는다.
  final DateTime Function() today;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('월간 리포트')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    // 다른 탭에서 재료를 다 먹음·버림 처리하면(notifyListeners) 이 화면도 다시 그려진다.
    final fridge = Provider.of<FridgeModel>(context);
    if (fridge.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (fridge.loadFailed) {
      return const EmptyState(
        message: '기록을 불러오지 못했어요.\n냉장고 탭을 눌렀다가 다시 와 주세요.',
        icon: Icons.error_outline,
      );
    }

    final now = today();
    final report = buildMonthlyReport(fridge.items, now);
    if (report.isEmpty) {
      return const EmptyState(
        message: '이번 달 기록이 아직 없어요.\n냉장고에서 재료를 다 먹음·버림 처리하면 여기에 모여요.',
        icon: Icons.bar_chart,
      );
    }

    return ListView(
      padding: AppSpacing.page,
      children: [
        Text(
          '${now.year}년 ${now.month}월 기록',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.s),
        _Summary(report: report),
        const SectionTitle('자주 버리는 카테고리 TOP 3'),
        _DiscardChart(top: report.topDiscarded),
      ],
    );
  }
}

/// 다 먹음 / 버림 / 낭비율 요약 카드.
/// MediaQuery로 화면 너비를 보고, 넓으면 3개를 한 줄에, 좁으면 2개 + 1개로 놓는다.
class _Summary extends StatelessWidget {
  const _Summary({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final eatenCard = _StatCard(label: '다 먹음', value: '${report.eaten}개');
    final discardedCard = _StatCard(label: '버림', value: '${report.discarded}개');
    final good = report.wastePercent <= _goodWastePercent;
    final rateCard = _StatCard(
      label: '낭비율',
      value: '${report.wastePercent}%',
      badge: StatusBadge(
        label: good ? '잘하고 있어요' : '낭비 주의',
        tone: good ? BadgeTone.good : BadgeTone.warn,
      ),
    );

    final width = MediaQuery.of(context).size.width;
    if (width >= _wideBreakpoint) {
      return Row(
        children: [
          Expanded(child: eatenCard),
          const SizedBox(width: AppSpacing.s),
          Expanded(child: discardedCard),
          const SizedBox(width: AppSpacing.s),
          Expanded(child: rateCard),
        ],
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: eatenCard),
            const SizedBox(width: AppSpacing.s),
            Expanded(child: discardedCard),
          ],
        ),
        rateCard,
      ],
    );
  }
}

/// 이름과 큰 숫자 하나를 보여 주는 카드. 배지를 주면 오른쪽에 붙고, 안 주면 빈 칸이다.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    this.badge = const SizedBox.shrink(),
  });

  final String label;
  final String value;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: AppSpacing.page,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(value, style: textTheme.titleLarge),
                ],
              ),
            ),
            badge,
          ],
        ),
      ),
    );
  }
}

/// 카테고리 TOP 3 막대그래프. 차트 패키지 없이 Row와 Container 너비로 직접 그린다.
class _DiscardChart extends StatelessWidget {
  const _DiscardChart({required this.top});

  final List<MapEntry<IngredientCategory, int>> top;

  /// 왼쪽 '1. 채소' 글자 칸, 오른쪽 '5개' 글자 칸 너비
  static const double _labelWidth = 72;
  static const double _countWidth = 48;
  static const double _barHeight = 20;

  @override
  Widget build(BuildContext context) {
    if (top.isEmpty) {
      return Card(
        child: Padding(
          padding: AppSpacing.page,
          child: Text(
            '이번 달 버린 재료가 없어요. 잘하고 있어요!',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    // 막대가 쓸 수 있는 최대 너비 = 화면 너비 - 화면 여백 - 카드 안 여백 - 글자 칸 - 사이 간격
    final screenWidth = MediaQuery.of(context).size.width;
    final maxBarWidth =
        screenWidth -
        AppSpacing.m * 2 - // 화면 좌우 여백 (AppSpacing.page)
        AppSpacing.m * 2 - // 카드 안 좌우 여백
        _labelWidth -
        _countWidth -
        AppSpacing.s * 2; // 글자와 막대 사이 간격 2곳
    final barArea = maxBarWidth < 0 ? 0.0 : maxBarWidth;

    // 1등 개수를 막대 최대 길이로 삼고, 나머지는 비율만큼 줄인다.
    final maxCount = top.first.value;

    return Card(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          children: [
            for (var i = 0; i < top.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: _BarRow(
                  rank: i + 1,
                  category: top[i].key,
                  count: top[i].value,
                  barWidth: barArea * top[i].value / maxCount,
                  barArea: barArea,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 막대 한 줄: [1. 채소] [■■■■■■      ] [5개]
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.rank,
    required this.category,
    required this.count,
    required this.barWidth,
    required this.barArea,
  });

  final int rank;
  final IngredientCategory category;
  final int count;
  final double barWidth;
  final double barArea;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: _DiscardChart._labelWidth,
          child: Text(
            '$rank. ${category.label}',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        // 회색 바탕(전체 길이) 위에 파란 막대(비율 길이)를 겹쳐 그린다.
        Container(
          width: barArea,
          height: _DiscardChart._barHeight,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppRadius.badge),
          ),
          child: Container(
            key: Key('bar_${category.name}'),
            width: barWidth,
            decoration: BoxDecoration(
              color: AppColors.featureC,
              borderRadius: BorderRadius.circular(AppRadius.badge),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        SizedBox(
          width: _DiscardChart._countWidth,
          child: Text('$count개', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
