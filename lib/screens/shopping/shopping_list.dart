import 'package:flutter/material.dart';

import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/ingredient_form_page.dart';
import 'package:namgimeopsi/screens/shopping/bulk_entry_page.dart';
import 'package:namgimeopsi/screens/shopping/shopping_store.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// 7. 장보기 목록
///
/// - 자재 추가 / 체크 / 삭제
/// - 냉장고에 이미 있는 자재를 추가하면 확인 경고
/// - 체크한 자재를 '구매하기 → 냉장고'로 냉장고에 옮김
class ShoppingListPage extends StatefulWidget {
  const ShoppingListPage({super.key, this.store});

  /// 테스트용 주입. 기본값은 [ShoppingStore].
  final ShoppingStore? store;

  @override
  State<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends State<ShoppingListPage> {
  static const _dialogButton = Size(0, 48);

  late final ShoppingStore _store = widget.store ?? ShoppingStore();
  final _controller = TextEditingController();
  final _focus = FocusNode();

  List<ShoppingItem> _items = [];
  // 🔵 [Provider ①/⑤] 냉장고 이름을 따로 들고 있지 않고 FridgeModel에서 읽기
  //    예시: fridge_list_page.dart의 _buildList
  Set<String> _fridge = {};
  bool _loading = true;

  int get _checkedCount => _items.where((e) => e.checked).length;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  // 🔵 [Provider ②/⑤] 여기서는 장보기 목록만 읽기 (냉장고는 모델이 읽어 둠)
  Future<void> _reload() async {
    final items = await _store.load();
    final fridge = await _store.fridgeNames();
    if (!mounted) return;
    setState(() {
      _items = items;
      _fridge = fridge;
      _loading = false;
    });
  }

  Future<void> _persist() => _store.save(_items);

  bool _inFridge(String name) =>
      _fridge.contains(ShoppingStore.normalize(name));

  Future<void> _add() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final key = ShoppingStore.normalize(name);

    if (_items.any((e) => ShoppingStore.normalize(e.name) == key)) {
      _showSnack('\'$name\'은(는) 이미 장보기 목록에 있어요.');
      return;
    }

    // 냉장고 목록은 다른 탭에서 바뀔 수 있으니 추가 직전에 다시 읽는다.
    // 🔵 [Provider ③/⑤] 중복 경고도 모델의 재료로 판단 (버튼 안에서는 listen: false)
    _fridge = await _store.fridgeNames();
    if (!mounted) return;
    if (_fridge.contains(key)) {
      final ok = await _confirmFridgeDuplicate(name);
      if (ok != true || !mounted) return;
    }

    setState(() {
      _items.insert(0, ShoppingItem(name: name));
      _controller.clear();
    });
    _focus.requestFocus();
    await _persist();
  }

  Future<bool?> _confirmFridgeDuplicate(String name) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        title: const Text('냉장고에 이미 있어요'),
        content: Text('\'$name\'은(는) 냉장고에 이미 있어요.\n그래도 장보기 목록에 추가할까요?'),
        actions: [_buildDialogButtons(context, no: '취소', yes: '그래도 추가')],
      ),
    );
  }

  /// 확인 창의 두 버튼을 반씩 나눠 나란히 놓는다.
  /// 테마의 버튼은 가로를 꽉 채우므로 최소 너비를 풀어 준다.
  Widget _buildDialogButtons(
    BuildContext context, {
    required String no,
    required String yes,
  }) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: _dialogButton),
            onPressed: () => Navigator.pop(context, false),
            child: Text(no),
          ),
        ),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: _dialogButton),
            onPressed: () => Navigator.pop(context, true),
            child: Text(yes),
          ),
        ),
      ],
    );
  }

  Future<void> _toggle(ShoppingItem item, bool? value) async {
    setState(() => item.checked = value ?? false);
    await _persist();
  }

  /// '예'를 누르면 true. '아니요'나 바깥을 누르면 삭제하지 않는다.
  Future<bool> _confirmDelete(String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('삭제할까요?'),
        content: Text(message),
        actions: [_buildDialogButtons(context, no: '아니요', yes: '예')],
      ),
    );
    return ok ?? false;
  }

  Future<bool> _confirmDeleteItem(ShoppingItem item) =>
      _confirmDelete('\'${item.name}\'을(를) 장보기 목록에서 삭제해요.');

  Future<void> _askAndDelete(ShoppingItem item) async {
    final ok = await _confirmDeleteItem(item);
    if (!ok || !mounted) return;
    await _delete(item);
  }

  Future<void> _delete(ShoppingItem item) async {
    setState(() => _items.remove(item));
    _showSnack('\'${item.name}\' 삭제했어요.');
    await _persist();
  }

  Future<void> _deleteChecked() async {
    final targets = _items.where((e) => e.checked).toList();
    if (targets.isEmpty) return;
    final ok = await _confirmDelete('선택한 ${targets.length}개를 장보기 목록에서 삭제해요.');
    if (!ok || !mounted) return;
    setState(() => _items.removeWhere(targets.contains));
    _showSnack('${targets.length}개를 삭제했어요.');
    await _persist();
  }

  /// 모두 체크되어 있으면 전부 풀고, 아니면 전부 체크한다.
  Future<void> _toggleAll() async {
    final checkAll = _checkedCount != _items.length;
    setState(() {
      for (final item in _items) {
        item.checked = checkAll;
      }
    });
    await _persist();
  }

  /// 체크한 재료의 카테고리·수량·유통기한을 입력받아 냉장고로 옮긴다.
  /// 1개면 A의 재료 등록 화면, 2개 이상이면 일괄 입력 화면을 연다.
  /// 뒤로 가기로 취소하면 장보기 목록에 그대로 남는다.
  Future<void> _purchase() async {
    final bought = _items.where((e) => e.checked).toList();
    if (bought.isEmpty) return;

    final saved = await _enterDetails(bought);
    if (saved == null || saved.isEmpty || !mounted) return;

    // 🔵 [Provider ④/⑤] 모델의 upsertAll로 저장하고 try/catch로 실패 알리기
    //    실패하면 장보기 목록에서 지우지 않기
    await _store.addIngredients(saved);
    final fridge = await _store.fridgeNames();
    if (!mounted) return;
    setState(() {
      _items.removeWhere(bought.contains);
      _fridge = fridge;
    });
    await _persist();
    _showSnack('${saved.length}개를 냉장고에 넣었어요.');
  }

  /// 입력을 마친 재료 목록. 취소하면 null.
  Future<List<Ingredient>?> _enterDetails(List<ShoppingItem> bought) async {
    if (bought.length > 1) {
      return Navigator.push<List<Ingredient>>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              BulkEntryPage(names: bought.map((e) => e.name).toList()),
        ),
      );
    }
    final result = await Navigator.push<Ingredient>(
      context,
      MaterialPageRoute(
        builder: (_) => IngredientFormPage(initialName: bought.single.name),
      ),
    );
    return result == null ? null : [result];
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('장보기')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.s,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('shopping_input'),
                    controller: _controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    decoration: const InputDecoration(
                      hintText: '살 재료를 입력하세요',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('shopping_add'),
                  tooltip: '추가',
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          if (_items.isNotEmpty) _buildSelectionBar(),
          Expanded(child: _buildList(scheme)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            key: const Key('shopping_purchase'),
            onPressed: _checkedCount == 0 ? null : _purchase,
            icon: const Icon(Icons.kitchen_outlined),
            label: Text(
              _checkedCount == 0 ? '구매하기 → 냉장고' : '구매하기 → 냉장고 ($_checkedCount)',
            ),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ),
    );
  }

  /// 목록 위의 '전체 선택'과 '선택 삭제' 줄.
  Widget _buildSelectionBar() {
    final checked = _checkedCount;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      child: Row(
        children: [
          Checkbox(
            key: const Key('shopping_select_all'),
            tristate: true,
            value: checked == 0
                ? false
                : (checked == _items.length ? true : null),
            onChanged: (_) => _toggleAll(),
          ),
          Expanded(
            child: Text(
              '전체 선택 ($checked/${_items.length})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton.icon(
            key: const Key('shopping_delete_selected'),
            onPressed: checked == 0 ? null : _deleteChecked,
            icon: const Icon(Icons.delete_outline),
            label: const Text('선택 삭제'),
          ),
        ],
      ),
    );
  }

  Widget _buildList(ColorScheme scheme) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return const EmptyState(
        message: '장보기 목록이 비어 있어요',
        icon: Icons.shopping_cart_outlined,
      );
    }
    return ListView.builder(
      padding: AppSpacing.page,
      itemCount: _items.length,
      itemBuilder: (context, i) {
        final item = _items[i];
        // 🔵 [Provider ⑤/⑤] build에서 모델을 읽으면 빨간 문구가 자동 갱신됨
        final inFridge = _inFridge(item.name);
        return Dismissible(
          key: ObjectKey(item),
          direction: DismissDirection.endToStart,
          background: Container(
            color: scheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: AppSpacing.l),
            child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
          ),
          confirmDismiss: (_) => _confirmDeleteItem(item),
          onDismissed: (_) => _delete(item),
          child: ItemCard(
            leading: Checkbox(
              value: item.checked,
              onChanged: (v) => _toggle(item, v),
            ),
            title: item.name,
            subtitle: inFridge ? '냉장고에 이미 있음' : null,
            subtitleColor: scheme.error,
            trailing: IconButton(
              tooltip: '삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _askAndDelete(item),
            ),
            onTap: () => _toggle(item, !item.checked),
          ),
        );
      },
    );
  }
}
