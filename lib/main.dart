import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/fridge_list_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/screens/recipe/recipe_list_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const NamgimeopsiApp());
}

class NamgimeopsiApp extends StatelessWidget {
  const NamgimeopsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 냉장고 데이터를 앱 전체에서 함께 쓴다. 새로 연 화면에서도 읽을 수 있도록
    // MaterialApp보다 위에 둔다. (L16)
    return ChangeNotifierProvider(
      create: (_) => FridgeModel()..load(),
      child: MaterialApp(
        title: '남김없이',
        debugShowCheckedModeBanner: false,
        // 팀 공통 디자인. 색·글자·버튼·카드 모양은 lib/theme/app_theme.dart에서 정한다.
        theme: buildAppTheme(),
        // 날짜 선택 창(showDatePicker)을 한국어로 보여 주기 위한 설정
        locale: const Locale('ko'),
        supportedLocales: const [Locale('ko'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomePage(),
      ),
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

  /// 레시피 탭을 다시 누를 때마다 1씩 올려서, 냉장고 재료를 새로 읽게 한다.
  int _recipeRefresh = 0;

  void _selectTab(int i) {
    // 레시피·장보기는 아직 저장소를 직접 바꾸므로, 냉장고 탭으로 돌아올 때 다시 읽는다.
    if (i == 0 && _index != 0) {
      Provider.of<FridgeModel>(context, listen: false).load();
    }
    setState(() {
      if (i == 1 && _index != 1) _recipeRefresh++;
      _index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const FridgeListPage(),
      // TODO(민형 수정 후): recipe_list_page.dart에 refreshToken이 생기면
      // 🔴 아래 [삭제] 한 줄을 지우고, 🟢 [주석 풀기] 한 줄의 // 를 지운다.

      // 🔴🔴🔴 [삭제] 임시 코드 ▼▼▼
      RecipeListPage(key: ValueKey(_recipeRefresh)),
      // 🔴🔴🔴 [삭제] 여기까지 ▲▲▲

      // 🟢🟢🟢 [주석 풀기] ▼▼▼
      // RecipeListPage(refreshToken: _recipeRefresh),
      // 🟢🟢🟢 [주석 풀기] 여기까지 ▲▲▲
      const ShoppingListPage(),
      const _ComingSoon(title: '월간 리포트', owner: 'C'),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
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
