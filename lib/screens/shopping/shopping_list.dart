import 'package:flutter/material.dart';

import 'shopping_store.dart';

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
  late final ShoppingStore _store = widget.store ?? ShoppingStore();
  final _controller = TextEditingController();
  final _focus = FocusNode();

  List<ShoppingItem> _items = [];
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('그래도 추가'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggle(ShoppingItem item, bool? value) async {
    setState(() => item.checked = value ?? false);
    await _persist();
  }

  Future<void> _delete(ShoppingItem item) async {
    final index = _items.indexOf(item);
    setState(() => _items.removeAt(index));
    await _persist();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('\'${item.name}\' 삭제됨'),
          action: SnackBarAction(
            label: '되돌리기',
            onPressed: () async {
              setState(
                () => _items.insert(index.clamp(0, _items.length), item),
              );
              await _persist();
            },
          ),
        ),
      );
  }

  Future<void> _purchase() async {
    final bought = _items.where((e) => e.checked).toList();
    if (bought.isEmpty) return;
    await _store.addToFridge(bought.map((e) => e.name));
    final fridge = await _store.fridgeNames();
    setState(() {
      _items.removeWhere((e) => e.checked);
      _fridge = fridge;
    });
    await _persist();
    _showSnack('${bought.length}개를 냉장고에 넣었어요.');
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
                      hintText: '살 자재를 입력하세요',
                      border: OutlineInputBorder(),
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

  Widget _buildList(ColorScheme scheme) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return Center(
        child: Text(
          '장보기 목록이 비어 있어요',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final item = _items[i];
        final inFridge = _inFridge(item.name);
        return Dismissible(
          key: ObjectKey(item),
          direction: DismissDirection.endToStart,
          background: Container(
            color: scheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
          ),
          onDismissed: (_) => _delete(item),
          child: CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            value: item.checked,
            onChanged: (v) => _toggle(item, v),
            title: Text(
              item.name,
              style: item.checked
                  ? TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: scheme.onSurfaceVariant,
                    )
                  : null,
            ),
            subtitle: inFridge
                ? Text('냉장고에 이미 있음', style: TextStyle(color: scheme.error))
                : null,
            secondary: IconButton(
              tooltip: '삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(item),
            ),
          ),
        );
      },
    );
  }
}
