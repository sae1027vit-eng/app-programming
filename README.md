# 앱프로그래밍 기말 프로젝트

`lib/screens` → recipe(민형), shopping · report(준환)

각 폴더 안의 README.md를 먼저 확인하고, 디자인 통일은 `디자인_가이드.md`, AI 사용은 `AI_에이전트_프롬프트.md` 참고

## 해야 할 것: Provider 적용

### 작업 순서
1. 표시 번호 순서대로 바꾸기 (한 파일은 전부 바꾼 뒤 확인. 중간에는 에러가 날 수 있음)
2. `flutter test` 통과 확인
3. `[Provider` 표시 주석 삭제 → push

- 깃허브 웹에서 파일 업로드 금지 (다른 사람 수정이 덮어써짐)

### 바꿀 곳

**Ctrl+Shift+F → `[Provider` 검색**하면 바꿀 곳이 나옴. 예시는 `fridge_list_page.dart`

| 담당 | 파일 | 할 일 |
|---|---|---|
| 민형 | `recipe_list_page.dart` (3곳) | 모델에서 읽기, `_load` 제거 |
| 민형 | `recipe_detail_page.dart` (3곳) | 모델에서 읽기, 요리 완료 저장 |
| 준환 | `shopping_list.dart` (5곳) | 냉장고 이름 읽기, 중복 경고, 구매 저장, 빨간 문구 |

- 레시피 탭 갱신은 지금 `main.dart`의 임시 코드로 됨
- 월간 리포트 화면은 아직 없음 (준환)
- 고치면 좋을 것: 요리 완료하면 계란 10개가 한 번에 다 없어짐 (아래 참고)

## 고치면 좋을 것: 요리 완료 개수 차감 (아직 안 고침)

- **지금**: 계란 10개 등록 → 요리 완료 → 냉장고에서 전부 사라지고 "계란 10개, 다 먹음"으로 기록
- **바꾸면**: 계란 10개 등록 → 요리 완료 → 냉장고에 9개 남고 "계란 1개, 다 먹음" 기록 추가
- 마지막 1개를 쓰면 냉장고에서 사라지고 "다 먹음"으로 바뀜
- 레시피에 필요한 개수가 없어서 재료마다 1개씩만 뺌

| 담당 | 파일 | 할 일 |
|---|---|---|
| 민형 | `recipe_data.dart`의 `consumeRecipeIngredients` | 2개 이상이면 1개 빼고, 뺀 1개는 "다 먹음" 기록으로 추가 |
| 민형 | `recipe_detail_page.dart`, `recipe_list_page.dart` | 안내 문구를 바뀐 동작에 맞게 수정 |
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
