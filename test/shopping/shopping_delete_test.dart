import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget shoppingApp({ThemeData? theme}) => ChangeNotifierProvider(
  create: (_) => FridgeModel()..load(),
  child: MaterialApp(theme: theme, home: const ShoppingListPage()),
);

Future<void> openWith(WidgetTester tester, Map<String, bool> items) async {
  SharedPreferences.setMockInitialValues({
    'shopping_items': jsonEncode([
      for (final entry in items.entries)
        {
          'name': entry.key,
          'checked': entry.value,
          'addedAt': '2026-11-29T10:00:00.000',
        },
    ]),
  });
  await tester.pumpWidget(shoppingApp());
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('삭제 확인 창의 아니요와 예는 같은 크기로 나란히 보인다', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'shopping_items': jsonEncode([
        {'name': '우유', 'checked': false, 'addedAt': '2026-11-29T10:00:00.000'},
      ]),
    });
    // 실제 앱과 같은 테마로 확인한다.
    await tester.pumpWidget(shoppingApp(theme: buildAppTheme()));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byTooltip('삭제'));

    final no = tester.getRect(find.widgetWithText(OutlinedButton, '아니요'));
    final yes = tester.getRect(find.widgetWithText(FilledButton, '예'));
    expect(yes.width, moreOrLessEquals(no.width, epsilon: 0.5));
    expect(yes.center.dy, moreOrLessEquals(no.center.dy, epsilon: 0.5));
    expect(no.right, lessThan(yes.left));
  });

  testWidgets('휴지통을 누르고 아니요를 고르면 남고, 예를 고르면 지워진다', (tester) async {
    await openWith(tester, {'우유': false});

    await tapAndSettle(tester, find.byTooltip('삭제'));
    await tapAndSettle(tester, find.text('아니요'));
    expect(find.text('우유'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('삭제'));
    await tapAndSettle(tester, find.text('예'));
    expect(find.text('우유'), findsNothing);
  });

  testWidgets('밀어서 지울 때도 확인하고, 아니요를 고르면 남는다', (tester) async {
    await openWith(tester, {'우유': false});

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('아니요'));
    expect(find.text('우유'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('예'));
    expect(find.text('우유'), findsNothing);
  });

  testWidgets('전체 선택을 누르면 모두 체크되고, 다시 누르면 모두 풀린다', (tester) async {
    await openWith(tester, {'우유': true, '대파': false});

    await tapAndSettle(tester, find.byKey(const Key('shopping_select_all')));
    expect(find.text('구매하기 → 냉장고 (2)'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('shopping_select_all')));
    expect(find.text('구매하기 → 냉장고'), findsOneWidget);
  });

  testWidgets('선택 삭제는 확인 후 체크한 재료만 지운다', (tester) async {
    await openWith(tester, {'우유': true, '대파': false, '계란': true});

    await tapAndSettle(
      tester,
      find.byKey(const Key('shopping_delete_selected')),
    );
    await tapAndSettle(tester, find.text('예'));

    expect(find.text('우유'), findsNothing);
    expect(find.text('계란'), findsNothing);
    expect(find.text('대파'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('shopping_items'), isNot(contains('우유')));
  });
}
