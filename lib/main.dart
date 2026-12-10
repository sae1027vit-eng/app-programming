// 앱 시작점과 하단 탭 4개(냉장고, 레시피, 장보기, 리포트)

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/fridge_list_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/screens/recipe/recipe_list_page.dart';
import 'package:namgimeopsi/screens/report/report_page.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const NamgimeopsiApp());
}

class NamgimeopsiApp extends StatelessWidget {
  const NamgimeopsiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FridgeModel()..load(),
      child: MaterialApp(
        title: '남김없이',
        debugShowCheckedModeBanner: false,

        theme: buildAppTheme(),
        locale: const Locale('ko'),
        supportedLocales: const [Locale('ko'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  void _selectTab(int i) {
    if (i == 0 && _index != 0) {
      Provider.of<FridgeModel>(context, listen: false).load();
    }

    if (i != _index) {
      ScaffoldMessenger.of(context).clearSnackBars();
    }

    setState(() {
      _index = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const FridgeListPage(),
      const RecipeListPage(),
      const ShoppingListPage(),
      const ReportPage(),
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
