# 앱프로그래밍 기말 프로젝트

lib -> screens -> recipe(민형), report shopping(준환)

각각 폴더안 README.ME 확인 하단에 디자인 가이드, ai 에이전트 프롬프트 확인(디자인 통일화 하기 위해서 만들었음)

---

## 오늘 바뀐 것 (2026-11-29)

화면C
[화면]
- 빈 목록에 장바구니 아이콘 추가
- 목록은 냉장고랑 같은 둥근 카드로 바꿈
- 체크한 재료 취소선은 없어지고 체크 표시만 남음
- "냉장고에 이미 있음"은 전처럼 빨간 글씨

[새로 추가한 기능]
- 삭제할 때 예/아니요 물어봄 (되돌리기는 뺌)
- 전체 선택, 선택 삭제 생김
- 구매하기
  1개 체크: 재료 등록 화면 뜸
  2개 이상: "등록" 화면 하나에서 한 번에 입력
  수량, 카테고리, 유통기한 고치고 저장하면 끝
  카테고리랑 날짜는 미리 채워져 있음
  뒤로 가면 장보기에 그대로 남음

[고친 것]
- 냉장고 저장 형식 달라서 오류 날 수 있던 거
- 냉장고 탭 누르면 방금 넣은 재료 바로 보이게

[바뀐 파일]
- main.dart, fridge_list_page.dart, ingredient_form_page.dart
- shopping_list.dart, shopping_store.dart
- bulk_entry_page.dart (새 파일, 일괄 입력 화면)
- common_widgets.dart (카드 부제목 색 지정 추가)
- 중복 파일 지우고 장보기 테스트는 test/shopping/으로 옮김

추가 수정필요할것 같은 문제
요리 완료하면 계란 10개가 한 번에 다 없어짐 쓴 개수만 빠지는게 좋을 듯

[기능]
- 구매하기
  전: 이름만 냉장고로 넘김
  지금: 1개면 재료 등록 화면, 2개 이상이면 "등록" 화면 하나에서 입력
  뒤로 가면 장보기에 그대로 남음
- 냉장고 저장
  전: 저장 형식이 달라서 냉장고 화면에 오류 날 수 있었음
  지금: 같은 공통 저장소 씀
- 냉장고 반영
  전: 냉장고 탭이 바로 갱신 안 됨
  지금: 냉장고 탭 누르면 바로 보임

화면B
- 레시피 탭 연결함 (main.dart 67줄, 지금은 임시 갱신 코드)
  나중에 바꿀 코드는 71줄에 주석으로 있음


레시피 탭이 냉장고 바뀌어도 갱신이 안 됨
recipe_list_page.dart를 수정해야할듯

1. 번호를 받을 수 있게 만들기
   이름은 refreshToken, 안 주면 0

2. 부모가 값을 바꿔서 넘기면 불리는 State 함수가 있음
   (검색: didUpdateWidget)

3. 번호가 달라졌으면 냉장고 다시 읽기
   읽는 함수는 네 코드에 이미 있음

fridge_list_page.dart에 똑같이 있을 거임

main.dart는 지금 바꾸면 오류나서
임시 코드 넣고 바꿀 코드는 주석으로 표시해둠

- recipe_data.dart 2번째 줄 import 필요없어서 지움
- recipe_detail_page.dart 151번째 줄 중괄호 {} 필요없다고 떠서 지움



test사용법
test 폴더설명
앱을 일일이 안 눌러봐도 코드가 대신 눌러보고 확인해주는 거임
터미널에 flutter test 치면 돌아감

- ingredient_test (7개)
  D-day 계산, 임박/만료 구분, 유통기한 순 정렬, 저장하고 다시 읽기

- fridge_screens_test (6개)
  냉장고 목록, 카테고리 필터, 재료 등록, 이름 비면 오류, 다 먹음 처리

- fridge_tab_refresh_test (1개)
  다른 탭에서 넣은 재료가 냉장고 탭에 바로 보이는지

- common_widgets_test (4개)
  같이 쓰는 카드, 상태 표시, 빈 화면, 버튼이 잘 나오는지

- widget_test (1개)
  앱 켜면 냉장고 탭 나오고 다른 탭으로 넘어가지는지

- shopping/shopping_purchase_test (2개)
  구매하기 누르면 이름 채워진 등록 화면 뜨는지
  뒤로 가면 장보기에 남는지

- shopping/shopping_store_test (5개)
  장보기랑 냉장고가 따로 저장되는지, 산 게 냉장고에 제대로 들어가는지,
  깨진 데이터여도 안 터지는지

- shopping/shopping_tab_test (1개)
  아래 탭 누르면 장보기 화면 나오는지

각자 테스트는 자기 폴더에 만들면 됨
레시피면 test/recipe/ 이런 식
코드 고치고 flutter test 돌려서 All tests passed 뜨면 통과

- shopping/bulk_entry_test (4개)
  여러 개 한 번에 입력, 카테고리 미리 고르기, 뒤로 가면 남는지

- shopping/shopping_delete_test (5개)
  삭제 확인 예/아니요, 버튼 반반, 전체 선택, 선택 삭제

- shopping/shopping_warning_test (2개)
  냉장고에 있다는 문구가 빨간색인지, 경고 창 버튼 반반인지

- recipe_test (4개)
  레시피 매칭과 요리 완료 관련 (민형이가 만든 것)

- recipe/recipe_tab_refresh_test (1개)
  냉장고 바꾸고 레시피 탭 가면 갱신되는지

----------------------------------------------------------
bulk_entry_page.dart 
장 본 재료 여러 개를 한 화면에서 입력하는 신청서

장보기에서 2개 이상 체크하고 구매하기 누르면 뜸

흐름
1. 장보기가 재료 이름들을 넘겨줌
2. 카테고리랑 유통기한을 미리 채워줌
3. 틀린 것만 고침 (수량, 카테고리, 날짜)
4. 저장 누르면 재료 목록을 장보기에 돌려줌
5. 장보기가 냉장고에 저장함


- defaultDaysByCategory: 카테고리별 기본 날짜표
- _categoryByName: "대파는 채소" 같은 사전
- guessCategory: 사전에서 찾기, 없으면 기타
- _Draft: 재료 한 줄 입력 메모지
- initState: 처음에 빈칸 미리 채우기
- ListView.builder: 재료 개수만큼 카드 만들기
- _changeCategory: 카테고리 바꾸면 날짜도 바뀜
  (직접 고른 날짜는 안 바뀜)
- _pickExpiry: 달력 띄우기
- _save: 재료로 바꿔서 Navigator.pop

기본 날짜
채소 7일, 육류 3일, 유제품 10일, 기타 7일
정확한 보관 기간은 아니고 시작값이라 고치면 됨

뒤로 가기 누르면
아무것도 저장 안 하고 장보기에 그대로 남음

--------------------------------------------------
Provider 구현해야 하는 위치 각 코드에 표시

recipe_detail_page.dart: 모델에서 읽기, 요리 완료 저장(3곳)
recipe_list_page.dart: 모델에서 읽기, _load 제거(3곳)
shopping_list.dart: 냉장고 이름 읽기, 중복 경고, 구매 저장, 빨간 문구(5곳)

예시는 fridge_list_page.dart

쉽게 찾는법 ctrl+F 누르고 Provider 입력