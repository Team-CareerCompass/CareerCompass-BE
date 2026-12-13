# 서버 연계 시험 결과표

FE 의 통신·데이터 계층 코드(Retrofit 인터페이스, DTO, 매퍼, 저장소 구현, SSE 판독기)를 JVM 에서 컴파일해 운영 서버(https://52-78-77-205.sslip.io/api/v1/)를 끝까지 부른 단계별 결과다. 최종보고서 5.3절·부록 B.3 의 근거.

| 파일 | 날짜 | 서버 | AI 모델 | 결과 |
| --- | --- | --- | --- | --- |
| contract-2026-12-10-prod-stub.md | 2026-12-10 | BE abd49dc | 더미 응답 | 54/54 |
| contract-2026-12-10-prod-hcx.md | 2026-12-10 | BE 9b448e2 | HCX-DASH-002 | 55/55 |
| contract-2026-12-13-prod-dash.md | 2026-12-13 | BE 7926d55 | HCX-DASH-002 | 55/55 |
| contract-2026-12-13-prod-demo.md | 2026-12-13 | BE 7926d55 | 시연 설정(파싱 HCX-005·v2, 초안 HCX-007, 코멘트 DASH-002) | 55/55 |

토큰 값은 결과표에서 가렸다. 시험 계정은 각 시험 끝에 `DELETE /users/me` 로 지웠다.
