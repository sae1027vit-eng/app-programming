// 재료 저장 후 레시피 추천 갱신 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('FridgeModel에 재료를 저장하면 레시피 추천이 갱신된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();
    expect(find.text('계란볶음밥'), findsNothing);

    await tester.tap(find.text('냉장고'));
    await tester.pumpAndSettle();
    final homeContext = tester.element(find.byType(HomePage));
    final fridge = Provider.of<FridgeModel>(homeContext, listen: false);

    await tester.runAsync(() async {
      await fridge.upsert(
        Ingredient(
          id: '1',
          name: '계란',
          category: IngredientCategory.etc,
          quantity: 1,
          expiry: DateTime.now().add(const Duration(days: 10)),
        ),
      );
    });
    await tester.pumpAndSettle();

    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();
    expect(find.text('계란볶음밥'), findsOneWidget);
  });
}
