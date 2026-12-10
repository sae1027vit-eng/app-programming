// 레시피 상세 화면 저장 실패 처리 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/screens/recipe/recipe_detail_page.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:provider/provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('요리 완료 저장에 실패하면 오류 안내 후 다시 시도할 수 있다', (tester) async {
    final egg = Ingredient(
      id: 'egg-1',
      name: '계란',
      category: IngredientCategory.etc,
      quantity: 2,
      expiry: DateTime.now().add(const Duration(days: 10)),
    );
    final fridge = FridgeModel(_FailingIngredientStore([egg]));
    addTearDown(fridge.dispose);
    await fridge.load();

    const recipe = Recipe(
      id: 'egg-dish',
      name: '계란 요리',
      ingredients: [RecipeIngredient(name: '계란')],
      steps: ['익힌다.'],
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<FridgeModel>.value(
        value: fridge,
        child: MaterialApp(home: RecipeDetailPage(recipe: recipe)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('요리 완료'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('완료'));
    await tester.pumpAndSettle();

    expect(find.text('저장에 실패했어요. 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('요리 완료'), findsOneWidget);
    expect(fridge.items.single.quantity, 2);
    expect(fridge.items.single.status, IngredientStatus.inFridge);
  });
}

class _FailingIngredientStore extends IngredientStore {
  _FailingIngredientStore(this.items);

  final List<Ingredient> items;

  @override
  Future<List<Ingredient>> load() async => items;

  @override
  Future<void> save(List<Ingredient> items) async {
    throw Exception('테스트용 저장 실패');
  }
}
