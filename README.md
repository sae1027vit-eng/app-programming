# 앱프로그래밍 기말 프로젝트

`lib/screens` → recipe(민형), shopping · report(준환)

## Provider 적용 현황

| 화면 | 담당 | 상태 |
|---|---|---|
| 냉장고 | 새빛 | 완료 |
| 장보기 | 준환 | 완료 |
| 레시피 | 민형 | 완료 |

레시피에 남은 일은 아래 "민형 (레시피)" 참고

## 요리 완료 개수 차감

- **고친 것**: 레시피에 적힌 개수만큼 재료가 빠짐 (예: 계란 10개 → 계란볶음밥 → 8개)
- **기록**: 쓴 개수만큼 "다 먹음" 기록과 날짜(`finishedAt`)가 남음

| 담당 | 파일 | 할 일 |
|---|---|---|
| 준환 | 월간 리포트 | 먹은 양은 기록 줄 수가 아니라 `quantity`를 더해서 세기 |


## 장보기에서 바뀐 것 (2026-11-29)

- **구매하기**: 1개면 재료 등록 화면, 2개 이상이면 "등록" 화면에서 한 번에 입력. 뒤로 가면 장보기에 그대로 남음 (전에는 이름만 냉장고로 넘김)
- **삭제**: 예/아니요 확인 (되돌리기는 뺌), 전체 선택, 선택 삭제 추가
- **저장**: 냉장고와 같은 공통 저장소 사용 (전에는 형식이 달라 냉장고 화면에 오류 날 수 있었음)
- **냉장고 반영**: 냉장고 탭 누르면 방금 넣은 재료가 바로 보임
- **디자인**: 공통 카드와 빈 화면 아이콘. 체크한 재료 취소선은 없어짐, "냉장고에 이미 있음"은 빨간 글씨
- **파일**: `bulk_entry_page.dart` 추가, 중복 파일 삭제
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




### 민형 (레시피)

| 파일 | 내용 | 상태 |
|---|---|---|
| `recipe_data.dart`의 `consumeRecipeIngredients` | 일부만 쓰면 남은 것은 냉장고에 두고, 쓴 개수만큼 "다 먹음" 기록 추가. 다 써도 쓴 개수로 남기고 `finishedAt` 저장 | 완료 |
| `recipe_list_page.dart` | `FridgeModel`에서 재료 읽기 | 완료 |
| `recipe_detail_page.dart` | `upsertAll`로 요리 완료 저장, 실패하면 알림 | 완료 |
| `recipe_cooking_provider.dart` | `FridgeModel`만 쓰게 되어 삭제 | 완료 |
| `main.dart` | 안 쓰는 `_recipeRefresh` 삭제 | 완료 |
| 코드 정렬 | `dart format lib` 실행 후 커밋, 푸시 (6개 파일) | 남음 |

- 팀에서 정할 것: 간장처럼 1개로 등록한 양념은 요리에 쓰면 전부 "다 먹음"이 됨


리포트 계산

- `finishedAt`이 이번 달인 `eaten`, `discarded` 기록만 사용. `finishedAt`이 없으면 제외
- 개수는 기록 줄 수가 아니라 `quantity`를 더하기
- 보여 줄 것: 먹은 개수, 버린 개수, 낭비율, 자주 버리는 카테고리 TOP 3


## 앱 개발 중 코드 변화 (2026-11-22 ~ 12-11)

커밋 63개 기준, 날짜순

### 날짜별

| 날짜 | 담당 | 바뀐 것 | 주요 파일 |
|---|---|---|---|
| 11/22 | 새빛 | 냉장고 목록·등록·수정 화면, 재료 모델, 공통 디자인으로 앱 시작. 팀원 화면 폴더 추가 | `main.dart`, `ingredient.dart`, `fridge_list_page.dart`, `ingredient_form_page.dart`, `ingredient_store.dart`, `app_theme.dart`, `common_widgets.dart` |
| 11/29 | 준환 | 장보기 목록과 저장소 올림 | `shopping_list.dart`, `shopping_store.dart` |
| 11/29 | 민형 | 레시피 목록·상세 화면과 레시피 데이터 올림 | `recipe_data.dart`, `recipe_list_page.dart`, `recipe_detail_page.dart` |
| 11/29 | 새빛 | 합치기. 장보기 구매 흐름(1개면 등록 화면, 2개 이상이면 일괄 입력), 삭제 확인·전체 선택 추가. 레시피 탭 연결 | `bulk_entry_page.dart` 추가, `shopping_list.dart`, `main.dart` |
| 11/30 | 새빛 | Provider 도입. 냉장고 재료를 `FridgeModel` 한곳에서 관리. 탭마다 새로고침 값(`refreshToken`)을 넘기던 이전 방식 삭제. Dart 최소 버전 수정 | `fridge_model.dart` 추가, `main.dart`, `fridge_list_page.dart`, `pubspec.yaml` |
| 12/5 | 새빛 | 재료에 먹거나 버린 날짜(`finishedAt`) 추가. 장보기가 `FridgeModel`을 읽도록 변경 | `ingredient.dart`, `ingredient_form_page.dart`, `shopping_list.dart` |
| 12/5 | 민형 | 요리 완료 때 레시피에 적힌 개수만큼 차감. 레시피도 `FridgeModel` 사용 | `recipe_data.dart`, `recipe_list_page.dart`, `recipe_detail_page.dart` |
| 12/6 | 민형 | 레시피 정리. 임시로 만든 `recipe_cooking_provider.dart` 삭제 (`FridgeModel`만 사용) | `recipe_data.dart`, `recipe_detail_page.dart` |
| 12/6 | 준환 | 월간 리포트 화면 추가. 장보기 브랜치(`feature/shopping`)를 main에 합침(PR #1) | `report_page.dart`, `report_stats.dart` |
| 12/6 | 새빛 | 합친 뒤 정리. 안 쓰는 갱신 코드 삭제 | `main.dart`, `recipe_data.dart`, `report_page.dart` |
| 12/7 | 새빛 | 소스 카테고리 추가. 소스는 유통기한·배지 없음(`hasExpiry`), 요리해도 수량 차감 없음 | `ingredient.dart`, `fridge_list_page.dart`, `ingredient_form_page.dart`, `recipe_data.dart`, `bulk_entry_page.dart` |
| 12/10~11 | 새빛 | 제출 정리. 주석 정리(18개 파일, 34줄 추가·190줄 삭제), 폴더별 README 정리 | `lib` 전체 |

### 구조가 바뀐 곳

| 부분 | 바뀐 내용 |
|---|---|
| 화면 갱신 | 탭 이동 때 값을 넘겨 다시 읽던 방식 → `FridgeModel` 하나를 모든 화면이 읽고, 재료가 바뀌면 `notifyListeners` |
| 저장 | 냉장고와 장보기가 따로 쓰던 형식 → `IngredientStore` 하나(`shared_preferences`의 `ingredients` 키, JSON) |
| 재료 | 이름·카테고리·수량·유통기한·상태 → 먹거나 버린 날짜(`finishedAt`)와 소스용 `hasExpiry` 추가 |
| 월간 리포트 | 기록에 날짜가 없어 이번 달 집계 불가 → `finishedAt`으로 이번 달 먹음·버림 개수와 낭비율 계산 |
| 요리 완료 | 레시피에 적힌 개수만큼 차감하고 쓴 만큼 "다 먹음" 기록. 소스는 제외 |

### 지금 `lib` 구성 (16개 파일)

| 폴더 | 파일 | 담당 |
|---|---|---|
| `lib` | `main.dart` (앱 시작, 하단 탭) | 새빛 |
| `models` | `ingredient.dart` | 새빛 |
| `providers` | `fridge_model.dart` | 새빛 |
| `services` | `ingredient_store.dart` | 새빛 |
| `theme`, `widgets` | `app_theme.dart`, `common_widgets.dart` | 새빛 |
| `screens` | `fridge_list_page.dart`, `ingredient_form_page.dart` | 새빛 |
| `screens/recipe` | `recipe_data.dart`, `recipe_list_page.dart`, `recipe_detail_page.dart` | 민형 |
| `screens/shopping` | `shopping_list.dart`, `shopping_store.dart`, `bulk_entry_page.dart` | 준환 |
| `screens/report` | `report_page.dart`, `report_stats.dart` | 준환 |
