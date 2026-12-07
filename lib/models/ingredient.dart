/// 냉장고에 들어 있는 재료 하나를 나타내는 클래스.
/// 레시피 추천(B), 장보기·리포트(C) 기능도 이 클래스를 함께 사용한다.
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

/// 냉장고에 있는지, 다 먹었는지, 버렸는지.
/// 다 먹음 / 버림 기록은 C의 월간 리포트에서 사용한다.
enum IngredientStatus { inFridge, eaten, discarded }

/// 유통기한 상태. 화면에서 색과 문구를 정할 때 쓴다.
enum Freshness { fresh, soon, expired }

/// D-day가 이 값 이하이면 '임박'으로 표시한다.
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

  /// 다 먹거나 버린 날짜. 냉장고에 있으면 null이고, 월간 리포트가 사용한다.
  final DateTime? finishedAt;

  /// 소스는 유통기한을 관리하지 않는다. `expiry`에 값은 저장되지만 쓰지 않는다.
  bool get hasExpiry => category != IngredientCategory.sauce;

  /// 오늘부터 유통기한까지 남은 날짜. 지났으면 음수.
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
      // 예전에 저장한 기록에는 날짜가 없다.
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

/// 유통기한이 가까운 순서로 정렬한 새 목록을 돌려준다. 원본은 바꾸지 않는다.
/// 유통기한이 없는 소스는 맨 뒤에 둔다.
List<Ingredient> sortByExpiry(List<Ingredient> items) {
  final sorted = [...items];
  sorted.sort((a, b) {
    if (a.hasExpiry != b.hasExpiry) return a.hasExpiry ? -1 : 1;
    return a.expiry.compareTo(b.expiry);
  });
  return List.unmodifiable(sorted);
}
