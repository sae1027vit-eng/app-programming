// 재료 모델: 카테고리, 상태, 유통기한 계산, JSON 변환

library;

enum IngredientCategory {
  vegetable('채소'),
  meat('육류'),
  dairy('유제품'),
  sauce('소스'),
  etc('기타');

  const IngredientCategory(this.label);
  final String label;
}

enum IngredientStatus { inFridge, eaten, discarded }

enum Freshness { fresh, soon, expired }

const int soonThresholdDays = 3;

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.expiry,
    this.status = IngredientStatus.inFridge,
    this.finishedAt,
  });

  final String id;
  final String name;
  final IngredientCategory category;
  final int quantity;
  final DateTime expiry;
  final IngredientStatus status;

  final DateTime? finishedAt;

  bool get hasExpiry => category != IngredientCategory.sauce;

  int dDay(DateTime today) {
    final start = DateTime(today.year, today.month, today.day);
    final end = DateTime(expiry.year, expiry.month, expiry.day);
    return end.difference(start).inDays;
  }

  Freshness freshness(DateTime today) {
    if (!hasExpiry) return Freshness.fresh;
    final days = dDay(today);
    if (days < 0) return Freshness.expired;
    if (days <= soonThresholdDays) return Freshness.soon;
    return Freshness.fresh;
  }

  String dDayLabel(DateTime today) {
    if (!hasExpiry) return '기한 없음';
    final days = dDay(today);
    if (days < 0) return '만료';
    if (days == 0) return 'D-Day';
    return 'D-$days';
  }

  Ingredient copyWith({
    String? name,
    IngredientCategory? category,
    int? quantity,
    DateTime? expiry,
    IngredientStatus? status,
    DateTime? finishedAt,
  }) {
    return Ingredient(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      expiry: expiry ?? this.expiry,
      status: status ?? this.status,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.name,
    'quantity': quantity,
    'expiry': expiry.toIso8601String(),
    'status': status.name,
    'finishedAt': finishedAt?.toIso8601String(),
  };

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: IngredientCategory.values.byName(json['category'] as String),
      quantity: json['quantity'] as int,
      expiry: DateTime.parse(json['expiry'] as String),
      status: IngredientStatus.values.byName(json['status'] as String),
      finishedAt: json['finishedAt'] == null
          ? null
          : DateTime.parse(json['finishedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Ingredient &&
      other.id == id &&
      other.name == name &&
      other.category == category &&
      other.quantity == quantity &&
      other.expiry == expiry &&
      other.status == status &&
      other.finishedAt == finishedAt;

  @override
  int get hashCode =>
      Object.hash(id, name, category, quantity, expiry, status, finishedAt);
}

List<Ingredient> sortByExpiry(List<Ingredient> items) {
  final sorted = [...items];
  sorted.sort((a, b) {
    if (a.hasExpiry != b.hasExpiry) return a.hasExpiry ? -1 : 1;
    return a.expiry.compareTo(b.expiry);
  });
  return List.unmodifiable(sorted);
}
