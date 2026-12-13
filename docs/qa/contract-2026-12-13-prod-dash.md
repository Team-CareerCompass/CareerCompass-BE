| 영역 | 단계 | 결과 | 내용 |
|---|---|---|---|
| §1 인증 | refresh → RefreshDto → AuthMapper.toTokenBundle | ✅ | TokenBundle(accessToken=<redacted>, refreshToken=<redacted>, expiresInSeconds=1800) |
| §1 인증 | biometric/register (Bearer + deviceId) | ✅ | kotlin.Unit |
| §1 인증 | social/kakao 잘못된 토큰 → AUTH_INVALID 봉투 | ✅ | AUTH_INVALID |
| §2 프로필 | GET users/me → UserMapper.toProfile | ✅ | UserProfile(id=8, name=연계검증, school=null, department=null, gpa=null, gradYear=null, jobInterests=[], tags=[], onboardingDone=false, completion=10) |
| §2 프로필 | PATCH users/me → 전체 프로필 → toProfile | ✅ | UserProfile(id=8, name=연계검증, school=건국대학교, department=컴퓨터공학부, gpa=3.8, gradYear=2027, jobInterests=[], tags=[], onboardingDone=false, completion=50) |
| §2 프로필 | PUT job-interests | ✅ | kotlin.Unit |
| §2 프로필 | PUT tags | ✅ | kotlin.Unit |
| §2 프로필 | GET users/me 반영 확인 | ✅ | UserProfile(id=8, name=연계검증, school=건국대학교, department=컴퓨터공학부, gpa=3.8, gradYear=2027, jobInterests=[JobInterest(code=backend, priority=1)], tags=[Spring, AWS, 백… |
| §3 경험 카드 | create Project | ✅ | Experience(id=32, title=CareerCompass 백엔드, startPoint=Date(date=2026-03-01), endPoint=null, details=Project(role=백엔드, techs=[Spring, AWS], summary=API 설계와 배포, l… |
| §3 경험 카드 | create Award | ✅ | Experience(id=33, title=교내 해커톤 대상, startPoint=Year(year=2025), endPoint=null, details=Award(contestName=KU 해커톤, rank=대상, organizer=건국대), createdAt=2026-12-13T12… |
| §3 경험 카드 | create Intern | ✅ | Experience(id=34, title=백엔드 인턴, startPoint=Date(date=2025-07-01), endPoint=Date(date=2025-08-01), details=Intern(company=카카오, role=백엔드, summary=결제 API), created… |
| §3 경험 카드 | create Activity | ✅ | Experience(id=35, title=멋쟁이사자처럼 14기, startPoint=Date(date=2026-03-01), endPoint=null, details=Activity(organization=멋쟁이사자처럼, role=운영진, summary=null), createdAt=… |
| §3 경험 카드 | create Certificate | ✅ | Experience(id=36, title=정보처리기사, startPoint=YearMonth(year=2026, month=6), endPoint=null, details=Certificate(issuer=한국산업인력공단), createdAt=2026-12-13T12:41:43.331… |
| §3 경험 카드 | list → 매퍼(유형별 data 키) | ✅ | CursorPage(items=[Experience(id=36, title=정보처리기사, startPoint=YearMonth(year=2026, month=6), endPoint=null, details=Certificate(issuer=한국산업인력공단), createdAt=2026-… |
| §3 경험 카드 | update(PATCH 전체 본문) | ✅ | Experience(id=32, title=CareerCompass 백엔드(수정), startPoint=Date(date=2026-03-01), endPoint=null, details=Project(role=백엔드, techs=[Spring, AWS], summary=API 설계와 배… |
| §3 경험 카드 | delete | ✅ | kotlin.Unit |
| §4 과거 지원서 | upload(multipart, 한글 파일명) | ✅ | PastApplication(id=8, label=2025 카카오 자소서, items=[PastApplicationItem(id=11, category=Aspiration, content=지원 동기는 성장입니다. 대학 시절 백엔드 서버를 개발했습니다. 입사 후 포부는 기여입니다., co… |
| §4 과거 지원서 | list {applications} | ✅ | [PastApplication(id=8, label=2025 카카오 자소서, items=[PastApplicationItem(id=11, category=Aspiration, content=지원 동기는 성장입니다. 대학 시절 백엔드 서버를 개발했습니다. 입사 후 포부는 기여입니다., c… |
| §4 과거 지원서 | 카테고리 조정 → growth | ✅ | PastApplicationItem(id=11, category=Growth, content=지원 동기는 성장입니다. 대학 시절 백엔드 서버를 개발했습니다. 입사 후 포부는 기여입니다., confident=true) |
| §4 과거 지원서 | delete | ✅ | kotlin.Unit |
| §5 게시판 | detect → BoardDetection | ✅ | BoardDetection(status=Success, preview=[BoardPreviewItem(title=[stub:NOT_A_POSTING] 2026-2학기 수강신청 일정 안내, url=http://52.78.77.205:8099/posts/8, date=2026-11-17),… |
| §5 게시판 | register → Board | ✅ | Board(id=8, url=http://52.78.77.205:8099/board, name=연계검증 게시판, type=Scholarship, cycleHours=24, isActive=true, status=Active, failCount=0, lastCollectedAt=null) |
| §5 게시판 | list {boards} → 매퍼(status 어휘) | ✅ | [Board(id=8, url=http://52.78.77.205:8099/board, name=연계검증 게시판, type=Scholarship, cycleHours=24, isActive=true, status=Active, failCount=0, lastCollectedAt=null… |
| §5 게시판 | update(PATCH) | ✅ | Board(id=8, url=http://52.78.77.205:8099/board, name=연계검증 게시판(수정), type=Scholarship, cycleHours=24, isActive=true, status=Active, failCount=0, lastCollectedAt=n… |
| §5 공고 | 수집·AI 파싱·적합도까지 기다림(최대 120초) | ✅ | CursorPage(items=[Posting(id=93, title=[stub:PARTIAL] 2026 2학기 교내 성적우수 장학생 모집, type=Scholarship, board=PostingBoardRef(id=8, name=연계검증 게시판), dueDate=null, colle… |
| §5 공고 | 모든 공고 파싱 완료까지 기다림(최대 180초) | ✅ | 0 |
| §5 공고 | 학사공지(NOT_A_POSTING)는 목록에 없다 | ✅ | [[stub:PARTIAL] 2026 2학기 교내 성적우수 장학생 모집, 2026 하반기 백엔드 신입 개발자 채용, [stub:PARTIAL] 2026 SW 아이디어 공모전 참가자 모집, 2026 데이터 엔지니어 인턴 채용, [stub:PARTIAL] 2026 지역인재 장학금 신청 안내… |
| §5 공고 | 필터 boardIds[]·types[]·minScore·unreadOnly·score_desc | ✅ | CursorPage(items=[Posting(id=93, title=[stub:PARTIAL] 2026 2학기 교내 성적우수 장학생 모집, type=Scholarship, board=PostingBoardRef(id=8, name=연계검증 게시판), dueDate=2026-12-24,… |
| §5 공고 | sort due_asc | ✅ | CursorPage(items=[Posting(id=89, title=[stub:PARTIAL] 2026 지역인재 장학금 신청 안내, type=Scholarship, board=PostingBoardRef(id=8, name=연계검증 게시판), dueDate=2026-12-24, col… |
| §5 공고 | 상세(장학) → PostingMapper | ✅ | PostingDetail(id=93, title=[stub:PARTIAL] 2026 2학기 교내 성적우수 장학생 모집, type=Scholarship, board=PostingBoardRef(id=8, name=연계검증 게시판), url=http://52.78.77.205:8099/po… |
| §5 공고 | 북마크 on/off·읽음 | ✅ | kotlin.Unit |
| §5 공고 | 상세(채용, 마감 지남·문항 2개) | ✅ | PostingDetail(id=92, title=2026 하반기 백엔드 신입 개발자 채용, type=Recruit, board=PostingBoardRef(id=8, name=연계검증 게시판), url=http://52.78.77.205:8099/posts/2, rawContent=20… |
| §6 지원서 | createDraft(채용, 파싱 문항) | ✅ | ApplicationDraft(id=10, status=Generating, items=[ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Loading, answer=null), Applicati… |
| §6 지원서 | streamEvents → item_done 수신·연결 종료로 끝 | ✅ | [ItemDone(itemId=13, answer=귀사의 2026 하반기 백엔드 신입 개발자 모집 공고에 지원하게 된 이유는 귀사가 가진 혁신적인 가치와 기술력에 깊은 인상을 받았기 때문입니다. 멋쟁이사자처럼 14기 운영진으로서 팀 프로젝트를 통해 협업과 문제 해결 능력을 키웠으며, 카… |
| §6 지원서 | createDraft 재호출 → 같은 id (#57) | ✅ | ApplicationDraft(id=10, status=Ready, items=[ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Done, answer=귀사의 2026 하반기 백엔드 신입 개발자 … |
| §6 지원서 | regenerateItem(Casual) | ✅ | ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Done, answer=멋쟁이사자처럼에서 운영진 경험을 통해 팀워크와 리더십을 배울 수 있었어요. 카카오에서 백엔드 인턴으로 일하면서 결제 API … |
| §6 지원서 | updateItemAnswer(임시 저장) | ✅ | ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Done, answer=직접 고친 답변입니다.) |
| §6 지원서 | save → saved | ✅ | ApplicationDraft(id=10, status=Saved, items=[ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Done, answer=직접 고친 답변입니다.), Applicati… |
| §6 지원서 | updateResult(pass) | ✅ | ApplicationDraft(id=10, status=Saved, items=[ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Done, answer=직접 고친 답변입니다.), Applicati… |
| §6 지원서 | getApplications {applications, nextCursor} | ✅ | ApplicationHistoryPage(applications=[ApplicationDraft(id=10, status=Saved, items=[ApplicationItem(id=13, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=… |
| §6 지원서 | createDraft(장학, items 직접 — #58, maxChars null 포함) | ✅ | ApplicationDraft(id=11, status=Generating, items=[ApplicationItem(id=15, order=1, question=지원 동기를 작성해 주세요, maxChars=500, status=Loading, answer=null), Applicati… |
| §6 지원서 | streamEvents(직접 문항) | ✅ | [ItemDone(itemId=15, answer=저는 귀사에서 성적 우수 장학생으로서 학업을 지속하고자 지원하게 되었습니다. 멋쟁이사자처럼 14기 운영진으로서의 경험을 통해 팀워크와 리더십 역량을 키웠으며, 백엔드 인턴으로 카카오에서 결제 API 개발에 참여하면서 실무적인 기술을 습득… |
| §6 지원서 | delete | ✅ | kotlin.Unit |
| §7 신규 | for-you → ForYouMapper | ✅ | ForYouFeed(topPick=ForYouRecommendation(postingId=90, section=TopPick, reasons=[적합도 97점으로 가장 높습니다]), byStrength=[ForYouRecommendation(postingId=88, section=BySt… |
| §7 신규 | roadmap/compare Peer | ✅ | RoadmapComparison(cohort=Peer, sampleSize=0, metrics=[], suggestions=[]) |
| §7 신규 | roadmap/compare Senior | ✅ | RoadmapComparison(cohort=Senior, sampleSize=0, metrics=[], suggestions=[]) |
| §7 신규 | roadmap/compare MeOnly | ✅ | RoadmapComparison(cohort=MeOnly, sampleSize=1, metrics=[RoadmapMetric(name=수상 이력, me=1.0, cohortAverage=1.0), RoadmapMetric(name=자격증, me=0.0, cohortAverage=0.0)… |
| §7 신규 | export Markdown | ✅ | StrengthExport(format=Markdown, content=# 연계검증  ## 기본 정보  - 이름: 연계검증 - 학교: 건국대학교 - 학과: 컴퓨터공학부 - 졸업 예정: 2027 - 학점: 3.80  ## 역량·관심 분야  - 희망 직무: 백엔드 개발 - 관심 태그: Sp… |
| §7 신규 | export Notion | ✅ | StrengthExport(format=Notion, content=# 연계검증  ## 기본 정보  - 이름: 연계검증 - 학교: 건국대학교 - 학과: 컴퓨터공학부 - 졸업 예정: 2027 - 학점: 3.80  ## 역량·관심 분야  - 희망 직무: 백엔드 개발 - 관심 태그: Spri… |
| §7 신규 | export Html | ✅ | StrengthExport(format=Html, content=<h1>연계검증</h1><h2>기본 정보</h2><ul><li>이름: 연계검증</li><li>학교: 건국대학교</li><li>학과: 컴퓨터공학부</li><li>졸업 예정: 2027</li><li>학점: 3.80</li></… |
| §7 신규 | export Plain | ✅ | StrengthExport(format=Plain, content=연계검증  [기본 정보]   - 이름: 연계검증   - 학교: 건국대학교   - 학과: 컴퓨터공학부   - 졸업 예정: 2027   - 학점: 3.80  [역량·관심 분야]   - 희망 직무: 백엔드 개발   - 관심 태… |
| §1 인증 | logout {refreshToken} | ✅ | kotlin.Unit |
| §1 인증 | 로그아웃한 refresh 로 재발급 → 실패 | ✅ | AUTH_INVALID |
| §2 정리 | DELETE users/me → 시험 계정·데이터 삭제 | ✅ | 200 |
| §2 정리 | 지운 계정의 토큰 → 401 | ✅ | 401 |

통과 55 / 55