# 프로젝트 상태

마지막 업데이트: 2026-10-27

## 2027-01-02 가게 이벤트 "스폰서" 표시 제거

- 이벤트 목록 카드(`DiscoverTabRow`)의 "스폰서" 칩을 없앴다. 사장님 직접 등록 이벤트는 대가 없이 게시하는데 `is_sponsored = 1`로 저장돼 모두 스폰서로 보였다.
- `isSponsored` 값은 서버·스냅샷의 게시 기간 확인과 목록 순서에 계속 쓰므로 바꾸지 않았다. Worker 배포와 D1 마이그레이션은 필요 없다.
- 빌드번호 **326**. 사용자에게 보이려면 새 iOS 빌드를 App Store에 올려야 한다.

## 2026-10-27 사장님 무료 홍보 기간 연장

- 무료 홍보 종료일을 한국 시간 **2027-06-30까지**, 유료 전환을 **2027-07-01부터**로 변경했다. 이후 요금은 이벤트 1건당 월 9,900원(부가세 포함)으로 유지한다. 자동 결제는 추가하지 않았다.
- `merchant/promotion.ts`에서 종료일·표시 문구·무료 여부를 관리한다. 랜딩/미리보기 메타/신규·재등록 폼/무료 게시 확인과 실제 서버 기간 검증이 같은 날짜를 사용하며, KST 7월 1일 00:00부터 무료 claim을 차단한다.
- 신규 무료 게시권은 2027-06-30까지이며, 사장님이 지정한 실제 행사 종료일이 더 빠르면 그 종료일을 보존한다. 기존 DB의 `end_date`·`paid_until`은 일괄 연장하지 않았다. 기존 상시 여부는 저장되어 있지 않아 실제 행사 기간과 구별할 수 없으므로, 기존 행은 확인 후 개별 재등록한다. D1 마이그레이션은 없다.
- iOS 설정 화면의 무료 기간을 수정하고 **버전 1.3 / 빌드 323**을 생성했다. macOS CI 검증과 Codemagic IPA 생성·App Store Connect 업로드가 완료됐다. 스토어 심사·출시는 아직 수행하지 않았으므로 기존 설치 앱의 설정 문구는 새 앱 업데이트 전까지 이전 날짜가 남는다.
- 최신 `origin/master` `f8eec4d` 기반 별도 worktree에서 작업했다. Worker 타입 검사, 테스트 **48개 파일/445개**, Wrangler dry-run이 통과했다. 최종 문구 보정 후 merchant 테스트 53개도 통과했다.
- 운영 Worker **`92352246-dcb1-4ebb-9dba-c466a1756ef7`** 배포 완료(`--keep-vars`). 운영 `/merchant`와 `/health` HTTP 200, 새 무료 종료일·7월 유료 전환·Naver/Kakao 로그인 링크 보존, 이전 무료 종료 문구 제거를 확인했다. 앱에서 여는 외부 등록 페이지도 반영 완료다. 공개 스냅샷 검증도 12,332개 항목/129개 part로 통과했다.
- 사용자가 커밋·푸시 후 앱 빌드 진행을 승인했다. 이 변경을 포함하는 master push의 `iOS Simulator Build`와 `Deploy Worker` 결과는 GitHub Actions에서 확인한다. 앱스토어에 배포된 상태로 간주하지 않는다.
- 구현 커밋 `40cc142`를 master에 푸시했다. Worker CI `40375691604`는 verify/migrate/deploy/smoke/snapshot 모두 성공했고 최종 운영 버전은 `e4d9579c-9b8a-46c1-a97c-740ac0c67dc2`다. iOS CI `40375691257`는 시뮬레이터 컴파일 성공 후 테스트를 진행했다.
- 앱 마케팅 버전은 사용자 지정 **1.3**, 프로젝트 빌드는 **323**이다. Codemagic 설정 스크립트의 기본 빌드번호를 자체 실행번호가 아닌 `ios-app/project.yml`에서 읽도록 수정했다. 두 설정 스크립트를 임시 폴더에서 실행해 `CURRENT_PROJECT_VERSION = 323` 생성을 확인했다. 명시적인 `APP_BUILD_NUMBER` override는 유지한다.
- iOS CI `40375691257`의 앱 컴파일과 핵심 UI 테스트 5개는 성공했지만, 기존 `NotificationInboxStoreTests`의 2026-09-10 고정 fixture가 30일 보관 기준을 지나 단위 테스트가 실패했다. 테스트 타겟에서 실행일 기준 상대 날짜와 fixture ID를 사용하도록 보정하고, 31일 전 삭제/29일 전 유지·200개 상한 검증은 보존했다. 제품 소스·앱 버전·빌드번호는 바꾸지 않았다.
- 테스트 보정 커밋 `1b140b2`의 iOS CI **`40378323718` 최종 성공**: 앱 컴파일, 단위 테스트 **114개**(알림 보관 테스트 6개 포함), 핵심 UI 테스트 **5개** 통과.
- Codemagic 설치용 `ios-testflight` 빌드 **`6adf9a534a72334e32e571a5` 최종 성공**(`0ded3a3` 기준, 4분 20초). `ParkingLotNavigator.ipa` 21.84MB를 생성했으며 publishing 로그에서 **Version 1.3 / Version code 323 / UPLOAD SUCCEEDED with no errors**를 확인했다. 후속 `1b140b2`는 테스트·문서만 변경해 앱 제품 소스는 동일하다. App Store Connect의 1.3은 제출 준비 중이며 Apple 처리 후 해당 빌드 연결·심사 제출·스토어 출시가 남아 있다.
- 기존 작업 폴더 `marketing/2026-10-pinned/`의 3개 이미지·미리보기·캡션·게시 안내와 ZIP을 갱신했다. 1080×1440 3장, 글꼴 로드·정확한 재조립·넘침 검사 오류 0건. 이전 운영 HTML은 변경 전 증거로 보존했다.

## 2026-09-16 사장님 이벤트 직접 게시 종료

- 사장님 대시보드의 게시 중 이벤트 상세에 `이벤트 내리기`를 추가했다. 버튼을 누르면 지도·목록 비노출, 재게시 불가, 사장님 요청 조기 종료의 잔여 기간 환불 불가를 안내하는 확인 팝업이 먼저 열리고 `확인하고 내리기` POST를 거쳐야 상태가 바뀐다. 처리 후에는 대시보드 첫 화면으로 돌아간다.
- 서버는 로그인 세션의 `merchantId`와 이벤트 소유자를 다시 대조하고 `source=merchant`, `status=approved`인 행만 조건부 갱신한다. 성공 시 `status=expired`, `rejection_reason=merchant_withdrawn`으로 기록하며 결제·기간·이미지·이벤트 행은 보존한다.
- status 변경은 기존 `local_events_snapshot_update` 트리거가 local section을 dirty 처리한다. 공개 D1 API에서는 즉시 제외되고 앱 정적 핀은 다음 snapshot 발행·앱 갱신 후 빠진다.
- 환불 정책에도 사장님 직접 조기 종료는 남은 기간 부분 환불이 없음을 추가하되, 법령상 의무와 회사 귀책 예외는 유지했다. D1 마이그레이션과 iOS 빌드는 필요 없고 Worker 배포가 필요하다.

## 2026-09-16 로컬 이벤트 자동 크롤러 제거

- Naver Blog 검색과 Kakao Local 매칭으로 후보를 만들던 `localEventDiscovery.ts`를 삭제하고, 매시간 `local-events` Queue 작업·관리자 `/admin/sync-local-events`·수동 GitHub workflow·전용 환경변수를 함께 제거했다.
- `local_events` 테이블과 기존 `source=naver_blog` 행은 삭제하거나 갱신하지 않는다. 공개 목록/상세 API, 정적 스냅샷, 즐겨찾기·알림, 관리자 수동 등록, 사장님 직접 등록과 Slack 알림은 그대로 유지한다.
- 계획상 하루 Queue 메시지 24개(약 72 operations), Naver 검색 최대 408회, Kakao 매칭 최대 720회를 제거한다. 스냅샷 예산 포함 Queue 최악치는 9,582 → 9,510 operations/day, 재시도 여유는 418 → 490으로 늘어난다. 실제 D1 쓰기 감소량은 배포 후 24시간 관찰이 필요하다.
- D1 마이그레이션은 없다. Worker 배포가 필요하고, Agent Office의 행사맨 역할을 `기존 이벤트 보관`으로 바꿨으므로 해당 문구 반영에는 새 iOS 빌드가 필요하다.

## 2026-09-16 사장님 이벤트 꽃 핀·대표 사진 상시 표시

- `source=merchant` 로컬 이벤트는 일반 행사 스티커와 다른 8개 꽃잎 실루엣으로 표시하고, 중앙 원형 영역에 대표 사진을 aspect-fill로 넣는다. 사진이 내려오기 전이나 등록 사진이 없는 경우에만 로컬 이벤트 글리프를 임시 표시한다.
- 사장님 이벤트는 진행 중 여부와 관계없이 `primaryImageUrl`을 지도 핀용으로 요청하며, 사진 다운로드 대기열에서도 일반 행사보다 우선한다. 기존 최상위 POI rank와 클러스터 제외 정책은 유지한다.
- 운영의 기존 `테스트` 이벤트는 공개 API 기준 `imageUrl=null`이라 실제 대표 사진을 표시할 원본이 없다. 이 행은 꽃 중앙의 대체 글리프로 표시되며, 사진이 등록된 신규 이벤트부터 중앙 사진이 나타난다.
- 같은 무사진 행이 다시 생기지 않도록 신규 사장님 이벤트 폼과 서버 검증에서 대표 이미지를 필수로 지정했다. 이미지 파일은 기존처럼 등록 시 R2에 1회 저장되므로 사진 필수화 외에 새로운 반복 조회·쓰기 경로는 없다.
- iOS 컴파일은 로컬 Windows에서 실행할 수 없어 GitHub macOS CI 또는 Codemagic 빌드와 실기기 확인이 필요하다. Worker 변경에는 D1 마이그레이션이 없으며 배포가 필요하다.

## 2026-09-16 Codemagic Publisher 예산 대기 오판 수정

- Codemagic 사전 검증 실패는 데이터 손상이 아니라 원본 Publisher가 일일 발행 Queue 예산 650건을 소진해 `publication_queue_budget`, `retryAt=2026-09-17T00:01:00Z`로 정상 대기 중인데도 릴리스 게이트가 이를 일반 장애로 처리한 것이 원인이었다.
- 검증된 기존 manifest가 있고, 오류가 정확히 `publication_queue_budget`이며, `retryAt`이 현재부터 26시간 이내의 미래인 경우에만 Codemagic 검증을 허용한다. 예상 밖 unhealthy, 만료·과도한 retryAt, 첫 manifest 부재, 빈 데이터, 파트 크기·해시·건수 불일치는 계속 실패한다.
- Worker의 복구 Cron은 quota/budget retry 기간에 D1이나 Queue를 다시 사용하지 않으면서 R2 `checkedAt`만 갱신해 스케줄러 생존을 표시한다. 기존 오류와 retryAt은 그대로 보존한다.
- 로컬 검증은 Worker 43파일/362테스트, TypeScript, 운영 CDN 13,334건/187파트/12,068,410바이트 전체 해시 검사를 통과했다. `eb0cc9f`를 master에 반영했고 GitHub Worker 배포 `35066318382`의 테스트·마이그레이션·배포·smoke·스냅샷 검증이 모두 성공했다. 운영 `checkedAt=2026-09-16T07:02:59.995Z` 전진도 확인했다. D1 신규 마이그레이션은 없으며 Codemagic 재실행만 남았다.

## 2026-09-16 Agent Office 탭·픽셀 고층 사무실 개편

- 기본 탭은 `지도 → 이벤트 → 즐겨찾기 → 사무실 → 설정` 5개다. `CalendarTabView`와 관련 모델 코드는 삭제하지 않고 숨겼으며, 홈 화면 위젯의 주간 캘린더 UI도 유지한다. 기존 `parkingnavigator://calendar` URL은 더 이상 숨은 탭을 열지 않고 이벤트 목록으로 안전하게 연결한다.
- Agent Office는 설정의 중복 진입점을 제거하고 네 번째 기본 탭으로 복구했다. 기존 7명 역할을 현재 파이프라인 용어로 정리하고 Atlas(스냅샷·CDN), Harbor(사장님 이벤트·Slack), Relay(Cron·Queue)를 추가해 10명으로 확장했다.
- 화면에 표시되는 요원 이름은 영문 내부 ID와 분리해 `총괄이·축제맨·행사맨·검증이·사진이·주차맨·게시알·스냅이·가게알·전달이`로 변경했다. 서버 활동 로그와 캐릭터 매핑은 기존 ID를 유지한다.
- OpenAI 이미지 생성으로 서울 야경 통창이 있는 고층 픽셀 사무실을 10개의 5×2 업무 포드 구조로 다시 제작했다. 기존 7명과 신규 3명도 같은 생성 시트·픽셀 밀도·조명으로 통일했다. 요원은 더 이상 통로나 가구 사이를 이동하지 않고 각자 지정 좌석에서 역할 도구를 든 채 상태·최근 작업만 갱신한다.
- 상시 탭 전환에 따른 서버 부하를 막기 위해 Agent Office 폴링을 20초 전체 80건 조회에서 60초 증분(최초 80건, 이후 최대 30건) 조회로 변경하고 클라이언트에서 ID 중복 제거 후 최근 80건을 유지한다. 방문한 탭을 메모리에 보존하더라도 실제로 사무실 탭이 선택된 동안에만 task가 살아 있고 이탈하면 즉시 취소된다.
- 탭 순서·10명 역할·전체 생성 아트 사용 단위 테스트와 캘린더 딥링크/스토어 스크린샷 UI 테스트를 갱신했다. 직전 이동형 버전의 함수 스코프 오류는 `e8678c3`에서 수정했고 GitHub macOS 빌드 단계가 성공했다. 이번 고정 좌석·통합 아트 버전은 다음 Codemagic 빌드와 실기기에서 좌석 정렬·텍스트 겹침을 확인해야 한다. Worker/D1 변경은 없다.

## 2026-09-16 Slack 데일리 보고 사장님 이벤트 상세 제거

- 매일 20:00 KST 데일리 보고의 사장님 직접 등록 항목은 당일 등록 개수만 표시한다. 개별 제목·주소·혜택·설명·쿠폰·이미지 카드는 데일리 보고에서 제거했다.
- 데일리 보고가 `local_events` 상세 행을 다시 조회하지 않고 기존 집계 쿼리의 `merchant_count`만 사용하므로 local_events 일일 scan은 2회에서 1회로 줄고 Slack 전송은 항상 1개 메시지다.
- 등록 직후 보내는 사장님 이벤트 즉시 알림은 변경하지 않아 모든 입력 정보·쿠폰 버튼·대표 이미지를 계속 전송한다. Worker 전체 43파일/361테스트와 TypeScript 검사를 통과했고 운영 Worker `906eb304-cad3-405e-97fe-82ebadbdc0c2` 배포 완료. D1 마이그레이션과 iOS 변경은 없다.

## 2026-09-15 사장님 신규 등록 Slack 즉시 알림

- 이벤트 폼 저장 직후 `waitUntil`에서 같은 `SLACK_DAILY_REPORT_WEBHOOK_URL`로 카드 메시지를 보낸다. 제목·혜택·유형·설명·매장명·주소·쿠폰 링크·기간·상태를 포함하고 HTTPS 대표 이미지가 있으면 이미지 블록으로 표시한다.
- Slack 실패는 이벤트 저장/결제 이동을 취소하지 않는다. 실패 때만 기존 `parkingnav-background` Queue가 최대 2회 재시도하고, 이벤트 ID별 비공개 R2 완료표시로 중복을 줄인다. 정상 등록은 추가 Queue/D1 없이 Slack 1회와 R2 head+write만 사용한다.
- Worker TypeScript 및 전체 43파일/361테스트 통과. 운영 Worker `93bee2ca-46fa-44ce-a1f0-6fee6959c2ab` 배포 완료. 실제 신규 등록 Slack 수신 검증은 다음 테스트 등록 때 확인한다. D1 마이그레이션과 iOS 변경은 없다.

## 2026-09-15 사장님 로컬 이벤트 상세·지도 노출 복구

- 운영의 `테스트` 이벤트는 `approved`, 좌표·`paid_until` 정상인데 `start_date=2026-09-15`, `end_date=2026-05-21`로 기간이 역전되어 앱 만료 필터에서 빠지고 있었다. 대시보드의 `상세 보기`가 연결한 `GET /merchant/event/:id` 라우트도 구현되지 않아 404가 발생했다.
- 사장님 소유 이벤트 상세 페이지를 추가했다. 승인/결제대기/검수/만료/반려 상태, 매장·주소·혜택·설명·유형·기간·이미지를 표시하고 결제대기는 등록 계속하기로 연결한다. 다른 사장님의 이벤트는 404로 보호하고 비로그인은 로그인 화면으로 보낸다.
- 새 등록은 잘못된 날짜·종료일 과거·시작/종료 역전을 서버에서 거부한다. 승인일 기준 1개월 게시 만료를 계산하고(무료 프로모션 등록은 2026-12-31까지), 날짜를 비웠거나 승인 시 이미 무효가 된 기간은 `start_date`/`end_date`에도 실제 게시 기간을 기록한다. 따라서 종료일이 없는 이벤트가 앱의 14일 fallback 때문에 조기 소멸하지 않는다.
- iOS 스냅샷 인덱스는 과거 데이터 중 `source=merchant`, 스폰서 행의 종료일이 시작일보다 앞선 경우에만 `paidUntil`을 방어적으로 사용한다. 정상적으로 종료된 이벤트는 되살리지 않는다.
- 운영 `테스트` 행은 2026-09-15~2026-12-15로 보정했고 공개 상세/반경 목록 API에서 조회됨을 확인했다. Worker `0753508a-5713-4dce-a390-1722b2b38f63` 배포 완료. Worker TypeScript와 전체 42파일/358테스트 통과. iOS 컴파일은 Windows에서 미실행이다.
- 원본 스냅샷 발행은 현재 `publication_queue_budget`, `retryAt=2026-09-16T00:01:00Z`(09:01 KST) 대기 중이다. D1 수정 트리거가 local bucket 8을 dirty 처리했으므로 한도 해제 후 우선 발행되며, 그 전에도 공개 `/api/local-events`는 정상이다.

## 2026-09-15 Slack 일일 통계 — Worker 배포 완료·첫 수신 대기

- 매일 20:00 KST에 하루 접속자와 신규 축제/박람회/공연/로컬 이벤트 수를 Slack Incoming Webhook으로 보낸다. 사장님 직접 등록(`source='merchant'`)은 가게·제목·상태·유형·기간·주소·혜택·설명·이미지를 Block Kit 카드로 모두 나눠 보낸다.
- 20:10/20:20 재시도와 비공개 R2 날짜별 완료표시로 일시 실패 복구와 중복 방지를 적용했다. 관리자 수동 시험 endpoint도 추가했다. Webhook URL은 `SLACK_DAILY_REPORT_WEBHOOK_URL` secret만 사용하며 GitHub Actions와 운영 Worker 양쪽에 등록했다(값은 문서·로그에 기록하지 않음).
- iOS `app_open`을 설치별 KST 하루 최대 1회 전송하도록 변경했다. 서버 기기 ID 없이 best-effort 일일 활성 설치 수를 세며, 기존 빌드는 여전히 앱 실행 횟수를 보내므로 새 빌드 보급 전 수치는 혼합된다.
- 한도 영향: Cron 4/5, 예약 실행 최대 +3회/일, R2 완료표시 +1 write/day, discovery 약 12,700행 일일 scan은 D1 500만 rows-read/day의 약 0.26%. 새 D1 인덱스/마이그레이션/Queue 메시지는 없다.
- Worker 전체 41파일/353테스트, TypeScript, Wrangler dry-run 통과. 새 secret 등록 후 환경변수는 62/64이며, 동일 기본값 text var 2개를 제거해 두 칸을 남긴다. 운영 Worker `5f254885-0e8d-4c01-bc9f-9c6347f20eb8`로 직접 배포했고 `/health`, 관리자 endpoint 인증 차단(무인증 401), 공개 스냅샷 13,026건/182파트 무결성을 확인했다. 첫 Slack 자동 수신과 iOS/Codemagic 컴파일은 아직 확인 전이다. [설계와 배포 절차](architecture/daily-slack-report.md).

## 2026-09-15 GitHub 정적 발행 실패 수정 — 배포 대기

- GitHub `Publish discovery static assets` 실패 원인은 원본 발행기가 `publication_queue_budget`으로 정상 대기 중인 상태를 발행기가 일반 장애로 처리한 것이었다. 2026-09-15 11:35 KST 무렵 R2 예산은 327/650이었고, 직전 검증된 CDN 릴리스(2026-09-14 15:04 KST, 12,700항목/168파트)는 계속 제공되고 있었다.
- 같은 시각 Cloudflare 최근 1시간에는 성공 293건/오류 37건이 있었고, 확인한 예약 실행 오류의 outcome은 `exceededCpu`였다. 매분 한 invocation에서 Queue dispatch·실시간 주차·스냅샷 복구를 함께 시작하던 구조를 세 개 Cron으로 분리했다: dispatch `* * * * *`, 실시간 `*/4 * * * *`, 스냅샷 복구 `2-57/5 * * * *`.
- 실시간 주차는 4개 shard를 약 16분에 한 번씩 순회한다. 짧은 변경 묶음은 마지막 스캔과 publish를 같은 Queue 메시지에서 끝내 불필요한 메시지 1개를 줄인다. 신규 발행 메시지 상한은 650/UTC일을 유지한다.
- 정적 발행기는 유효한 기존 CDN 릴리스가 있고 `publication_queue_budget`의 미래 `retryAt`이 확인되는 경우에만 성공적인 defer/no-op으로 끝낸다. 최초 릴리스 없음, 기한이 지난 retry, 다른 unhealthy/stale/손상은 계속 실패한다.
- 당시 로컬 검증: Worker 40파일/348테스트, 정적 발행기 12테스트, TypeScript, Wrangler dry-run 통과. 이 수정 자체의 D1 마이그레이션 및 iOS 변경은 없었다. 이후 같은 작업 트리에 Slack 통계용 iOS 변경이 추가됐다. **코드·workflow는 아직 커밋/푸시/Worker 운영 배포 전**이며 배포 후 30~60분 예약 실행과 CDN 갱신을 관찰해야 한다.

## 2026-09-13 지도 로딩 정리·주차 15분 갱신

- `dba5824` master 반영: 행사 기준 시간은 설정 최하단으로 이동(디스크에서 복원, 설정 진입만으로 네트워크 요청 없음). 행사 전용 지도 이동의 650ms 대기/로컬 조회·핀 재렌더 로딩 배지 제거. 최초 로딩과 주차 조회 표시는 유지.
- 주차 자동 조회는 45초 → 15분. 같은 viewport의 성공 결과를 메모리에 재사용하고 레이어 재활성화 시 복원, 새 지역은 별도 조회, 복귀 시 만료된 결과 갱신. 서버 원본 수집 주기는 변경하지 않았다. 이동·검색·재시도 등 추가 Worker 요청은 여전히 존재한다.
- GitHub iOS `34734529664` 컴파일·단위 99개·핵심 UI 5개 성공(실패 0). 새 상태 복원/네트워크 없음/15분 캐시·지역 이동·복귀 테스트 포함.
- 사용자 실행 Codemagic `6aa61390575175d30a784476`은 앱 컴파일 전 `Publisher unhealthy or not checked in 15 minutes`로 중단. 원본 status는 healthy/pending=false였지만 CDN status는 02:11 UTC에 머물러 있었다. 예약 workflow는 active이나 당시 schedule 실행 기록 없음. 검증을 우회하지 않고 `workflow_dispatch` 발행 `34734853630` 성공 후 CDN checkedAt 03:11:09 UTC/pending=false 및 전체 무결성 검증을 복구했다.
- [Codemagic 재빌드](https://codemagic.io/app/69dcadd54a91cff993cba997/build/6aa6148a79e7d0f1a951524e)에서 `dba5824` checkout, 행사 전체 검증/백엔드 테스트/서명/IPA 아카이브 성공. **TestFlight 1.0 (264)** 2026-09-13 12:16:25 KST `UPLOAD SUCCEEDED with no errors` 확인. Apple 처리 완료·실기기 설치는 미확인, App Store 공개 제출 없음. Worker/D1 코드 변경·재배포 없음(CDN 파일만 재발행).

## 2026-09-13 도메인 없는 혼합 CDN — 첫 정적 배포 완료

- 사용자 선택: 도메인 구매 없이 행사 파일은 Workers Static Assets, 실시간 주차는 기존 Worker 유지. 비공개 R2 공개/유료 전환 없음.
- `parking-lot-navigator-data.parkingnav.workers.dev/discovery/v1` 첫 발행 `6f3195de-cc89-490f-af6c-5f69fd6308a8`. 12,669항목/167파트/11,500,570바이트 전체 HTTP 무결성 검증 통과, 내부 catalog/예산/checkpoint 경로 404.
- 새 발행기 안전 테스트 10개 통과. 5분 변경 검사 + 10분 상태 heartbeat의 GitHub workflow 추가(예약 지연 가능). 새로운 파일만 원본 Worker에서 읽고, 기존 파일은 CDN 재사용. 현재/직전 파일을 검증 후 함께 배포하며 실패 시 기존 배포 유지. `2f629c8`은 상태만 갱신하는 배포에서도 직전 버전을 유지한다.
- `c7c6db5` master 반영. GitHub iOS #471(`34731831673`) 새 CDN 주소 빌드·단위 93개/핵심 UI 5개 성공(0 skip). 정적 발행 `34732360377`에서 CI 토큰을 통한 실제 업로드/전체 CDN 검증 성공, `34732576669`도 성공. 실제 `schedule` 이벤트 첫 실행은 아직 관찰하지 않았고 5분 SLA는 없다. TestFlight 261은 기존 주소 사용.
- 원본 수집 보완 `5b14953` 운영 배포 완료(Worker #206 `34732360458`, 버전 `b18baa1c-5f33-4ca3-8120-a7687c774cf2`): 3사이트/시간으로 130소스 44시간 순회, city cache 500/5,000 제한 제거(1,000개씩 EOF까지), 후보 탈락/대표 좌표 및 IFEZ 누락 필드 진단을 비공개 R2에 기록. Worker 40파일/347테스트와 TypeScript 통과. Queue 발행 예산 650개로 조정, 최악 추산 9,582 ops/일(재시도 별도). 실제 24시간 사용량과 수집 결과 관찰은 남는다.
- IFEZ 다중 페이지 순회와 공식 주최/행사장 소스 확장은 여전히 미완료다. 전체 행사 누락이 해결됐다고 볼 수 없다. [설계와 후속 작업](architecture/discovery-static-assets.md).
- [TestFlight 1.0 (262)](https://codemagic.io/app/69dcadd54a91cff993cba997/build/6aa6064246a9217e0be65e14) 2026-09-13 11:16:59 KST `UPLOAD SUCCEEDED with no errors` 확인. CDN 전체 파일 사전 검증/백엔드 테스트/아카이브 성공 후 업로드. Apple 처리 완료·실기기 설치는 미확인, App Store 공개 제출 없음.

## 2026-09-13 09:00 재개 — 변경 기반 부분 발행

- 첫 완성 데이터 발행·전체 검증 완료: `9f2f03cd-e632-42e2-9696-a2a63f8cee12`, 공개 항목 12,669개 / 167파일 / 11,500,812바이트. 미처리 변경 조회 0개, 내부 catalog/build/예산 경로 모두 HTTP 404. 최신 Worker `3a8608d7-163c-481b-8a64-ec151d0ae9e3`.
- 최종 로컬 검증: Worker 39파일/340테스트, 공통 backend 23파일/73테스트, TypeScript 통과. [Codemagic iOS 검증](https://codemagic.io/app/69dcadd54a91cff993cba997/build/6aa5f316e44a8c826652cc81)에서 컴파일 및 TEST SUCCEEDED 확인. 실제 공개 데이터 상세/즐겨찾기를 포함한 핵심 UI 5개 모두 통과(0 skip).
- `a02eecf`를 master 반영하고 GitHub Deploy Worker #204(검사→마이그레이션→배포→전체 데이터 확인) 성공. [TestFlight 1.0 (261)](https://codemagic.io/app/69dcadd54a91cff993cba997/build/6aa5f6aca5e9a8fc17c21dad)는 10:10 KST `UPLOAD SUCCEEDED with no errors`. Apple 처리 완료/실기기 설치는 미확인, App Store 공개 제출 없음.
- 별도 GitHub iOS #469는 남아 있던 `api.example.com` 때문에 실제 행사 목록 assertion 실패. `1a7892e`로 운영 주소를 적용하고 별도 스크린샷 테스트를 일반 CI에서 제외했다. 앱 코드는 TestFlight 빌드와 동일하며 [#470 재검증](https://github.com/sangminbis9/parking-lot-navigator/actions/runs/34729980329)에서도 핵심 UI 5개 모두 통과했다.
- 일일 전체 발행을 고정 묶음 변경 추적으로 전환. D1 0032 원격 적용 완료. 09:22 실제 Worker 행 읽기/묶음 발행 전진, 09:46 이후 최초 완성 manifest 공개 확인.
- 최초 검증 버전 이후 자동 부분 발행 revision 155(`ffe48d8f-3d56-4d11-9b2b-045ddb536fff`, 10:01:56 KST)도 167파일/12,669항목/11,500,570바이트 전체 검사 통과. 10:17 발행기 healthy=true/pending=false 확인.
- 일반 행사 변경 합치기 2분, 지역/사장님 행사 우선 처리, 미처리 변경은 별도 5분 Cron으로 복구. Queue 신규 발행 메시지 650/UTC일 예산 및 한도 초과 대기. 삭제/비공개·중복/동시 변경·실패 시 이전 데이터 보존.
- 실시간 주차 조회는 R2 공유 캐시로 전환. 정상 수집 결과를 legacy D1 쓰기보다 먼저 발행해 D1 한도 장애와 분리했다. 공급자별 실패 격리/기존 핀 보존 및 양쪽 저장 경로 장애 주입 테스트 통과. iOS는 활성 관련 화면에서 행사 버전 60초, 지도 주차 레이어는 현재 영역 45초 확인.
- 배포 workflow의 강제 수집 워밍업/넓은 D1 smoke 제거. 세부 계약과 비용은 [운영 문서](architecture/discovery-snapshots.md) 참조. 아래 일일 설계 기록은 이전 이력이다.

## 2026-09-13 행사 스냅샷 전환 (Worker 배포 / 첫 발행은 D1 한도로 차단)

- D1 읽기 한도 장애 대응: 일일 R2 스냅샷 생성, 공개 파일 API, 앱 디스크 저장·로컬 공간 조회를 구현했다. 주차 실시간 경로는 유지한다.
- Worker 38개 파일 / 328개 테스트 및 TypeScript 검사 통과. Codemagic에서 iOS 컴파일·단위 테스트 92개 통과. 핵심 UI 테스트 4개 통과, 실제 행사 목록이 필요한 상세/즐겨찾기 1개 skip. 실기기·운영 데이터 검증은 남았다.
- Wrangler dry-run 번들 검사 통과. 오래된 무시된 JS 생성물 2개를 `tmp/stale-source-js-backup-20260913/`에 보존하고, TS를 가리는 생성물이 있으면 배포를 차단하는 검사 추가.
- R2 `discovery-snapshots` 생성(APAC, Standard, 비공개) 및 Worker `7e4f6977-9822-4c2d-85ea-1534ff072c53` 배포 완료. 사용자 승인으로 기존 Worker 파일 전달 주소를 우선 사용한다. R2 커스텀 도메인은 설정하지 않았다.
- 상세 동작/위험/배포 순서: [행사 스냅샷 운영 문서](architecture/discovery-snapshots.md).
- 배포 준비: 사용자 커밋·푸시 승인 후 `codex/discovery-snapshot-rollout`에서 검증한다. TestFlight workflow에 전체 운영 스냅샷 해시/크기/건수/48시간 신선도 검사를 추가했다. 시뮬레이터 미존재 시 테스트를 성공으로 건너뛰지 않는다. Cloudflare CLI 재인증 완료(AI·tail 추가 권한 제외).
- 구현 `301145c`, CI/문서 `af9f391`을 검증 브랜치에 푸시했다. `master`는 변경하지 않았다. [Codemagic 시뮬레이터 빌드](https://codemagic.io/app/69dcadd54a91cff993cba997/build/6aa57dd96c12c2db73677831) 성공 (`TEST SUCCEEDED`). 별도 캡처 도구인 AppStoreScreenshotTests는 다음 일반 CI부터 제외한다.
- 01:45 KST Queue에서 첫 발행 요청. 버전 `f423b5e1-d0b8-48e7-9ffa-30ef27b6bc22`는 128개/1파일 처리 후 D1 무료 일일 읽기 한도 초과로 실패했다(재시도 로그 확인). 미완성 manifest는 공개하지 않았다. `/health` 200, 공개 manifest 503 + no-store, 내부 build.json 경로 404 검증. TestFlight 업로드는 보류했다. CLI 한 행 조회 성공만으로 Worker D1 한도 해제를 판단하면 안 된다.
- 09:00 KST 한도 초기화 이후 재발행 및 전체 파일 검증 필요. 배포된 기존 일정은 10:07 자동 시작, 10:17/10:37 복구 확인이다. 성공을 확인한 후 master 반영/기존 CI 및 TestFlight를 진행한다. 유료 플랜 변경은 하지 않았다.

## 프로젝트

- 앱: Parking_Lot_Navigator
- 저장소: `sangminbis9/parking-lot-navigator`
- 메인 브랜치: `master`
- 로컬 경로: `C:\Users\sangm\OneDrive\문서\Coding\parking-lot-navigator`
- 프로덕션 Worker: `https://parking-lot-navigator-api.parkingnav.workers.dev`

## 구성 요소

- `backend`: TypeScript + Fastify API/provider/랭킹 로직.
- `worker-backend`: Cloudflare Workers + Hono 프로덕션 API.
- `ios-app`: Kakao Maps 를 사용하는 SwiftUI 앱.
- `shared-types`: 공유 TypeScript API/도메인 타입.

## 런타임

- 프로덕션 API 는 Cloudflare Worker 백엔드이다.
- Railway 는 더 이상 사용하지 않는다.
- Worker D1 바인딩: `DB`
- D1 데이터베이스: `parking-lot-navigator`
- D1 데이터베이스 id: `31c04846-57d5-4e38-82b6-2d7b3a0dfbee`
- Worker cron은 dispatcher `* * * * *`, 실시간 주차 `*/4 * * * *`, 스냅샷 복구 `2-57/5 * * * *`, Slack 보고 `0,10,20 11 * * *`의 4개다. 나머지 작업은 dispatcher가 분 가드에 따라 Queue로 보낸다. 자동 로컬 이벤트 크롤링 작업은 없다.

## 시크릿

repo 문서나 채팅 요약에 실제 API 키나 admin 토큰을 적지 않는다.

필요한 프로덕션 secret 이름:

- `KAKAO_REST_API_KEY`
- `KAKAO_CLIENT_SECRET` (Kakao Login client secret, OAuth)
- `NAVER_CLIENT_ID`, `NAVER_CLIENT_SECRET` (Naver Login + 블로그/로컬 검색)
- `SEOUL_OPEN_DATA_KEY`
- `SEOUL_SEONGDONG_IOT_KEY` 별도 사용 시; 아니면 서울 키 fallback 존재.
- `SEOUL_HANGANG_PARKING_KEY` 별도 사용 시; 아니면 서울 키 fallback 존재.
- `PUBLIC_DATA_SERVICE_KEY`
- `CULTURE_PORTAL_API_KEY` 선택; 해당하는 경우 문화포털용으로 `PUBLIC_DATA_SERVICE_KEY` 로 폴백.
- `KOPIS_API_KEY`
- `KCISA_428_API_KEY`
- `KCISA_196_API_KEY`
- `SYNC_ADMIN_TOKEN`
- `MERCHANT_SESSION_SECRET` (머천트 세션 쿠키용 HS256 JWT 서명 키)
- `TOSS_SECRET_KEY` (Toss Payments 위젯 secret key; `TOSS_CLIENT_KEY` 는 `wrangler.toml` vars 에 위치)
- Cloudflare/GitHub Actions deploy secret

deploy CI 는 `wrangler versions secret put` 을 사용해 여러 secret 을 하나의 새 Worker 버전에 stage 한 뒤 최종 `wrangler deploy` 단계에서 함께 적용한다.

## 현재 Provider 구조

제품은 이제 축제/이벤트 발견 우선이며, 주차는 선택한 목적지 방문을 위한 실용적 보조 레이어이다.

메인 발견 흐름:

1. 사용자가 로컬 축제/이벤트 콘텐츠를 중심으로 앱을 연다.
2. 앱은 축제/이벤트 레이어, 발견 목록, 검색, 상세, 인앱 지도 포커스를 보여준다.
3. 사용자가 이벤트/축제를 고르면, 앱은 그것을 목적지로 설정할 수 있다.
4. 주변 주차 추천과 실시간 주차가 그 목적지 방문을 돕는다.

주차 추천 흐름:

1. 사용자가 목적지를 검색한다.
2. 앱이 목적지 주변 주차 API 를 호출한다.
3. provider 들이 후보를 병합/중복제거/랭킹한다.
4. 목적지 자체가 주차장일 때 목적지 주차 후보는 계속 우선되어야 한다.

실시간 지도 레이어:

- iOS 실시간 토글은 기본값이 꺼짐이다.
- 켜면 새 앱은 현재 지도 영역의 실시간 핀을 Worker/R2 공유 캐시에서 읽는다(활성 화면 45초 확인).
- 기존 D1 `realtime_parking_status`는 구형/클러스터 경로와의 호환을 위해 유지한다. 새 핀 API 요청은 D1을 조회하지 않는다.
- 기존 분 단위 shard 수집 스케줄에서 정상 공급자별 R2 파일을 갱신한다. 수집 실패 시 이전 위치를 보존하고 오래된 잔여면수는 unknown으로 표시한다.

이벤트/축제 발견 레이어:

- 지도는 "이벤트" 라는 사용자 노출 토글 하나를 노출한다.
- 그 단일 토글은 기존 공공 데이터, 서울 열린데이터, TourAPI, 문화포털, KOPIS, KCISA provider 의 모든 축제/이벤트 핀을 보여준다.
- API/source 별 스위치는 지도 UI 에 표시하지 않는다.
- 이벤트 탭은 내부적으로 카테고리/source 인식 필터링을 여전히 지원하지만, 사용자 노출 필터는 이벤트 종류 중심이다.
- 이벤트 탭은 이벤트 탭이 선택될 때만 발견 데이터를 로드한다.
- 이벤트 탭을 떠나면 진행 중인 로딩을 취소하고 정리를 잠깐 미뤄 탭 전환이 반응성을 유지하게 한다.
- 이벤트 탭은 처음에 20개 행을 렌더링하고, 사용자가 바닥까지 스크롤하면 20개를 더 로드한다.
- 지도 이벤트 핀과 이벤트 탭 행은 이제 동일한 이벤트 상세 + 주변 주차 추천 화면을 연다.
- 이벤트 추천 화면은 랭킹 전에 일반 주변 주차와 실시간 주차를 병합한다.
- 실시간 주차가 실패해도 일반 주변 주차가 성공하면 추천 화면은 여전히 동작한다.
- 이벤트 상세 화면은 현재 가용한 모든 필드를 보여준다: 설명, 날짜, 장소, 주소, 가격, 지역, source, source URL, 갱신 타임스탬프, 이미지, 태그.
- 일부 상위 API 는 긴 설명이 빈약하거나 없다. 설명이 없을 때 앱은 제목, 날짜, 장소, 종류, 가격, source 로부터 생성한 요약을 표시한다.

주요 주차 provider:

- 서울 실시간: `GetParkingInfo`
- 서울 메타데이터: `GetParkInfo`
- 서울 보조:
  - 성동 IoT 공유 주차 provider
  - `TbParkingInfoView` 를 사용하는 한강 주차 provider
- 대전 실시간
- 대구 수성 실시간
- KAC 공항 실시간
- 인천공항 실시간
- 전국 정적 D1 데이터
- TS Korea
- Kakao Local PK6 fallback

주요 발견 provider:

- data.go.kr / KTO TourAPI 를 통한 TourAPI 축제 provider.
- data.go.kr 을 통한 전국 문화축제 표준 데이터.
- 서울 열린데이터 문화행사.
- 문화포털 "한눈에보는문화정보" / 공공 문화정보.
- KOPIS 공연 목록.
- KCISA Culture API id 428 / 196 (source id `kcisa_428` / `kcisa_196`) — 2026-08-31에
  비활성화. Worker의 fetch가 `api.kcisa.kr`에 닿지 못한다(`530 error code: 1016`).

## 로컬 이벤트 (축제와 별개 도메인)

- 로컬 이벤트는 D1 테이블 `local_events` 에 있다. 식당/카페/상점 할인, 무료 제공, 팝업, 한정 메뉴, 오픈 이벤트를 나타낸다.
- 프로덕션 발견은 두-패스(two-pass) 구조로 Naver Open API + Kakao Local Keyword 를 사용한다:
  1. **Phase 1** — 85개 지역 중심에 걸쳐 21개 이벤트형 키워드로 Naver 블로그/카페/뉴스 전체 수집. Kakao 호출 없음. `chunkIndex` 로 키워드 순서를 회전해 매 cron 호출마다 다른 키워드를 우선 처리한다.
  2. **Phase 2** — 수집된 후보를 `(지역명:정규화된 매장명)` 키로 dedup 후 Kakao Local Keyword Search 1회. 같은 매장 다수 게시물이 있어도 Kakao 조회는 1회만 소비한다.
  3. Kakao place id 로 최종 중복 제거. `end_date` 가 없는 이벤트도 점수가 임계값을 넘으면 approved 가능. `end_date` 가 어제 이전인 이벤트는 API 응답에서 제외.
- 2026-09-16부터 Naver/Kakao 자동 후보 수집은 중단됐다. 기존 수집 행은 보존하고 신규 이벤트는 사장님 등록·관리자 입력·사용자 제보 경로만 사용한다.
- 상태 값: `pending`, `pending_payment`, `approved`, `rejected`, `expired`.
- 공개 API (`/api/local-events`) 는 `status = 'approved'` 이고 `(is_sponsored = 0 OR paid_until > now)` 인 행만 제공한다. pending 및 미결제 머천트 이벤트는 제외된다.

### Agent Office (LLM head 리뷰)

- `agent_activity` D1 테이블은 인앱 Agent Office 화면을 위해 scout/orion/echo agent 행동을 로깅한다.
- head agent `orion` 은 Cloudflare Workers AI (`@cf/meta/llama-3.3-70b-instruct-fp8-fast`) 에서 실행되며, 후보마다 한국어 근거와 함께 `approve / pending / reject` 판정을 낸다.
- Workers AI 는 `wrangler.toml` 에 `[ai] binding = "AI"` 로 바인딩된다. 외부 API 키는 필요 없다.
- sync 호출은 `scout.found` 를 로깅하고, head 리뷰 호출은 `orion.validate` 를 로깅한다(판정이 `approve` 면 `echo.post` 도).
- `GET /agent-office/activity` 는 최근 활동 피드를 노출한다. iOS AgentOffice scene 이 실시간 LLM 말풍선을 위해 이를 읽는다.

## 머천트 / 유료 이벤트 등록

- 머천트 가입 랜딩: `https://parking-lot-navigator-api.parkingnav.workers.dev/merchant`.
- 인증: Naver Login OAuth 와 Kakao Login OAuth. 세션은 HttpOnly Secure SameSite=Lax 쿠키 안의 HS256 JWT 이며 `MERCHANT_SESSION_SECRET` 으로 서명된다. CSRF state 쿠키가 OAuth 콜백을 보호한다.
- 이벤트 폼: 제목, 설명, 혜택, 이벤트 종류, 매장명, 주소(Kakao 지오코딩, 키워드 폴백), 시작/종료일, 이미지(R2 버킷 `merchant-images` 에 직접 업로드, 최대 5 MB jpeg/png/webp, 업로드 전 클라이언트에서 최대 1600px / 품질 0.85 로 압축).
- R2 이미지 제공: `GET /merchant/images/:key` 가 immutable 캐시 헤더로 R2 에서 스트리밍한다.
- 가격: 이벤트당 월 `EVENT_PRICE_KRW = 9900`, `EVENT_DURATION_MONTHS = 1`. `paid_until = startDate + 1 month`. 무료 프로모션 등록은 `paid_until = 2026-12-31`.
- 연장/재등록: 게시가 끝난 이벤트(`paid_until` 경과·관리자 숨김 `rejected`·사장님 종료 `expired`)는 대시보드·상세에서 `연장/재등록`을 누르면 `/merchant/event/:id/renew`에서 기존 내용이 채워진 폼으로 열린다. 제출하면 같은 행을 `pending_payment`로 되돌리고 `/pay`로 보낸다(새 행을 만들지 않는다, 이미지·주소는 바뀐 경우에만 다시 올리거나 지오코딩). Toss `orderId`는 결제마다 달라야 해서 `<eventId>_<시각>` 형식이고 success 콜백은 접두사로 대조한다. 2027-01-01부터는 `MERCHANT_LAUNCH_PROMO_FREE=false` + Toss live 키로 전환해야 결제 위젯이 뜬다.
- 결제 통합: Toss Payments **결제위젯 v2** (`https://js.tosspayments.com/v2/standard`).
  - 테스트 키(현재): `wrangler.toml` 의 `TOSS_CLIENT_KEY = test_gck_docs_...`, wrangler secret 의 `TOSS_SECRET_KEY = test_gsk_docs_...`.
  - 프로덕션 키는 "API 개별 연동 키" 가 아니라 **결제위젯 연동 키** 계열(`live_gck_...` / `live_gsk_...`)이어야 한다.
- 결제 흐름: 폼 제출 시 `pending_payment` 행 생성 → `/merchant/event/:id/pay` 에서 Toss 위젯 렌더링 → 성공 콜백이 `/merchant/event/:id/payment/success` 에 도달, orderId/금액 검증, `confirmTossPayment` 호출, 이후 `markEventApproved` 가 상태를 `approved` 로 전환.
- iOS link-out: 설정 화면에 "내 가게 이벤트 등록" 카드가 있어 Safari 로 `/merchant` 를 연다 (App Store 가이드라인 3.1.3(b) B2B 예외로 Apple IAP 회피 — 인앱 구매 프롬프트 없음).
- 머천트 웹 페이지 스타일: 앱 기본 테마(허니 옐로)의 `FestivalDesign` 팔레트를 CSS 변수(`--festival-*`)로 옮겨 적용 (`worker-backend/src/merchant/pages.ts` 의 `baseStyle`). 네이버/카카오 로그인 버튼은 각 브랜드 색 유지.
- 약관/정책 동의: 랜딩에는 "시작하면 동의 간주" 안내, 이벤트 등록 폼에는 **필수 동의 체크박스**(`agree_legal`, 클라이언트 `required` + `POST /merchant/event/new` 서버 검증). 이용약관/개인정보처리방침/환불·취소 정책은 기존 `/legal/*` 라우트를 네이티브 `<dialog>` + iframe 팝업으로 재사용한다 (`showModal` 미지원 브라우저는 새 탭 폴백).

## Cloudflare 리소스

- D1 바인딩: `DB` (`parking-lot-navigator`, id `31c04846-57d5-4e38-82b6-2d7b3a0dfbee`).
- R2 바인딩: `MERCHANT_IMAGES` (버킷 `merchant-images`).
- Worker 트리거 (2026-09-16 코드 기준). 계정당 cron trigger 5개 중 4개를 사용한다.

  | cron | 하는 일 |
  | --- | --- |
  | `* * * * *` | Queue dispatcher. discovery·backfill·프로그램·알림·에이전트·공식 행사 수집 작업을 분 가드로 배분 |
  | `*/4 * * * *` | 실시간 주차 shard 직접 갱신 |
  | `2-57/5 * * * *` | 스냅샷 발행 복구 |
  | `0,10,20 11 * * *` | 20:00 KST Slack 일일 보고 및 실패 재시도 |

  회차 상한은 요금·지오코딩·사진 모두 45건이다(2026-08-18 상향, `wrangler.toml`의
  `FEE_BACKFILL_MAX_ITEMS`/`GEOCODE_BACKFILL_MAX_LOOKUPS`/`IMAGE_BACKFILL_MAX_ITEMS`).
  항목당 외부 fetch 1건이므로 invocation당 subrequest 50건 안에 들어온다.

  예전에는 `*/20`에서 태깅이 매 회차 돌고 backfill 하나가 같은 invocation에 얹혔다. CPU 10ms와 subrequest 50건을 둘이 나눠 써서 backfill이 회차당 4건 남짓만 처리하고 죽었다(실측 2026-08-18: 지오코딩 88건/일, 사진 90건/일 — 설계치의 12~15%). 지금은 한 invocation에 한 작업만 두고 주기를 5분으로 당겨, 각 작업이 예전과 같은 하루 72회를 돌되 매 회차 예산을 통째로 쓴다. cron trigger 개수는 그대로 5개다. 상세는 `docs/operations/worker-limits.md`.
- D1 한도: **2026-09-01부터 무료 한도(하루 5,000,000행 읽기 / 100,000행 쓰기)가 강제된다.**
  - 읽기는 해결됐다. 2026-08-18 실측 5,049만행이었고 원인은 인덱스 없는 상관 서브쿼리와
    정리되지 않은 `sync_runs`였다. `0021_hot_query_indexes.sql`, `0027_d1_read_budget_indexes.sql`,
    pipelineStats 집계 통합을 거쳐 2026-08-28 실측은 상위 10개 합계 135만행/일(한도의 27%)이다.
  - 쓰기는 아직 미해결이다. `0027` 배포 후 만 하루가 지난 2026-08-29 실측으로 상위 10개
    합계 474,322행/일, 한도의 4.7배였다. `realtime_parking_status` upsert 하나가 343,553행(72%)이고
    `discovery_items`는 인덱스 정리로 158,788 → 97,494행이 됐다.
    같은 날 `0028_realtime_parking_write_budget.sql`(`(last_seen_at)` 인덱스 삭제)과
    realtime upsert의 `SET`에서 `lat`/`lng` 제거를 합쳐 realtime 쪽을 행당 3행 → 1행,
    346,055 → 115,349행/일로 줄였다. sync 주기(3분)와 prune 계약은 그대로다.
    예상 합계는 약 243,616행/일로 **여전히 한도의 2.4배**이고, 다음 대상은
    `discovery_items` upsert 97,494행이다.
  - 상세는 `docs/operations/worker-limits.md`의 "D1 행 읽기 예산" / "D1 행 쓰기 예산".
- Workers AI 바인딩: `AI` (`orion` head agent 및 LLM 태깅 사용).

## 현재 iOS UX/브랜드

- 이벤트/축제 경험이 주된 화면이며, 실시간 주차는 토글/보조 레이어로 남는다.
- 티켓 모양의 축제 마스코트가 앱의 메인 캐릭터 방향이다.
- 마스코트 에셋은 `ios-app/Resources/Assets.xcassets` 에 있다:
  - `FestivalMascotMain`
  - `FestivalMascotIcon`
  - `FestivalMascotJump`
  - `FestivalMascotGuide`
  - `FestivalMascotNight`
  - `FestivalMascotConcept`
- SwiftUI 지도/발견 UI 는 이제 검색, 목록, 빈 상태, 상세 이미지, 도우미/팁 화면 전반에서 마스코트와 더 따뜻한 축제 팔레트를 사용한다.
- Figma 리디자인 참조: `Festival-Event-App-Redesign`.
- 테마 시스템: 설정 → 테마에서 6종 선택 — 허니 옐로(기본)/피치 코랄/민트 그린/스카이 블루/라벤더/**크레파스**. `FestivalTheme`(enum, UserDefaults `festivalTheme` 영속) + `FestivalThemePalette`(12색) + `FestivalDesign`(static 토큰 accessor) 구조이며, 컴포넌트는 색/radius/도형/폰트를 모두 토큰으로 참조한다.
- 크레파스 테마는 `isHandDrawn` 분기로 **룩 전체**가 손그림으로 바뀐다: ① 번들된 개구쟁이체(Gaegu, OFL — `Resources/Fonts/`, `Font.festival`/`FestivalDesign.uiFont` 토큰 264곳) ② 카드 왁스 이중 스트로크 + 오프셋 스티커 그림자(`FestivalCardBackground`) ③ 컨트롤/칩 손그림 외곽선(`FestivalDesign.controlShape`/`chipShape`, `RoughRoundedRectangle`) ④ 종이 알갱이 + 사선 크레용 해칭 질감(`PaperTexture`, 루트 `paperGrainOverlay()`) ⑤ 네비/탭바·지도 마커 라벨 손글씨. 다른 테마는 비분기 경로라 시각적 영향이 없다. 핵심 파일: `Core/DesignSystem/FestivalDesign.swift`, `Core/DesignSystem/HandDrawnStyle.swift`.
- 탭 바 순서는 `지도 → 이벤트 → 즐겨찾기 → 사무실 → 설정` (5개 탭)이다. 기존 캘린더 화면 구현은 소스에 보존하지만 기본 탭에서는 숨기며, 캘린더 형태의 Large 홈 위젯은 유지한다.
- 캘린더와 위젯이 사용하는 공유 필터 축: 지역(시·도), 거리 반경(10/20/50km/무제한), 태그/장르, 진행 상태(진행중/예정). 필터 상태는 App Group `UserDefaults` 에 영속되어 두 화면이 함께 사용한다.

## 캘린더 + 위젯 아키텍처

- 보존된 캘린더 화면과 위젯 캐시는 `/api/festivals` 응답을 `upcomingWithinDays=90`으로 받아 날짜 버킷으로 정리한다. 기본 탭에서는 캘린더 화면을 만들지 않으며 위젯 동기화와 Large 위젯의 주간 캘린더 표현만 계속 제공한다.
- iOS 홈 화면 **Medium 위젯** `UpcomingFestivalsWidget` 가 다가오는 축제 3개를 카드 형태로 노출한다. 위젯은 네트워크를 직접 호출하지 않고 App Group container 의 `widget_festivals.json` 캐시만 읽는다.
- `FestivalSyncService` (앱 본체) 가 cold start, foreground 진입, 필터 변경 시 `/api/festivals` 를 호출 → 필터 적용 → 상위 ~20개를 `SharedFestivalCache` 에 저장 → `WidgetCenter.shared.reloadTimelines(ofKind: "UpcomingFestivalsWidget")` 를 호출한다.
- App Group ID 는 기존 메인 앱이 쓰던 `group.com.sangminbis9.ParkingLotNavigator` 를 재사용한다. 위젯 entitlements 도 동일한 그룹을 참조한다.
- 위젯 extension Bundle ID: `com.sangminbis9.ParkingLotNavigator.UpcomingFestivalsWidget` (project.yml 에서 `$(APP_BUNDLE_ID).UpcomingFestivalsWidget` 으로 inline 파생).
- 위젯 target sources: `Integrations/WidgetKit`, `Core/Models`, `Core/Storage`, `Core/DesignSystem` (위젯 target 에는 `Core/Logging` 미포함 — `SharedFestivalCache` 는 silent `try?` 실패).
- iOS deployment target 16.0 호환을 위해 `containerBackground(_:for: .widget)` 은 iOS 17+ 분기로 처리.
- EventKit 연동(축제 → 기본 캘린더 추가)은 v1.1 로 deferred. v1 에서는 NSCalendarsUsageDescription 미도입.

## 알림 (로컬 알림, 서버 푸시 없음)

- 알림은 전부 **로컬 알림**(`UNUserNotificationCenter`)이다. APNs/서버 푸시 인프라는 없다.
- 설정 → "알림"(`NotificationSettingsView`)에서 축제/로컬 이벤트 알림을 **각각 별도 섹션**으로 커스터마이즈한다: 마스터 on/off, 카테고리 다중 선택, 지역(시·도)/반경(10/20/50km), 축제 한정 "저장한 축제 리마인더" 시점(당일/1·3·7일 전)·시각, 공통 방해 금지 시간·하루 최대 알림 수.
- 설정값은 App Group `UserDefaults` 키 `notificationPreferences` 에 저장한다(`NotificationPreferencesStore` / `NotificationPreferencesModel`).
- **새 항목 발견 알림**: `DiscoveryNotificationService` 가 `BGAppRefreshTask`(id `com.parkingnav.discovery.refresh`)로 깨어나 관심 조건에 맞는 좌표/반경으로 `/api/festivals`·`/api/local-events` 를 조회 → 카테고리 필터 → 이미 알린 ID 집합과 비교해 신규만 추출 → 방해 금지 시간/일일 한도를 적용해 **도메인별 요약 1건**의 로컬 알림을 보낸다. 알린 ID·일일 카운터·마지막 좌표(`lastKnownLocation.*`)도 App Group 에 저장한다.
- 조회 중심 좌표: 선택 지역이 있으면 시·도 centroid 평균, 없으면 `CurrentLocationProvider` 가 저장한 마지막 좌표, 그래도 없으면 서울시청.
- 백그라운드 실행 시점은 iOS 가 결정하므로 best-effort(지연/누락 가능). 발견 알림이 모두 꺼지면 `BGTaskScheduler` 예약을 취소한다.
- 저장한 축제 리마인더(`FestivalReminderService`)는 위 설정의 on/off·시점·시각을 따른다(이전엔 시작 전날 오전 9시 고정).
- iOS Info.plist 추가: `UIBackgroundModes=[fetch]`, `BGTaskSchedulerPermittedIdentifiers=[com.parkingnav.discovery.refresh]`. 위치는 when-in-use 만 사용(백그라운드 위치·Always 권한 불필요).

## 최근 유용한 커밋

최신 (2026-06-24):

- `f3e1e22 Bump build number to 174`
- `74c57fc Fix expired local event filter and festival API endpoint`
- `b511932 Two-pass local event discovery: defer Kakao lookups to Phase 2 with per-store dedup and keyword rotation by chunkIndex`
- `8fba71d Create mascot app icon`
- `786996d Add share button, sponsor badge, and performance optimizations (build 173)`
- `4c52261 Add favorite star button to card list, hologram, detail header; calendar shows only favorited festivals`
- `85b82bf Restore tab item background box while keeping icon-only box removed`
- `6b7fae8 Expand region filter to city level with accordion picker UI`

이전 (2026-06-11):

- `dd87743 Make crayon theme fully hand-drawn: Gaegu handwriting font, rough controls and chips, wax double-stroke cards, crayon paper hatching`
- `f55a2a4 Style merchant pages with app honey theme and add legal consent popups`
- `d5e67c8 Remove max daily notification cap and update D1 migration workflow`
- `f47daa3 Fix build: add explicit RoughRoundedRectangle init`
- `5da1818 Add hand-drawn 크레파스(Crayon) theme to theme picker`

이전 (2026-06-02):

- `3e64067 Add customizable festival/local-event notification settings with background discovery`
- `c587edd Revamp calendar tab: inline agenda, category-colored dots, swipe nav, save & local-notification reminders`
- `cea4fca Optimize: 60s edge cache + single tags parse (Worker), hoist formatters/Calendar (iOS), remove dead discover-list code`

이전 (2026-05-26):

- `c65a3a5 Derive widget bundle id from app bundle id to fix embed validation`
- `f3465f2 Add festival calendar tab, Medium widget, and shared filter store`
- `b2ade17 Add legal pages route, iOS Privacy Manifest, and App Store privacy answers`
- `795f018 Bump iOS build number to 131`
- `7ebe783 Update app icon and display name`
- `9727bdf Lower Eventda icon wordmark`

이전 (2026-05-19):

- `116fbcb Widen local event sources, rebalance subrequest budget`
- `a0c9d5d Add Workers AI head agent and activity feed`
- `9d8be9d Stage Worker secrets with versions secret put in CI`
- `c31bf14 Add merchant signup link-out in Settings`
- `a5edbd8 Hide expired sponsored events from /api/local-events`
- `5b38483 Wire Toss Payments widget for merchant event publishing`
- `52a133e Add event start date and direct image upload to R2`
- `becadbf Use Kakao client secret when configured`
- `13908cd Add merchant signup landing with Naver/Kakao OAuth`

로컬 이벤트 발견 튜닝:

- `ae62f0d Lower local event auto-approve threshold to 0.75`
- `4bcc86a Approve local events without end_date when score clears threshold`
- `6cde706 Fill nationwide blind spots in local event regions`
- `d3a1d8a Dedupe local events by matched Kakao place id`
- `c54b414 Improve blog store-name extraction heuristics`
- `14fc382 Switch local event discovery to Naver Blog + Kakao Keyword`
- `dc4008f Skip blog matches whose event keyword is followed by negation`

이전 발견/주차 작업:

- `6c96a20 Include realtime parking in event recommendations`
- `3bdd7bd Unify event detail navigation`
- `c55f447 Defer event list cleanup on tab switch`
- `1eef0f4 Optimize event tab list loading`
- `a11ebdd Set Codemagic build fallback to 105`
- `6c3792f Fix Seoul provider pagination test`
- `69b3274 Enrich Seoul realtime parking coordinates`
- `5af815e Fix Seoul supplemental parking mapping`
