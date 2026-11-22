# shopping/ — 장보기 (담당: C)

이 폴더에 C가 맡은 장보기 화면 파일을 만든다. 지금은 비어 있다.

## 만들 화면
- **⑦ 장보기 목록**: 재료 추가·체크·삭제, 냉장고에 이미 있는 재료면 중복 경고, '구매 완료 → 냉장고'

## 파일 이름 예시
- `shopping_list_page.dart` — ⑦ 장보기 목록
- `shopping_store.dart` — 장보기 목록 저장 (공통 'ingredients' 키와 다른 키 사용)

## 연결
- 하단 탭: `lib/main.dart`의 `_pages`에서 '장보기' 자리를 이 폴더의 화면으로 바꾼다.
- import 예: `import 'package:namgimeopsi/screens/shopping/shopping_list_page.dart';`
- 테스트는 `test/shopping/` 폴더에 만든다.

규칙과 공통 위젯은 프로젝트 루트의 `디자인_가이드.md`, `AGENTS.md`를 본다.
