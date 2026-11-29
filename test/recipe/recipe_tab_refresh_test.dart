import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('냉장고에 재료를 넣고 레시피 탭으로 돌아오면 추천이 갱신된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();
    expect(find.text('계란볶음밥'), findsNothing);

    await tester.tap(find.text('냉장고'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => const IngredientStore().save([
        Ingredient(
          id: '1',
          name: '계란',
          category: IngredientCategory.etc,
          quantity: 1,
          expiry: DateTime.now().add(const Duration(days: 10)),
        ),
      ]),
    );
    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();

    expect(find.text('계란볶음밥'), findsOneWidget);
  });
}
