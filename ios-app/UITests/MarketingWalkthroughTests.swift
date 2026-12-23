import XCTest

/// 홍보 영상용 실제 사용 장면 캡처. 검증 테스트가 아니다.
///
/// `ios-screenshots.yml`(claude/marketing-capture 브랜치)이 시뮬레이터 화면을 녹화하는 동안
/// 사람이 쓰는 속도로 앱을 조작한다. 데이터는 전부 실제 서버 응답이다(목 데이터 없음).
/// `-uiTesting`으로 익명 집계 전송을 끄므로 운영 통계에 섞이지 않는다.
final class MarketingWalkthroughTests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = true
    }

    private func pause(_ s: TimeInterval) { Thread.sleep(forTimeInterval: s) }

    /// 녹화본에서 구간을 찾을 수 있게 시각을 남긴다.
    private func mark(_ name: String) {
        print("MARK \(String(format: "%.2f", Date().timeIntervalSince1970)) \(name)")
    }

    private func shot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    private func id(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func labeled(_ text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private func drag(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat, velocity: CGFloat = 420) {
        let a = app.coordinate(withNormalizedOffset: CGVector(dx: x0, dy: y0))
        let b = app.coordinate(withNormalizedOffset: CGVector(dx: x1, dy: y1))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: XCUIGestureVelocity(rawValue: velocity), thenHoldForDuration: 0.1)
    }

    private func launch() {
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-AppleLanguages", "(ko)", "-AppleLocale", "ko_KR"]
        app.launch()
        _ = id("tab-map").waitForExistence(timeout: 40)
    }

    /// 지도 → 검색 → 행사 상세 → 주차장
    func testSearchJourney() {
        launch()
        pause(18)
        mark("map-ready"); shot("m01-map")
        pause(1.5)
        drag(0.6, 0.62, 0.42, 0.52); pause(2)
        mark("map-panned"); shot("m02-map-panned")

        let search = app.buttons.matching(NSPredicate(format: "label CONTAINS '검색'")).firstMatch
        if search.waitForExistence(timeout: 10) { mark("tap-search"); search.tap() }
        pause(1.5)
        let field = app.textFields.firstMatch
        if field.waitForExistence(timeout: 10) {
            mark("typing")
            for ch in ["빛", "초", "롱"] { field.typeText(ch); pause(0.35) }
        }
        pause(2)
        mark("results"); shot("m03-results")
        let hit = labeled("서울빛초롱축제")
        if hit.waitForExistence(timeout: 8) { mark("tap-result"); hit.tap() }
        _ = id("event-favorite-button").waitForExistence(timeout: 30)
        pause(5)
        mark("detail"); shot("m04-detail")
        for i in 1...6 {
            drag(0.5, 0.72, 0.5, 0.40, velocity: 380); pause(1.6)
            mark("detail-scroll-\(i)"); shot("m05-detail-scroll-\(i)")
        }
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() } else { drag(0.01, 0.5, 0.9, 0.5, velocity: 900) }
        pause(6)
        mark("map-focused"); shot("m06-map-focused")
        // 고른 행사가 지도 가운데에 온다. 가운데를 눌러 핀 카드를 연다.
        for (i, dy) in [0.50, 0.48, 0.52, 0.46].enumerated() {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: dy)).tap(); pause(3)
            mark("pin-tap-\(i)"); shot("m07-pin-tap-\(i)")
        }
    }

    /// 이벤트 탭 목록 훑기 → 상세 → 즐겨찾기
    func testListJourney() {
        launch()
        pause(8)
        mark("tap-discover"); id("tab-discover").tap()
        _ = id("discover-row").waitForExistence(timeout: 60)
        pause(5)
        mark("list"); shot("n01-list")
        for i in 1...3 { drag(0.5, 0.75, 0.5, 0.35, velocity: 500); pause(1.8); mark("list-scroll-\(i)"); shot("n02-list-\(i)") }
        let row = app.descendants(matching: .any).matching(identifier: "discover-row").allElementsBoundByIndex.first { $0.isHittable }
        if let row { mark("tap-row"); row.tap() }
        let fav = id("event-favorite-button")
        if fav.waitForExistence(timeout: 30) {
            pause(3); shot("n03-detail")
            mark("tap-favorite"); fav.tap(); pause(2.5); shot("n04-favorite")
        }
    }
}
