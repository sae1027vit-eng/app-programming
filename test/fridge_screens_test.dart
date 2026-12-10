// 냉장고 목록·재료 등록 화면 테스트

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/fridge_list_page.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final today = DateTime(2026, 11, 22);

Ingredient item(String id, String name, IngredientCategory c, DateTime e) =>
    Ingredient(id: id, name: name, category: c, quantity: 1, expiry: e);

Future<void> openFridge(WidgetTester tester, List<Ingredient> items) async {
  SharedPreferences.setMockInitialValues({
    'ingredients': jsonEncode(items.map((e) => e.toJson()).toList()),
  });
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => FridgeModel()..load(),
      child: MaterialApp(home: FridgeListPage(today: () => today)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final sample = [
    item('1', '계란', IngredientCategory.etc, DateTime(2026, 12, 4)),
    item('2', '양파', IngredientCategory.vegetable, DateTime(2026, 11, 23)),
    item('3', '우유', IngredientCategory.dairy, DateTime(2026, 11, 25)),
    item('4', '두부', IngredientCategory.etc, DateTime(2026, 11, 20)),
  ];

  testWidgets('유통기한이 가까운 순으로 보이고 D-day가 표시된다', (tester) async {
    await openFridge(tester, sample);

    final names = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .map((t) => (t.title! as Text).data)
        .toList();
    expect(names, ['두부', '양파', '우유', '계란']);
    expect(find.text('만료'), findsOneWidget);
    expect(find.text('D-1'), findsOneWidget);
    expect(find.text('D-3'), findsOneWidget);
    expect(find.text('D-12'), findsOneWidget);
  });

  testWidgets('카테고리 필터를 누르면 해당 재료만 보인다', (tester) async {
    await openFridge(tester, sample);

    await tester.tap(find.widgetWithText(ChoiceChip, '유제품'));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('우유'), findsOneWidget);
  });

  testWidgets('냉장고가 비어 있으면 안내 문구를 보여 준다', (tester) async {
    await openFridge(tester, const []);
    expect(find.textContaining('비어 있어요'), findsOneWidget);
  });

  testWidgets('+ 버튼으로 재료를 등록하면 목록에 추가되고 저장된다', (tester) async {
    await openFridge(tester, const []);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), '대파');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('대파'), findsOneWidget);
    final saved = await const IngredientStore().load();
    expect(saved.single.name, '대파');
  });

  testWidgets('이름 없이 저장하면 오류 문구가 나온다', (tester) async {
    await openFridge(tester, const []);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('재료 이름을 입력해 주세요'), findsOneWidget);
  });

  testWidgets('재료를 눌러 다 먹음 처리하면 목록에서 사라진다', (tester) async {
    await openFridge(tester, sample);

    await tester.tap(find.text('양파'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다 먹음'));
    await tester.pumpAndSettle();

    expect(find.text('양파'), findsNothing);
    final saved = await const IngredientStore().load();
    expect(
      saved.firstWhere((e) => e.name == '양파').status,
      IngredientStatus.eaten,
      reason: '리포트(C)에서 쓰도록 기록은 남긴다',
    );
    expect(saved.firstWhere((e) => e.name == '양파').finishedAt, today);
  });
}
