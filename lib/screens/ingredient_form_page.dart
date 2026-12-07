import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// ④ 재료 등록·수정 화면 (담당: A)
/// 저장하거나 다 먹음 / 버림을 누르면 결과를 Navigator.pop으로 목록 화면에 돌려준다.
class IngredientFormPage extends StatefulWidget {
  const IngredientFormPage({
    super.key,
    this.initial,
    this.initialName,
    this.today = DateTime.now,
  });

  /// null이면 새 재료 등록, 값이 있으면 그 재료를 수정한다.
  final Ingredient? initial;

  /// 새 재료 등록일 때 이름 칸에 미리 넣을 값 (예: 장보기에서 산 재료 이름)
  final String? initialName;
  final DateTime Function() today;

  @override
  State<IngredientFormPage> createState() => _IngredientFormPageState();
}

/// 새 재료의 기본 유통기한: 오늘로부터 7일 뒤
const int _defaultShelfDays = 7;

class _IngredientFormPageState extends State<IngredientFormPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  final _nameFocus = FocusNode();
  final _quantityFocus = FocusNode();

  late IngredientCategory _category;
  late DateTime _expiry;
  String? _nameError;
  String? _quantityError;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(
      text: initial?.name ?? widget.initialName ?? '',
    );
    _quantityController = TextEditingController(
      text: '${initial?.quantity ?? 1}',
    );
    _category = initial?.category ?? IngredientCategory.vegetable;
    _expiry =
        initial?.expiry ??
        widget.today().add(const Duration(days: _defaultShelfDays));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _nameFocus.dispose();
    _quantityFocus.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final today = widget.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 10),
      helpText: '유통기한 선택',
    );
    if (picked == null) return;
    setState(() => _expiry = picked);
  }

  void _save() {
    final name = _nameController.text.trim();
    final quantity = int.tryParse(_quantityController.text.trim());
    setState(() {
      _nameError = name.isEmpty ? '재료 이름을 입력해 주세요' : null;
      _quantityError = (quantity == null || quantity < 1)
          ? '수량은 1 이상의 숫자로 입력해 주세요'
          : null;
    });
    if (_nameError != null || _quantityError != null || quantity == null) {
      return;
    }

    final base =
        widget.initial ??
        Ingredient(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name,
          category: _category,
          quantity: quantity,
          expiry: _expiry,
        );
    Navigator.pop(
      context,
      base.copyWith(
        name: name,
        category: _category,
        quantity: quantity,
        expiry: _expiry,
      ),
    );
  }

  void _finish(IngredientStatus status) {
    final initial = widget.initial;
    if (initial == null) return;
    Navigator.pop(
      context,
      initial.copyWith(status: status, finishedAt: widget.today()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today();
    final preview = Ingredient(
      id: '',
      name: '',
      category: _category,
      quantity: 1,
      expiry: _expiry,
    );

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? '재료 수정' : '재료 등록')),
      body: ListView(
        padding: AppSpacing.page,
        children: [
          TextField(
            key: const Key('nameField'),
            controller: _nameController,
            focusNode: _nameFocus,
            autofocus: !_isEdit,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _quantityFocus.requestFocus(),
            decoration: InputDecoration(
              labelText: '이름',
              hintText: '예: 양파',
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          InputDecorator(
            decoration: const InputDecoration(labelText: '카테고리'),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<IngredientCategory>(
                value: _category,
                isDense: true,
                isExpanded: true,
                items: [
                  for (final c in IngredientCategory.values)
                    DropdownMenuItem(value: c, child: Text(c.label)),
                ],
                onChanged: (c) {
                  if (c != null) setState(() => _category = c);
                },
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          TextField(
            key: const Key('quantityField'),
            controller: _quantityController,
            focusNode: _quantityFocus,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '수량',
              suffixText: '개',
              errorText: _quantityError,
            ),
          ),
          // 소스는 유통기한을 입력하지 않는다.
          if (preview.hasExpiry) ...[
            const SizedBox(height: AppSpacing.m),
            OutlinedButton.icon(
              onPressed: _pickExpiry,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                '유통기한  ${_formatDate(_expiry)}  (${preview.dDayLabel(today)})',
              ),
              style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          PrimaryButton(label: '저장', onPressed: _save),
          if (_isEdit) ...[
            const SizedBox(height: AppSpacing.s),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _finish(IngredientStatus.eaten),
                    child: const Text('다 먹음'),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _finish(IngredientStatus.discarded),
                    child: const Text('버림'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String _formatDate(DateTime d) =>
    '${d.year}.${d.month.toString().padLeft(2, '0')}.'
    '${d.day.toString().padLeft(2, '0')}';
