// 공통 위젯 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

Widget wrap(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('StatusBadge는 종류에 맞는 색으로 글자를 보여 준다', (tester) async {
    await tester.pumpWidget(
      wrap(const StatusBadge(label: 'D-1', tone: BadgeTone.warn)),
    );
    final text = tester.widget<Text>(find.text('D-1'));
    expect(text.style?.color, AppColors.warnFg);
  });

  testWidgets('ItemCard는 제목·부제목을 보여 주고 누르면 onTap이 불린다', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        ItemCard(
          title: '계란볶음밥',
          subtitle: '매칭 100%',
          onTap: () {
            tapped = true;
          },
        ),
      ),
    );
    expect(find.text('계란볶음밥'), findsOneWidget);
    expect(find.text('매칭 100%'), findsOneWidget);
    await tester.tap(find.text('계란볶음밥'));
    expect(tapped, isTrue);
  });

  testWidgets('EmptyState는 안내 문구를 보여 준다', (tester) async {
    await tester.pumpWidget(wrap(const EmptyState(message: '아직 기록이 없어요')));
    expect(find.text('아직 기록이 없어요'), findsOneWidget);
  });

  testWidgets('PrimaryButton은 비활성(onPressed: null)일 때 눌리지 않는다', (tester) async {
    await tester.pumpWidget(
      wrap(const PrimaryButton(label: '저장', onPressed: null)),
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
