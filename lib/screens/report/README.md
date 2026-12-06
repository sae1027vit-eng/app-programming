# report/ — 월간 리포트 (진준환)

월간 리포트 화면 폴더다. 구현 완료.

## 화면
- **⑧ 월간 리포트**: 이번 달 다 먹은 개수 vs 버린 개수, 낭비율, 자주 버리는 카테고리 TOP 3 막대그래프

## 파일
- `report_page.dart` — ⑧ 월간 리포트 화면
- `report_stats.dart` — 이번 달 기록을 골라 개수와 낭비율을 계산 (화면 없이 테스트 가능)

## 연결
- 하단 탭: `lib/main.dart`의 `pages`에 `ReportPage()`가 연결되어 있다.
- 테스트는 `test/report/` 폴더에 있다.
- 데이터: `Provider.of<FridgeModel>(context).items`의 재료 중 status가 `eaten`(다 먹음), `discarded`(버림)인 기록을 사용한다.

규칙과 공통 위젯은 프로젝트 루트의 `디자인_가이드.md`, `AGENTS.md`를 본다.
