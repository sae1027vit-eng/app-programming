# AGENTS.md — 남김없이 (AI 에이전트용 프로젝트 규칙)

이 파일은 AI 코딩 에이전트가 작업 전에 읽는 규칙이다. 사람이 읽는 안내는 `디자인_가이드.md`를 본다.

## 프로젝트
- 모바일 프로그래밍 기말 프로젝트. 자취생 냉장고 유통기한 관리 앱 **남김없이** (Flutter / Dart).
- 팀원 3명이 기능을 하나씩 맡는다. **각 팀원은 자기 기능의 UI와 동작을 직접 구현하고 발표·보고서도 직접 작성한다.**
  에이전트는 코드를 대신 다 써 주기보다, 팀원이 이해하고 설명할 수 있게 단계별로 돕고 코드를 설명한다.

| 담당 | 기능 | 화면 | 파일 위치 |
|---|---|---|---|
| A | 냉장고 관리 (완료) | ③ 냉장고 목록, ④ 재료 등록·수정 | `lib/screens/fridge_list_page.dart`, `ingredient_form_page.dart` |
| B | 레시피 추천 | ⑤ 레시피 추천 목록, ⑥ 레시피 상세 | `lib/screens/recipe/` 폴더 (비어 있음, 안의 README.md 참고) |
| C | 장보기 & 리포트 | ⑦ 장보기 목록, ⑧ 월간 리포트 | `lib/screens/shopping/`, `lib/screens/report/` 폴더 (비어 있음, 안의 README.md 참고) |

## 폴더 구조
```
lib/
  main.dart                       앱 시작, 하단 탭 4개 (_pages에 각자 화면 연결)
  models/ingredient.dart          공통 재료 모델 (Ingredient, IngredientCategory, IngredientStatus)
  services/ingredient_store.dart  재료 목록 저장/불러오기 (shared_preferences, 키 'ingredients')
  providers/fridge_model.dart     냉장고 상태 공유 (FridgeModel, ChangeNotifierProvider)
  theme/app_theme.dart            공통 색 AppColors, 여백 AppSpacing, 모서리 AppRadius, buildAppTheme()
  widgets/common_widgets.dart     공통 위젯 ItemCard, StatusBadge(BadgeTone), EmptyState, PrimaryButton, SectionTitle
  screens/                        화면 파일 (A의 냉장고 화면 2개는 바로 아래)
    recipe/                       B: 레시피 추천 화면
    shopping/                     C: 장보기 화면
    report/                       C: 월간 리포트 화면
test/                             테스트 (flutter test)
```

## 반드시 지킬 규칙
1. **공통 파일은 수정하지 않는다:** `lib/models/`, `lib/services/`, `lib/theme/`, `lib/widgets/`, 다른 팀원의 화면 파일.
   바꿔야 하면 코드를 고치지 말고 "팀에 이렇게 제안하세요"라고 변경안만 보여 준다.
   `lib/main.dart`는 `_pages`에서 **자기 탭의 `_ComingSoon(...)` 한 줄만** 바꾼다.
2. **디자인은 공통 테마를 따른다.**
   - 색은 `AppColors`만 쓴다. `Color(0xFF...)`, `Colors.xxx`를 화면 파일에 직접 쓰지 않는다.
   - 여백은 `AppSpacing.xs/s/m/l`(4/8/16/24), 화면 여백은 `AppSpacing.page`를 쓴다.
   - 목록 한 줄은 `ItemCard`, 상태 표시는 `StatusBadge`, 빈 목록은 `EmptyState`, 주 버튼은 `PrimaryButton`, 소제목은 `SectionTitle`을 쓴다.
   - `AppBar`, `TextField`, `FilledButton`, `Card`는 테마가 자동 적용되므로 스타일을 따로 주지 않는다.
3. **재료 데이터는 공통 모델로 다룬다.**
   - 불러오기: `await const IngredientStore().load()`
   - 냉장고에 있는 재료: `status == IngredientStatus.inFridge`
   - 다 먹음/버림 기록은 지우지 않고 `copyWith(status: IngredientStatus.eaten / discarded)`로 바꿔 저장한다 (리포트가 이 기록을 사용).
   - 저장: `await const IngredientStore().save(전체목록)` — 목록 일부만 저장하면 다른 재료가 지워지므로 항상 전체 목록을 저장한다.
   - Provider를 쓰는 화면: `FridgeModel.items`로 읽고 `FridgeModel.upsert(재료)`나 `upsertAll(재료 목록)`으로 저장한다. 저장 실패는 `try`/`catch`로 알려 준다.
     (냉장고 화면은 적용됨. 레시피·장보기는 아직 위의 직접 저장 방식)
4. **수업에서 배운 기술 위주로 쓴다:** StatelessWidget/StatefulWidget과 setState, Navigator.push/pop(MaterialPageRoute),
   ListView.builder, TextField·FocusNode, Dialog·SnackBar, List·Set·Map, MediaQuery.
   상태 공유는 수업(L16)에서 배운 `provider`의 `FridgeModel`만 쓴다 (`Provider.of<FridgeModel>(context)`, 콜백에서는 `listen: false`).
   Riverpod·BLoC·GetX, Firebase, 그 밖의 새 패키지는 쓰지 않는다.
   꼭 필요하면 추가 전에 이유를 설명하고 허락을 받는다.
5. **Dart 스타일:** `package:namgimeopsi/...` 형식으로 import, `final`/`const` 우선, 원본 객체를 직접 바꾸지 않고 `copyWith`로 새로 만든다,
   `await` 뒤에 context를 쓰기 전 `if (!mounted) return;`, 화면 파일 하나가 400줄을 넘으면 위젯을 나눈다.
6. **한글 파일 인코딩:** 파일은 UTF-8로 저장한다. Windows PowerShell 5.1의 `Get-Content`/`Set-Content`로 한글 파일을 치환하지 않는다 (한글이 깨짐).

## 작업 순서
1. 이 파일과 `디자인_가이드.md`, 위 공통 파일, 참고 예시인 `lib/screens/fridge_list_page.dart`를 먼저 읽는다.
2. 구현 계획(만들 파일, 화면 구성, 사용할 위젯·기술)을 먼저 보여 주고 확인을 받은 뒤 코드를 쓴다.
3. 기능마다 `test/` 아래 자기 폴더에 테스트를 함께 만든다 (예: `test/recipe/recipe_test.dart`).
4. 끝나면 아래 세 명령을 실행해 모두 통과하는지 확인하고 결과를 보고한다.
   ```
   dart format lib test
   flutter analyze
   flutter test
   ```
5. 무엇을 왜 그렇게 만들었는지, 발표 때 설명할 수 있게 쉽게 정리해 준다.
