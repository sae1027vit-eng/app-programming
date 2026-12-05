import 'package:flutter/foundation.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';

typedef IngredientListSaver = Future<void> Function(List<Ingredient> items);

/// 요리 완료 저장 상태를 레시피 상세 화면에 제공한다.
class RecipeCookingProvider extends ChangeNotifier {
  RecipeCookingProvider({
    IngredientStore store = const IngredientStore(),
    IngredientListSaver? saveIngredients,
  }) : _saveIngredients = saveIngredients ?? store.save;

  final IngredientListSaver _saveIngredients;

  bool _isSaving = false;
  String? _errorMessage;

  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  /// 실제 사용량을 반영한 전체 재료 목록을 저장한다.
  Future<bool> completeCooking({
    required List<Ingredient> allIngredients,
    required RecipeMatch match,
  }) async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = consumeRecipeIngredients(allIngredients, match);
      await _saveIngredients(updated);
      return true;
    } catch (_) {
      _errorMessage = '저장에 실패했어요. 다시 시도해 주세요.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
