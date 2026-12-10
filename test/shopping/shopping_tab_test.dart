// 하단 탭에서 장보기 화면 이동 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:namgimeopsi/main.dart';

void main() {
  testWidgets('하단 탭에서 장보기 화면으로 이동', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    expect(find.text('장보기 목록이 비어 있어요'), findsOneWidget);
  });
}
