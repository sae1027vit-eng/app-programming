import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/report/report_stats.dart';

final today = DateTime(2026, 12, 6);

/// 테스트용 기록 하나를 만든다.
Ingredient record(
  String id,
  IngredientCategory category,
  IngredientStatus status, {
  int quantity = 1,
  DateTime? finishedAt,
}) => Ingredient(
  id: id,
  name: id,
  category: category,
  quantity: quantity,
  expiry: DateTime(2026, 12, 1),
  status: status,
  finishedAt: finishedAt,
);

void main() {
  const veg = IngredientCategory.vegetable;
  const meat = IngredientCategory.meat;
  const dairy = IngredientCategory.dairy;
  const etc = IngredientCategory.etc;
  const eaten = IngredientStatus.eaten;
  const discarded = IngredientStatus.discarded;
  final thisMonth = DateTime(2026, 12, 3);

  group('recordsInMonth', () {
    test('이번 달에 다 먹음·버림 처리한 기록만 고른다', () {
      final items = [
        record('이번달 먹음', veg, eaten, finishedAt: thisMonth),
        record('이번달 버림', veg, discarded, finishedAt: DateTime(2026, 12, 31)),
        record('지난달', veg, discarded, finishedAt: DateTime(2026, 11, 30)),
        record('작년 같은 달', veg, discarded, finishedAt: DateTime(2025, 12, 5)),
        record('냉장고에 있음', veg, IngredientStatus.inFridge),
        record('날짜 없는 예전 기록', veg, discarded),
      ];

      final names = recordsInMonth(items, today).map((e) => e.name);

      expect(names, ['이번달 먹음', '이번달 버림']);
    });
  });

  group('discardedByCategory', () {
    test('버린 기록의 수량을 카테고리별로 더하고, 먹은 기록은 세지 않는다', () {
      final records = [
        record('a', veg, discarded, quantity: 2),
        record('b', veg, discarded, quantity: 3),
        record('c', meat, discarded),
        record('d', dairy, eaten, quantity: 5),
      ];

      expect(discardedByCategory(records), {veg: 5, meat: 1});
    });
  });

  group('topCategories', () {
    test('많은 순서로 최대 3개만 고른다', () {
      final top = topCategories({veg: 1, meat: 4, dairy: 2, etc: 3});

      expect(top.map((e) => e.key), [meat, etc, dairy]);
      expect(top.map((e) => e.value), [4, 3, 2]);
    });

    test('개수가 같으면 카테고리 순서(채소→육류→유제품→기타)로 정한다', () {
      final top = topCategories({etc: 2, dairy: 2, veg: 2});

      expect(top.map((e) => e.key), [veg, dairy, etc]);
    });

    test('버린 기록이 없으면 빈 목록', () {
      expect(topCategories({}), isEmpty);
    });
  });

  group('buildMonthlyReport', () {
    test('다 먹음·버림 개수는 수량을 더하고 낭비율을 계산한다', () {
      final items = [
        record('계란', etc, eaten, quantity: 6, finishedAt: thisMonth),
        record('양파', veg, discarded, quantity: 2, finishedAt: thisMonth),
        record('지난달 우유', dairy, discarded, finishedAt: DateTime(2026, 11, 2)),
      ];

      final report = buildMonthlyReport(items, today);

      expect(report.eaten, 6);
      expect(report.discarded, 2);
      expect(report.wastePercent, 25); // 2 ÷ 8 × 100
      expect(report.topDiscarded.single.key, veg);
    });

    test('낭비율은 반올림한다', () {
      final items = [
        record('a', veg, eaten, quantity: 2, finishedAt: thisMonth),
        record('b', veg, discarded, finishedAt: thisMonth),
      ];

      expect(buildMonthlyReport(items, today).wastePercent, 33); // 33.3…
    });

    test('기록이 없으면 비어 있고 낭비율은 0 (0으로 나누지 않는다)', () {
      final report = buildMonthlyReport(const [], today);

      expect(report.isEmpty, isTrue);
      expect(report.wastePercent, 0);
      expect(report.topDiscarded, isEmpty);
    });
  });
}
