# report/ — 월간 리포트 (진준환)

이 폴더에 리포트 화면 파일을 만든다.

## 만들 화면
- **⑧ 월간 리포트**: 이번 달 다 먹은 개수 vs 버린 개수, 낭비율, 자주 버리는 카테고리 TOP 3 막대그래프

## 파일 이름 예시
- `report_page.dart` — ⑧ 월간 리포트

## 연결
- 하단 탭: `lib/main.dart`의 `pages`에서 `_ComingSoon(title: '월간 리포트', ...)` 자리를 이 폴더의 화면으로 바꾼다.
- import 예: `import 'package:namgimeopsi/screens/report/report_page.dart';`
- 테스트는 `test/report/` 폴더에 만든다.
- 데이터: `Provider.of<FridgeModel>(context).items`의 재료 중 status가 `eaten`(다 먹음), `discarded`(버림)인 기록을 사용한다.

규칙과 공통 위젯은 프로젝트 루트의 `디자인_가이드.md`, `AGENTS.md`를 본다.
