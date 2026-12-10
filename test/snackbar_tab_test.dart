// 탭 이동 시 SnackBar 닫힘 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('다른 탭으로 옮기면 이전 탭의 알림이 닫힌다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();

    ScaffoldMessenger.of(tester.element(find.byType(HomePage)))
        .showSnackBar(const SnackBar(content: Text('테스트 알림')));
    await tester.pump();
    expect(find.text('테스트 알림'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bar_chart));
    await tester.pumpAndSettle();

    expect(find.text('테스트 알림'), findsNothing);
  });
}
