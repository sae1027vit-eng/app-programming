// 앱 시작과 하단 탭 이동 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('앱을 켜면 냉장고 탭이 보이고 다른 탭으로 이동할 수 있다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();

    expect(find.text('내 냉장고'), findsOneWidget);

    await tester.tap(find.text('레시피'));
    await tester.pumpAndSettle();
    expect(find.text('냉장고 재료로 만들 수 있는 요리'), findsOneWidget);
  });
}
