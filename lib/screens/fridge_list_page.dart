// ③ 냉장고 목록 화면: 카테고리 필터, 유통기한 순 정렬

import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/ingredient_form_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:provider/provider.dart';

class FridgeListPage extends StatefulWidget {
  const FridgeListPage({super.key, this.today = DateTime.now});

  final DateTime Function() today;

  @override
  State<FridgeListPage> createState() => _FridgeListPageState();
}

class _FridgeListPageState extends State<FridgeListPage> {
  IngredientCategory? _filter;

  List<Ingredient> _visible(List<Ingredient> all) => sortByExpiry(
    all
        .where((e) => e.status == IngredientStatus.inFridge)
        .where((e) => _filter == null || e.category == _filter)
        .toList(),
  );

  Future<void> _openForm({Ingredient? initial}) async {
    final result = await Navigator.push<Ingredient>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            IngredientFormPage(initial: initial, today: widget.today),
      ),
    );
    if (result == null || !mounted) return;

    final fridge = Provider.of<FridgeModel>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final isNew = !fridge.items.any((e) => e.id == result.id);
    try {
      await fridge.upsert(result);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장에 실패했어요. 다시 시도해 주세요.')),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(_messageFor(result, isNew: isNew))),
    );
  }

  String _messageFor(Ingredient item, {required bool isNew}) {
    return switch (item.status) {
      IngredientStatus.eaten => '${item.name}을(를) 다 먹었어요',
      IngredientStatus.discarded => '${item.name}을(를) 버렸어요',
      IngredientStatus.inFridge =>
        isNew ? '${item.name}을(를) 등록했어요' : '${item.name} 정보를 수정했어요',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('내 냉장고')),
      body: Column(
        children: [
          _CategoryFilter(
            selected: _filter,
            onSelected: (c) => setState(() => _filter = c),
          ),
          Expanded(child: _buildList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: '재료 등록',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList() {
    final fridge = Provider.of<FridgeModel>(context);
    if (fridge.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (fridge.loadFailed) {
      return const EmptyState(
        message: '재료를 불러오지 못했어요.\n냉장고 탭을 다시 눌러 주세요.',
        icon: Icons.error_outline,
      );
    }
    final items = _visible(fridge.items);
    if (items.isEmpty) {
      return const EmptyState(
        message: '냉장고가 비어 있어요.\n+ 버튼으로 재료를 등록해 보세요.',
        icon: Icons.kitchen_outlined,
      );
    }
    final today = widget.today();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.xs,
        AppSpacing.m,
        88,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ItemCard(
          title: item.name,
          subtitle: '${item.category.label} · ${item.quantity}개',
          trailing: item.hasExpiry
              ? StatusBadge(
                  label: item.dDayLabel(today),
                  tone: _toneFor(item.freshness(today)),
                )
              : null,
          onTap: () => _openForm(initial: item),
        );
      },
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onSelected});

  final IngredientCategory? selected;
  final ValueChanged<IngredientCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.s,
        children: [
          ChoiceChip(
            label: const Text('전체'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final c in IngredientCategory.values)
            ChoiceChip(
              label: Text(c.label),
              selected: selected == c,
              onSelected: (_) => onSelected(c),
            ),
        ],
      ),
    );
  }
}

BadgeTone _toneFor(Freshness freshness) => switch (freshness) {
  Freshness.soon => BadgeTone.warn,
  Freshness.expired => BadgeTone.off,
  Freshness.fresh => BadgeTone.good,
};
