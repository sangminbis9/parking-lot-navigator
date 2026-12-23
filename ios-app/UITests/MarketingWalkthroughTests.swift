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

    /// 검색 → 행사 상세 → 주차장 → 지도. 행사별로 따로 돌려 하나가 실패해도 나머지는 남는다.
    private func searchJourney(_ tag: String, typing: [String], title: String) {
        launch()
        pause(8)
        let search = app.buttons.matching(NSPredicate(format: "label CONTAINS '검색'")).firstMatch
        if search.waitForExistence(timeout: 20) { mark("\(tag)-tap-search"); search.tap() }
        pause(1.5)
        let field = app.textFields.firstMatch
        guard field.waitForExistence(timeout: 20) else { mark("\(tag)-no-field"); return }
        mark("\(tag)-typing")
        for ch in typing { field.typeText(ch); pause(0.35) }
        pause(3)
        mark("\(tag)-results"); shot("m-\(tag)-results")
        let hit = labeled(title)
        guard hit.waitForExistence(timeout: 15) else { mark("\(tag)-no-hit"); return }
        hit.tap()
        _ = id("event-favorite-button").waitForExistence(timeout: 30)
        pause(5)
        mark("\(tag)-detail"); shot("m-\(tag)-detail")
        for i in 1...5 {
            drag(0.5, 0.72, 0.5, 0.40, velocity: 380); pause(1.6)
            mark("\(tag)-scroll-\(i)"); shot("m-\(tag)-scroll-\(i)")
        }
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() }
        pause(6)
        mark("\(tag)-map"); shot("m-\(tag)-map")
    }

    func testA_skate() { searchJourney("skate", typing: ["스", "케", "이", "트"], title: "스케이트장") }
    func testB_photo() { searchJourney("photo", typing: ["사", "진", " ", "거", "장"], title: "사진 거장전") }
    func testC_sale() { searchJourney("sale", typing: ["그", "랜", "드"], title: "그랜드세일") }

    /// 지도의 가게 이벤트 필터 → 이벤트 탭 목록 → 설정(사장님 등록 입구).
    /// 목록은 항목이 많아 요소 조회가 시간 초과되므로 좌표로만 조작한다.
    func testD_tabs() {
        launch()
        pause(60)
        mark("tabs-map"); shot("m-tabs-map")
        tapAt(0.32, 0.145); pause(6)
        mark("tabs-shop-filter"); shot("m-tabs-shop-filter")
        drag(0.6, 0.6, 0.4, 0.5); pause(5)
        mark("tabs-shop-pan"); shot("m-tabs-shop-pan")
        tapAt(0.30, 0.93); pause(12)
        mark("tabs-list"); shot("m-tabs-list")
        for i in 1...3 { drag(0.5, 0.72, 0.5, 0.40, velocity: 380); pause(2); mark("tabs-list-\(i)"); shot("m-tabs-list-\(i)") }
        tapAt(0.90, 0.93); pause(6)
        mark("tabs-settings"); shot("m-tabs-settings")
    }

    private func tapAt(_ x: CGFloat, _ y: CGFloat) {
        app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
    }
}
