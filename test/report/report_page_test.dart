import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/report/report_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final today = DateTime(2026, 12, 6);
final thisMonth = DateTime(2026, 12, 2);

Ingredient record(
  String id,
  IngredientCategory category,
  IngredientStatus status, {
  int quantity = 1,
}) => Ingredient(
  id: id,
  name: id,
  category: category,
  quantity: quantity,
  expiry: DateTime(2026, 12, 1),
  status: status,
  finishedAt: thisMonth,
);

void saveRecords(List<Ingredient> items) {
  SharedPreferences.setMockInitialValues({
    'ingredients': jsonEncode(items.map((e) => e.toJson()).toList()),
  });
}

/// 화면 크기를 [size]로 맞추고 리포트 화면을 연다.
Future<void> openReport(
  WidgetTester tester,
  List<Ingredient> items, {
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  saveRecords(items);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => FridgeModel()..load(),
      child: MaterialApp(
        theme: buildAppTheme(), // 실제 앱과 같은 카드 여백으로 확인한다
        home: ReportPage(today: () => today),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double barWidth(WidgetTester tester, IngredientCategory c) =>
    tester.getSize(find.byKey(Key('bar_${c.name}'))).width;

void main() {
  final sample = [
    record('계란', IngredientCategory.etc, IngredientStatus.eaten, quantity: 6),
    record('양파', IngredientCategory.vegetable, IngredientStatus.discarded),
    record('당근', IngredientCategory.vegetable, IngredientStatus.discarded),
    record('우유', IngredientCategory.dairy, IngredientStatus.discarded),
    record('냉장고 두부', IngredientCategory.etc, IngredientStatus.inFridge),
  ];

  testWidgets('기록이 없으면 EmptyState를 보여 준다', (tester) async {
    await openReport(tester, [
      record('냉장고 두부', IngredientCategory.etc, IngredientStatus.inFridge),
    ]);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.textContaining('이번 달 기록이 아직 없어요'), findsOneWidget);
  });

  testWidgets('다 먹음·버림 개수와 낭비율을 보여 준다', (tester) async {
    await openReport(tester, sample);

    expect(find.text('2026년 12월 기록'), findsOneWidget);
    expect(find.text('6개'), findsOneWidget); // 다 먹음
    expect(find.text('3개'), findsOneWidget); // 버림
    expect(find.text('33%'), findsOneWidget); // 3 ÷ 9
    expect(find.text('낭비 주의'), findsOneWidget);
  });

  testWidgets('TOP 3 막대는 많이 버린 순서이고 개수에 비례해 길다', (tester) async {
    await openReport(tester, sample);

    expect(find.text('1. 채소'), findsOneWidget);
    expect(find.text('2. 유제품'), findsOneWidget);
    final veg = barWidth(tester, IngredientCategory.vegetable);
    final dairy = barWidth(tester, IngredientCategory.dairy);
    expect(dairy, closeTo(veg / 2, 0.01)); // 1개 vs 2개
  });

  testWidgets('버린 재료가 없으면 그래프 대신 칭찬 문구', (tester) async {
    await openReport(tester, [
      record('계란', IngredientCategory.etc, IngredientStatus.eaten),
    ]);

    expect(find.textContaining('버린 재료가 없어요'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('잘하고 있어요'), findsOneWidget);
  });

  testWidgets('화면이 넓을수록 막대도 길어지고, 좁은 화면에서도 넘치지 않는다', (tester) async {
    await openReport(tester, sample, size: const Size(320, 640));
    final narrow = barWidth(tester, IngredientCategory.vegetable);
    expect(tester.takeException(), isNull);

    await openReport(tester, sample, size: const Size(900, 700));
    final wide = barWidth(tester, IngredientCategory.vegetable);
    expect(tester.takeException(), isNull);

    expect(wide, greaterThan(narrow));
  });

  testWidgets('하단 탭에서 리포트 화면으로 이동', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pumpAndSettle();

    expect(find.byType(ReportPage), findsOneWidget);
  });
}
