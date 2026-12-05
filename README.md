# 앱프로그래밍 기말 프로젝트

`lib/screens` → recipe(민형), shopping · report(준환)

각 폴더 안의 README.md를 먼저 확인하고, 디자인 통일은 `디자인_가이드.md`, AI 사용은 `AI_에이전트_프롬프트.md` 참고

## Provider 적용 현황

| 화면 | 담당 | 상태 |
|---|---|---|
| 냉장고 | 새빛 | 완료 |
| 장보기 | 준환 | 완료 |
| 레시피 | 민형 | 남음 |

해야 할 일은 맨 아래 "이제 할 일" 참고

## 요리 완료 개수 차감

- **고친 것**: 레시피에 적힌 개수만큼 재료가 빠짐 (예: 계란 10개 → 계란볶음밥 → 8개)
- **남은 문제**: 일부만 쓰면 먹었다는 기록이 없고, 다 쓰면 "0개, 다 먹음"으로 남음

| 담당 | 파일 | 할 일 |
|---|---|---|
| 민형 | `recipe_data.dart`의 `consumeRecipeIngredients` | 쓴 개수만큼 "다 먹음" 기록 추가, `finishedAt` 저장 |
| 민형 | `test/recipe_test.dart` | 개수가 줄고 기록이 생기는지 테스트 |
| 준환 | 월간 리포트 | 먹은 양은 기록 줄 수가 아니라 `quantity`를 더해서 세기 |


## 장보기에서 바뀐 것 (2026-11-29)

- **구매하기**: 1개면 재료 등록 화면, 2개 이상이면 "등록" 화면에서 한 번에 입력. 뒤로 가면 장보기에 그대로 남음 (전에는 이름만 냉장고로 넘김)
- **삭제**: 예/아니요 확인 (되돌리기는 뺌), 전체 선택, 선택 삭제 추가
- **저장**: 냉장고와 같은 공통 저장소 사용 (전에는 형식이 달라 냉장고 화면에 오류 날 수 있었음)
- **냉장고 반영**: 냉장고 탭 누르면 방금 넣은 재료가 바로 보임
- **디자인**: 공통 카드와 빈 화면 아이콘. 체크한 재료 취소선은 없어짐, "냉장고에 이미 있음"은 빨간 글씨
- **파일**: `bulk_entry_page.dart` 추가, 중복 파일 삭제, 테스트는 `test/shopping/`으로 이동
- 함께 바뀐 파일: `main.dart`, `fridge_list_page.dart`, `ingredient_form_page.dart`, `common_widgets.dart`

## bulk_entry_page.dart (일괄 입력 화면)

장보기가 재료 이름을 넘김 → 카테고리와 유통기한을 미리 채움 → 틀린 것만 고침 → 저장하면 재료 목록을 `Navigator.pop`으로 돌려줌 → 장보기가 냉장고에 저장

| 코드 | 하는 일 |
|---|---|
| `defaultDaysByCategory` | 기본 날짜표: 채소 7, 육류 3, 유제품 10, 기타 7일 (시작값이라 고치면 됨) |
| `_categoryByName`, `guessCategory` | "대파는 채소" 사전에서 찾기, 없으면 기타 |
| `_Draft`, `initState` | 재료 한 줄 입력 메모지, 처음에 미리 채우기 |
| `ListView.builder` | 재료 개수만큼 카드 만들기 |
| `_changeCategory` | 카테고리를 바꾸면 날짜도 바뀜 (직접 고른 날짜는 유지) |
| `_pickExpiry`, `_save` | 달력 띄우기, 재료로 바꿔 돌려주기 |

## 테스트 (47개)

앱을 일일이 안 눌러봐도 코드가 대신 확인해줌. 터미널에 `flutter test` 치고 `All tests passed`가 뜨면 통과.
새 테스트는 자기 폴더에 만들기 (예: `test/recipe/`)

| 파일 | 개수 | 확인하는 것 |
|---|---|---|
| `ingredient_test` | 7 | D-day, 임박/만료, 정렬, 저장하고 다시 읽기 |
| `fridge_screens_test` | 6 | 냉장고 목록, 필터, 등록, 이름 오류, 다 먹음 |
| `fridge_model_test` | 4 | Provider 모델 저장, 저장 실패 알림 |
| `fridge_tab_refresh_test` | 1 | 다른 탭에서 넣은 재료가 냉장고에 보이는지 |
| `common_widgets_test` | 4 | 공통 카드, 상태 표시, 빈 화면, 버튼 |
| `widget_test` | 1 | 앱 켜고 탭 이동 |
| `shopping/shopping_purchase_test` | 2 | 구매하기, 뒤로 가면 남는지 |
| `shopping/shopping_store_test` | 5 | 장보기와 냉장고 저장, 깨진 데이터 |
| `shopping/shopping_tab_test` | 1 | 장보기 탭 이동 |
| `shopping/bulk_entry_test` | 4 | 일괄 입력, 카테고리 미리 고르기 |
| `shopping/shopping_delete_test` | 5 | 삭제 확인, 버튼 반반, 전체 선택, 선택 삭제 |
| `shopping/shopping_warning_test` | 2 | 빨간 문구, 경고 창 버튼 |
| `recipe_test` | 4 | 레시피 매칭, 요리 완료 (민형) |
| `recipe/recipe_tab_refresh_test` | 1 | 레시피 탭 갱신 |

## 먹거나 버린 날짜 추가 (finishedAt)

### 왜 바꿨나

월간 리포트는 "이번 달에 얼마나 먹고 버렸는지"를 보여 줘야 함.
그런데 재료에 유통기한만 있고 **언제 먹거나 버렸는지**가 없어서 이번 달 것을 고를 수 없었음.

### 이걸로 할 것

- 이번 달 다 먹은 개수와 버린 개수
- 낭비율 = 버린 개수 ÷ (먹은 개수 + 버린 개수), 둘 다 0이면 0%
- 자주 버리는 카테고리 TOP 3

### 기록 방식

계란 10개를 등록했을 때

| 한 일 | 냉장고 | 기록 |
|---|---|---|
| 12/3 요리에서 2개 사용 | 8개 | 2개, 다 먹음, 12/3 |
| 12/5 요리에서 2개 사용 | 6개 | 2개, 다 먹음, 12/5 |
| 12/9 남은 것 버림 | 없음 | 6개, 버림, 12/9 |

→ 12월: 먹음 4개, 버림 6개, 낭비율 60%

### 지금까지 한 것 (한새빛파트)

- `ingredient.dart`: 재료에 `finishedAt`(먹거나 버린 날짜) 추가
- `ingredient_form_page.dart`: "다 먹음", "버림"을 누르면 날짜 저장
- 예전에 저장한 기록은 날짜가 없어서 월간 집계에서 빠짐

## 장보기에 Provider 적용 (2026-12-05)

### 왜 바꿨나

장보기가 냉장고 재료를 따로 읽어 두고 있어서, 냉장고가 바뀌어도 화면이 늦게 바뀔 수 있었음.
이제 냉장고와 장보기가 `FridgeModel` 하나를 같이 봄.

### 고친 것 (`shopping_list.dart`)

| 부분 | 전 | 후 |
|---|---|---|
| 냉장고 재료 이름 | 화면이 따로 보관 | `FridgeModel`에서 읽기 |
| 화면 열 때 | 장보기와 냉장고를 둘 다 읽기 | 장보기 목록만 읽기 |
| 중복 경고 | 저장소에서 다시 읽기 | 모델을 새로 읽고 판단 |
| 구매 저장 | 저장소에 직접 추가 | `upsertAll`로 저장. 실패하면 장보기에 남기고 알림 |
| "냉장고에 이미 있음" | 화면이 다시 읽어야 바뀜 | 모델이 바뀌면 바로 바뀜 |

- `test/shopping/`의 테스트 4개 파일은 화면을 Provider로 감쌈
- 저장 실패 테스트 1개 추가
- 결과: 테스트 52개 통과, 1개 실패 (`recipe_tab_refresh_test`, 고치기 전부터 실패)

## 이제 할 일

### 순서

1. 새빛: 지금까지 고친 것 커밋하고 push
2. 민형, 준환: pull 받은 뒤 작업 시작
3. 각자 `dart format lib test`, `flutter analyze`, `flutter test` 확인 후 push

깃허브 웹에서 파일 업로드 금지 (다른 사람 수정이 덮어써짐)

### 민형 (레시피)

| 파일 | 할 일 |
|---|---|
| `main.dart` | `const RecipeListPage()`를 `RecipeListPage(key: ValueKey(_recipeRefresh))`로 되돌리기 (실패 중인 테스트와 경고 해결) |
| `recipe_data.dart`의 `consumeRecipeIngredients` | 일부만 쓰면 남은 것은 냉장고에 두고, 쓴 개수만큼 "다 먹음" 기록 추가. 다 써도 0개가 아니라 쓴 개수로 남기기. 둘 다 `finishedAt` 저장 |
| `test/recipe_test.dart` | 개수가 줄고 기록이 생기는지 테스트 |
| `recipe_list_page.dart` | `FridgeModel`에서 재료 읽기 (예시: `shopping_list.dart`) |
| `recipe_detail_page.dart` | `upsertAll`로 요리 완료 저장, 실패하면 알림. 안 쓰는 변수 `today` 경고 해결 |

### 준환 (장보기, 리포트)

| 파일 | 할 일 |
|---|---|
| `lib/screens/report/` | 월간 리포트 화면 만들기 (아래 참고) |
| `main.dart` | 리포트 탭의 `_ComingSoon` 한 줄을 리포트 화면으로 바꾸기 |
| `shopping_store.dart` | 앱에서 안 쓰는 `fridgeNames`, `addIngredients`, `addToFridge` 정리 (테스트도 함께) |
| `shopping_list.dart` | 민형이 Provider를 적용한 뒤 `_add`의 `await fridge.load()` 지우기 |

리포트 계산

- `finishedAt`이 이번 달인 `eaten`, `discarded` 기록만 사용. `finishedAt`이 없으면 제외
- 개수는 기록 줄 수가 아니라 `quantity`를 더하기
- 보여 줄 것: 먹은 개수, 버린 개수, 낭비율, 자주 버리는 카테고리 TOP 3

### 모두

- 자기 기능 발표와 보고서 작성
- 새 테스트는 자기 폴더에 만들기
