# recipe/ — 레시피 추천 (담당: B)

이 폴더에 B가 맡은 화면 파일을 만든다. 지금은 비어 있다.

## 만들 화면
- **⑤ 레시피 추천 목록**: 냉장고 재료와 매칭률이 높은 순으로 레시피 표시, 임박 재료 배지
- **⑥ 레시피 상세**: 있는 재료 / 없는 재료, 조리 순서, '요리 완료' 시 재료 차감

## 파일 이름 예시
- `recipe_list_page.dart` — ⑤ 레시피 추천 목록
- `recipe_detail_page.dart` — ⑥ 레시피 상세
- `recipe_data.dart` — 앱에 넣어 둘 레시피 목록 (필요하면)

## 연결
- 하단 탭: `lib/main.dart`의 `_pages`에서 '레시피' 자리를 이 폴더의 화면으로 바꾼다.
- import 예: `import 'package:namgimeopsi/screens/recipe/recipe_list_page.dart';`
- 테스트는 `test/recipe/` 폴더에 만든다.

규칙과 공통 위젯은 프로젝트 루트의 `디자인_가이드.md`, `AGENTS.md`를 본다.
