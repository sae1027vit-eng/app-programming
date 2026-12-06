import 'package:namgimeopsi/models/ingredient.dart';

/// ⑧ 월간 리포트의 계산 담당 (담당: C)
///
/// 화면(위젯) 없이 숫자만 계산한다. 그래서 테스트에서 바로 확인할 수 있다.
/// 개수는 기록 줄 수가 아니라 `quantity`를 더한 값이다.
/// (레시피 기능이 '양파 3개 중 1개 사용'처럼 쓴 만큼만 기록을 따로 만들기 때문)
class MonthlyReport {
  const MonthlyReport({
    required this.eaten,
    required this.discarded,
    required this.topDiscarded,
  });

  /// 이번 달 다 먹은 재료 개수
  final int eaten;

  /// 이번 달 버린 재료 개수
  final int discarded;

  /// 많이 버린 카테고리 순서 (최대 3개). 예: [(채소, 5), (육류, 2)]
  final List<MapEntry<IngredientCategory, int>> topDiscarded;

  int get total => eaten + discarded;

  /// 이번 달 기록이 하나도 없으면 true
  bool get isEmpty => total == 0;

  /// 낭비율(%) = 버림 ÷ (다 먹음 + 버림) × 100, 반올림.
  /// 기록이 없으면 0으로 나누지 않도록 0을 돌려준다.
  int get wastePercent => total == 0 ? 0 : (discarded * 100 / total).round();
}

/// [today]와 같은 연·월에 다 먹었거나 버린 기록만 고른다.
/// 냉장고에 있는 재료와, 날짜(finishedAt)가 없는 예전 기록은 뺀다.
List<Ingredient> recordsInMonth(List<Ingredient> items, DateTime today) {
  return items.where((e) {
    final finishedAt = e.finishedAt;
    return e.status != IngredientStatus.inFridge &&
        finishedAt != null &&
        finishedAt.year == today.year &&
        finishedAt.month == today.month;
  }).toList();
}

/// 버린 기록을 카테고리별로 더한다. 예: {채소: 5, 육류: 2}
Map<IngredientCategory, int> discardedByCategory(List<Ingredient> records) {
  final counts = <IngredientCategory, int>{};
  for (final e in records) {
    if (e.status != IngredientStatus.discarded) continue;
    counts[e.category] = (counts[e.category] ?? 0) + e.quantity;
  }
  return counts;
}

/// 개수가 많은 순서로 [limit]개까지 고른다.
/// 개수가 같으면 카테고리 순서(채소 → 육류 → 유제품 → 기타)로 정해서 매번 같은 결과가 나온다.
List<MapEntry<IngredientCategory, int>> topCategories(
  Map<IngredientCategory, int> counts, {
  int limit = 3,
}) {
  final entries = counts.entries.where((e) => e.value > 0).toList();
  entries.sort((a, b) {
    final byCount = b.value.compareTo(a.value);
    if (byCount != 0) return byCount;
    return a.key.index.compareTo(b.key.index);
  });
  return entries.take(limit).toList();
}

/// 전체 재료 목록에서 이번 달 리포트를 만든다.
MonthlyReport buildMonthlyReport(List<Ingredient> items, DateTime today) {
  final records = recordsInMonth(items, today);
  var eaten = 0;
  var discarded = 0;
  for (final e in records) {
    if (e.status == IngredientStatus.eaten) eaten += e.quantity;
    if (e.status == IngredientStatus.discarded) discarded += e.quantity;
  }
  return MonthlyReport(
    eaten: eaten,
    discarded: discarded,
    topDiscarded: topCategories(discardedByCategory(records)),
  );
}
