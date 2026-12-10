// 장 본 재료 여러 개를 한 번에 입력하는 화면

import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

const Map<IngredientCategory, int> defaultDaysByCategory = {
  IngredientCategory.vegetable: 7,
  IngredientCategory.meat: 3,
  IngredientCategory.dairy: 10,
  IngredientCategory.etc: 7,
};

const Map<String, IngredientCategory> _categoryByName = {
  '대파': IngredientCategory.vegetable,
  '쪽파': IngredientCategory.vegetable,
  '양파': IngredientCategory.vegetable,
  '마늘': IngredientCategory.vegetable,
  '감자': IngredientCategory.vegetable,
  '고구마': IngredientCategory.vegetable,
  '당근': IngredientCategory.vegetable,
  '오이': IngredientCategory.vegetable,
  '애호박': IngredientCategory.vegetable,
  '배추': IngredientCategory.vegetable,
  '양배추': IngredientCategory.vegetable,
  '상추': IngredientCategory.vegetable,
  '시금치': IngredientCategory.vegetable,
  '콩나물': IngredientCategory.vegetable,
  '버섯': IngredientCategory.vegetable,
  '고추': IngredientCategory.vegetable,
  '토마토': IngredientCategory.vegetable,
  '돼지고기': IngredientCategory.meat,
  '소고기': IngredientCategory.meat,
  '닭고기': IngredientCategory.meat,
  '삼겹살': IngredientCategory.meat,
  '닭가슴살': IngredientCategory.meat,
  '다짐육': IngredientCategory.meat,
  '우유': IngredientCategory.dairy,
  '치즈': IngredientCategory.dairy,
  '요거트': IngredientCategory.dairy,
  '요구르트': IngredientCategory.dairy,
  '버터': IngredientCategory.dairy,
  '생크림': IngredientCategory.dairy,
  '간장': IngredientCategory.sauce,
  '고추장': IngredientCategory.sauce,
  '된장': IngredientCategory.sauce,
  '쌈장': IngredientCategory.sauce,
  '케첩': IngredientCategory.sauce,
  '마요네즈': IngredientCategory.sauce,
  '굴소스': IngredientCategory.sauce,
  '참기름': IngredientCategory.sauce,
  '식초': IngredientCategory.sauce,
  '설탕': IngredientCategory.sauce,
  '소금': IngredientCategory.sauce,
  '후추': IngredientCategory.sauce,
  '식용유': IngredientCategory.sauce,
};

IngredientCategory guessCategory(String name) =>
    _categoryByName[name.replaceAll(' ', '')] ?? IngredientCategory.etc;

class _Draft {
  _Draft(this.name, this.category, this.expiry);

  final String name;
  IngredientCategory category;
  DateTime expiry;
  int quantity = 1;

  bool pickedByUser = false;
}

class BulkEntryPage extends StatefulWidget {
  const BulkEntryPage({super.key, required this.names});

  final List<String> names;

  @override
  State<BulkEntryPage> createState() => _BulkEntryPageState();
}

class _BulkEntryPageState extends State<BulkEntryPage> {
  final DateTime _today = DateTime.now();
  final List<_Draft> _drafts = [];

  @override
  void initState() {
    super.initState();
    for (final name in widget.names) {
      final category = guessCategory(name);
      _drafts.add(_Draft(name, category, _defaultExpiry(category)));
    }
  }

  DateTime _defaultExpiry(IngredientCategory category) => DateTime(
    _today.year,
    _today.month,
    _today.day + (defaultDaysByCategory[category] ?? 7),
  );

  void _changeCategory(_Draft draft, IngredientCategory category) {
    setState(() {
      draft.category = category;
      if (!draft.pickedByUser) draft.expiry = _defaultExpiry(category);
    });
  }

  Future<void> _pickExpiry(_Draft draft) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: draft.expiry,
      firstDate: DateTime(_today.year - 1),
      lastDate: DateTime(_today.year + 10),
      helpText: '유통기한 선택',
    );
    if (picked == null || !mounted) return;
    setState(() {
      draft.expiry = picked;
      draft.pickedByUser = true;
    });
  }

  void _save() {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final result = <Ingredient>[];
    for (var i = 0; i < _drafts.length; i++) {
      final draft = _drafts[i];
      result.add(
        Ingredient(
          id: '${stamp}_$i',
          name: draft.name,
          category: draft.category,
          quantity: draft.quantity,
          expiry: draft.expiry,
        ),
      );
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('등록')),
      body: ListView.builder(
        padding: AppSpacing.page,
        itemCount: _drafts.length,
        itemBuilder: (context, i) => _buildRow(i),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppSpacing.page,
          child: PrimaryButton(
            label: '저장 (${_drafts.length}개)',
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int i) {
    final draft = _drafts[i];
    final date = draft.expiry;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    draft.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: Key('bulk_minus_$i'),
                  tooltip: '수량 줄이기',
                  onPressed: draft.quantity > 1
                      ? () => setState(() => draft.quantity--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${draft.quantity}개'),
                IconButton(
                  key: Key('bulk_plus_$i'),
                  tooltip: '수량 늘리기',
                  onPressed: () => setState(() => draft.quantity++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            Wrap(
              spacing: AppSpacing.m,
              runSpacing: AppSpacing.s,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<IngredientCategory>(
                  key: Key('bulk_category_$i'),
                  value: draft.category,
                  items: [
                    for (final c in IngredientCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) {
                    if (c != null) _changeCategory(draft, c);
                  },
                ),
                if (draft.category != IngredientCategory.sauce)
                  OutlinedButton.icon(
                    onPressed: () => _pickExpiry(draft),
                    icon: const Icon(Icons.calendar_month),
                    label: Text('${date.year}.${date.month}.${date.day}'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
