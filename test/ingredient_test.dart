// 재료 모델 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';

void main() {
  final today = DateTime(2026, 11, 22);

  Ingredient make({DateTime? expiry, String name = '양파'}) => Ingredient(
    id: '1',
    name: name,
    category: IngredientCategory.vegetable,
    quantity: 3,
    expiry: expiry ?? DateTime(2026, 11, 25),
  );

  group('D-day', () {
    test('유통기한까지 남은 날짜를 계산한다', () {
      expect(make(expiry: DateTime(2026, 11, 25)).dDay(today), 3);
    });

    test('시간이 달라도 날짜 기준으로 계산한다', () {
      final item = make(expiry: DateTime(2026, 11, 23, 0, 5));
      expect(item.dDay(DateTime(2026, 11, 22, 23, 50)), 1);
    });

    test('D-3 이하는 임박, 지난 재료는 만료로 분류한다', () {
      expect(
        make(expiry: DateTime(2026, 12, 2)).freshness(today),
        Freshness.fresh,
      );
      expect(
        make(expiry: DateTime(2026, 11, 25)).freshness(today),
        Freshness.soon,
      );
      expect(
        make(expiry: DateTime(2026, 11, 22)).freshness(today),
        Freshness.soon,
      );
      expect(
        make(expiry: DateTime(2026, 11, 21)).freshness(today),
        Freshness.expired,
      );
    });

    test('D-day 표시 문구', () {
      expect(make(expiry: DateTime(2026, 11, 25)).dDayLabel(today), 'D-3');
      expect(make(expiry: DateTime(2026, 11, 22)).dDayLabel(today), 'D-Day');
      expect(make(expiry: DateTime(2026, 11, 20)).dDayLabel(today), '만료');
    });
  });

  test('copyWith는 원본을 바꾸지 않고 새 객체를 만든다', () {
    final original = make();
    final changed = original.copyWith(quantity: 1);
    expect(original.quantity, 3);
    expect(changed.quantity, 1);
    expect(changed.name, original.name);
  });

  test('JSON으로 저장했다가 그대로 복원된다', () {
    final original = make().copyWith(status: IngredientStatus.eaten);
    final restored = Ingredient.fromJson(original.toJson());
    expect(restored, original);
  });

  test('먹거나 버린 날짜도 JSON으로 복원된다', () {
    final original = make().copyWith(
      status: IngredientStatus.discarded,
      finishedAt: today,
    );
    final restored = Ingredient.fromJson(original.toJson());
    expect(restored.finishedAt, today);
    expect(restored, original);
  });

  test('날짜 없이 저장된 예전 기록도 읽는다', () {
    final json = make().toJson()..remove('finishedAt');
    expect(Ingredient.fromJson(json).finishedAt, isNull);
  });

  test('남은 날짜가 적은 순으로 정렬된다', () {
    final list = [
      make(name: '계란', expiry: DateTime(2026, 12, 4)),
      make(name: '양파', expiry: DateTime(2026, 11, 23)),
      make(name: '우유', expiry: DateTime(2026, 11, 25)),
    ];
    final sorted = sortByExpiry(list);
    expect(sorted.map((e) => e.name), ['양파', '우유', '계란']);
    expect(list.first.name, '계란', reason: '원본 목록은 그대로 둔다');
  });
}
