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
    expect(find.text('팀원 B가 구현할 화면입니다'), findsOneWidget);
  });
}
