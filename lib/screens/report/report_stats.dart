// 월간 리포트 계산: 다 먹음·버림 개수, 낭비율, 카테고리 TOP 3

import 'package:namgimeopsi/models/ingredient.dart';

class MonthlyReport {
  const MonthlyReport({
    required this.eaten,
    required this.discarded,
    required this.topDiscarded,
  });

  final int eaten;

  final int discarded;

  final List<MapEntry<IngredientCategory, int>> topDiscarded;

  int get total => eaten + discarded;

  bool get isEmpty => total == 0;

  int get wastePercent => total == 0 ? 0 : (discarded * 100 / total).round();
}

List<Ingredient> recordsInMonth(List<Ingredient> items, DateTime today) {
  return items.where((e) {
    final finishedAt = e.finishedAt;
    return e.status != IngredientStatus.inFridge &&
        finishedAt != null &&
        finishedAt.year == today.year &&
        finishedAt.month == today.month;
  }).toList();
}

Map<IngredientCategory, int> discardedByCategory(List<Ingredient> records) {
  final counts = <IngredientCategory, int>{};
  for (final e in records) {
    if (e.status != IngredientStatus.discarded) continue;
    counts[e.category] = (counts[e.category] ?? 0) + e.quantity;
  }
  return counts;
}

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
