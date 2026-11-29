import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:namgimeopsi/screens/fridge_list_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:namgimeopsi/screens/recipe/recipe_list_page.dart';
void main() {
  runApp(const NamgimeopsiApp());
}

class NamgimeopsiApp extends StatelessWidget {
  const NamgimeopsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '남김없이',
      debugShowCheckedModeBanner: false,
      // 팀 공통 디자인. 색·글자·버튼·카드 모양은 lib/theme/app_theme.dart에서 정한다.
      theme: buildAppTheme(),
      // 날짜 선택 창(showDatePicker)을 한국어로 보여 주기 위한 설정
      locale: const Locale('ko'),
      supportedLocales: const [Locale('ko'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const HomePage(),
    );
  }
}

/// ② 홈 · 하단 탭 (공통)
/// 냉장고 탭(A)만 구현되어 있고, 나머지 탭은 팀원이 만든 화면으로 바꿔 끼우면 된다.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _pages = <Widget>[
    FridgeListPage(),
    _ComingSoon(title: '레시피 추천', owner: 'B'),
    _ComingSoon(title: '장보기', owner: 'C'),
    _ComingSoon(title: '월간 리포트', owner: 'C'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.kitchen), label: '냉장고'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: '레시피'),
          NavigationDestination(icon: Icon(Icons.shopping_cart), label: '장보기'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: '리포트'),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title, required this.owner});

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(
        message: '팀원 $owner가 구현할 화면입니다',
        icon: Icons.construction,
      ),
    );
  }
}
