# AI 에이전트 사용 방법 (팀원용)

## 1. 시작 전 준비
1. GitHub에서 프로젝트를 받는다.
   ```
   git clone [저장소 주소]
   cd namgimeopsi
   flutter pub get
   ```
2. **받은 `namgimeopsi` 폴더 자체를 AI 에이전트(Claude Code, Cursor, Copilot 등)에서 연다.**
   폴더 안의 `AGENTS.md`(Claude Code는 `CLAUDE.md`)에 프로젝트 규칙이 들어 있어서, 대부분의 에이전트가 자동으로 읽는다.
3. 내 작업용 브랜치를 만든다. (공통 파일을 실수로 덮어쓰지 않기 위해)
   ```
   git checkout -b feature/recipe     # B
   git checkout -b feature/shopping   # C
   ```
4. 아래에서 **내 담당 프롬프트**를 복사해 에이전트에게 처음 보낸다. `[ ]` 부분만 내 상황에 맞게 바꾼다.

---

## 2. 팀원 B · 레시피 추천 프롬프트

```
이 폴더는 우리 팀 Flutter 기말 프로젝트 '남김없이'야. 나는 팀원 B이고 '레시피 추천' 기능을 맡았어.

먼저 아래 파일을 읽고 프로젝트 규칙과 구조를 파악해 줘. 코드는 아직 쓰지 마.
- AGENTS.md, 디자인_가이드.md
- lib/models/ingredient.dart, lib/services/ingredient_store.dart
- lib/theme/app_theme.dart, lib/widgets/common_widgets.dart
- lib/main.dart, lib/screens/fridge_list_page.dart (같은 스타일로 만들 참고 예시)

내가 만들 화면은 두 개야.
⑤ 레시피 추천 목록
- 앱 안에 자취 요리 레시피 [10~15]개를 직접 넣어 둔다 (List와 Map으로 정의, 재료 이름은 Set으로).
- 냉장고에 있는 재료(IngredientStore에서 불러온 inFridge 재료)와 레시피 재료의 Set 교집합으로 매칭률을 계산해 높은 순으로 보여 준다.
- 유통기한 임박 재료(Ingredient.freshness가 soon)가 들어간 레시피에는 '임박 재료 활용' 배지를 단다.
- 목록은 ItemCard + StatusBadge, 레시피가 없으면 EmptyState를 쓴다.
⑥ 레시피 상세
- 레시피를 누르면 Navigator.push로 열린다.
- 필요한 재료를 '있음 / 없음'으로 나눠 보여 주고, 조리 순서를 보여 준다.
- '요리 완료'(PrimaryButton)를 누르면 Dialog로 확인한 뒤, 사용한 재료를 copyWith(status: IngredientStatus.eaten)으로 바꿔 전체 목록을 저장하고 SnackBar로 알려 준다.

파일은 모두 lib/screens/recipe/ 폴더 안에 만들고(폴더 안 README.md 참고), 테스트는 test/recipe/ 폴더에 만들어 줘.
하단 탭 연결은 lib/main.dart의 _pages에서 '레시피' 자리 한 줄만 바꿔 줘.

진행 방식:
1. 파일을 다 읽었으면, 만들 파일 목록과 화면 구성, 사용할 위젯·기술을 계획으로 먼저 보여 줘. 내가 확인하면 그때 구현해.
2. AGENTS.md 규칙대로 공통 파일(models, services, theme, widgets)은 고치지 마. 바꿔야 할 게 있으면 팀에 제안할 내용으로만 알려 줘.
3. 매칭률 계산 같은 로직은 test/에 테스트도 같이 만들어 줘.
4. 다 만들면 dart format, flutter analyze, flutter test를 실행해서 결과를 알려 줘.
5. 나는 이 기능을 직접 발표하고 보고서도 써야 해. 각 코드가 무슨 역할인지 쉽게 설명해 줘.
```

---

## 3. 팀원 C · 장보기 & 리포트 프롬프트

```
이 폴더는 우리 팀 Flutter 기말 프로젝트 '남김없이'야. 나는 팀원 C이고 '장보기 & 리포트' 기능을 맡았어.

먼저 아래 파일을 읽고 프로젝트 규칙과 구조를 파악해 줘. 코드는 아직 쓰지 마.
- AGENTS.md, 디자인_가이드.md
- lib/models/ingredient.dart, lib/services/ingredient_store.dart
- lib/theme/app_theme.dart, lib/widgets/common_widgets.dart
- lib/main.dart, lib/screens/fridge_list_page.dart, lib/screens/ingredient_form_page.dart (같은 스타일로 만들 참고 예시)

내가 만들 화면은 두 개야.
⑦ 장보기 목록
- 살 재료를 입력해 추가하고, 체크(CheckboxListTile)·삭제할 수 있다. 장보기 목록은 내 화면 안에서 따로 저장한다 (shared_preferences 다른 키 사용, 공통 'ingredients' 키는 건드리지 않음).
- 추가하려는 재료 이름이 냉장고(IngredientStore의 inFridge 재료)에 이미 있으면 AlertDialog로 "이미 있어요 (D-2)"처럼 경고한다.
- '구매 완료 → 냉장고'를 누르면 체크한 재료를 Ingredient로 만들어 냉장고 목록에 추가하고 전체 목록을 저장한다.
  (유통기한은 A의 재료 등록 화면 IngredientFormPage를 Navigator.push로 열어 입력받는 방식을 먼저 검토해 줘)
⑧ 월간 리포트
- 이번 달 status가 eaten(다 먹음)과 discarded(버림)인 재료 개수, 낭비율을 보여 준다.
- 자주 버리는 카테고리 TOP 3를 Map으로 집계해 Row와 Container 너비로 막대그래프를 직접 그린다.
- MediaQuery로 화면 크기에 맞춰 반응형으로 만든다.
- 기록이 없으면 EmptyState를 쓴다.

장보기 파일은 lib/screens/shopping/, 리포트 파일은 lib/screens/report/ 폴더 안에 만들고(각 폴더 README.md 참고), 테스트는 test/shopping/, test/report/ 폴더에 만들어 줘.
하단 탭 연결은 lib/main.dart의 _pages에서 '장보기', '리포트' 자리만 바꿔 줘.

진행 방식:
1. 파일을 다 읽었으면, 만들 파일 목록과 화면 구성, 사용할 위젯·기술을 계획으로 먼저 보여 줘. 내가 확인하면 그때 구현해.
2. AGENTS.md 규칙대로 공통 파일(models, services, theme, widgets)과 다른 팀원 화면은 고치지 마. 바꿔야 할 게 있으면 팀에 제안할 내용으로만 알려 줘.
3. 중복 확인, 낭비율·카테고리 집계 같은 로직은 test/에 테스트도 같이 만들어 줘.
4. 다 만들면 dart format, flutter analyze, flutter test를 실행해서 결과를 알려 줘.
5. 나는 이 기능을 직접 발표하고 보고서도 써야 해. 각 코드가 무슨 역할인지 쉽게 설명해 줘.
```

---

## 4. 작업 중에 쓰기 좋은 짧은 프롬프트

| 상황 | 프롬프트 |
|---|---|
| 디자인이 다른 화면과 다를 때 | `디자인_가이드.md 규칙대로 이 화면의 색·여백·위젯을 공통 테마로 바꿔 줘.` |
| 오류가 날 때 | `flutter analyze 오류를 고쳐 줘. 공통 파일은 건드리지 말고 내 화면 파일 안에서만 고쳐.` |
| 공통 파일을 바꾸고 싶을 때 | `공통 파일은 고치지 말고, 팀에 제안할 변경 내용과 이유만 정리해 줘.` |
| 발표 준비 | `내가 만든 화면의 동작과 사용한 Flutter 기술을 발표 대본처럼 1분 분량으로 설명해 줘.` |
| 합치기 전 | `dart format, flutter analyze, flutter test를 실행하고 결과를 알려 줘.` |

## 5. GitHub에 올릴 때
```
git add .
git commit -m "feat: 레시피 추천 화면 추가"
git push -u origin feature/recipe
```
그다음 GitHub에서 Pull Request를 만들어 팀원이 확인한 뒤 합친다.
