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
        openDetail(tag, title: title)
    }

    /// 검색 결과에서 행사를 눌러 상세를 천천히 훑고 돌아온다.
    private func openDetail(_ tag: String, title: String) {
        let hit = labeled(title)
        guard hit.waitForExistence(timeout: 30) else { mark("\(tag)-no-hit"); return }
        hit.tap()
        _ = id("event-favorite-button").waitForExistence(timeout: 30)
        pause(5)
        mark("\(tag)-detail"); pause(3); shot("m-\(tag)-detail")
        for i in 1...4 {
            drag(0.5, 0.72, 0.5, 0.40, velocity: 380); pause(4)
            mark("\(tag)-scroll-\(i)"); shot("m-\(tag)-scroll-\(i)")
        }
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() }
        pause(6)
        mark("\(tag)-map"); shot("m-\(tag)-map")
    }

    /// 지금 보이는 지도를 확대하고, 멈춰 보여 준 뒤, 천천히 옮기고, 핀을 눌러 카드를 연다.
    private func exploreMap(_ tag: String) {
        let close = app.buttons["안내 카드 닫기"]
        if close.waitForExistence(timeout: 10) { close.tap(); pause(2) }
        mark("\(tag)-wide"); pause(6); shot("m-\(tag)-wide")
        app.pinch(withScale: 1.9, velocity: 1.2); pause(10)
        mark("\(tag)-zoom"); pause(8); shot("m-\(tag)-zoom")
        drag(0.55, 0.58, 0.47, 0.50, velocity: 120); pause(8)
        mark("\(tag)-pan"); pause(3); shot("m-\(tag)-pan")
        for (i, at) in [(0.50, 0.55), (0.45, 0.48), (0.56, 0.60)].enumerated() {
            tapAt(CGFloat(at.0), CGFloat(at.1)); pause(6)
            mark("\(tag)-tap-\(i)"); shot("m-\(tag)-tap-\(i)")
        }
    }

    func testB_shop() { searchJourney("shop", typing: ["비", "클", "린"], title: "무료증정") }

    /// 지도 탭 검색은 지금 보이는 주변만 찾는다. 다른 지역은 이벤트 탭에서 찾는다.
    func testC_oncheon() {
        launch()
        pause(8)
        tapAt(0.30, 0.93); pause(25)
        mark("oncheon-tab"); shot("m-oncheon-tab")
        tapAt(0.45, 0.217); pause(3)
        mark("oncheon-typing")
        for ch in ["온", "천", "천"] { app.typeText(ch); pause(0.35) }
        pause(4)
        mark("oncheon-results"); pause(3); shot("m-oncheon-results")
        openDetail("oncheon", title: "온천천 빛축제")
    }

    /// 시청에서 시작하는 지도(시뮬레이터 위치는 워크플로가 시청으로 정한다).
    func testD_city() {
        launch()
        pause(60)
        let here = app.buttons["내 위치로 이동"]
        if here.waitForExistence(timeout: 10) { here.tap(); pause(12) }
        exploreMap("city")
    }

    /// 행사에서 돌아오면 그 행사가 가운데에 온다. 위 시나리오가 실패할 때를 대비한다.
    func testA_skate() {
        searchJourney("skate", typing: ["스", "케", "이", "트"], title: "스케이트장")
        exploreMap("skate")
    }

    private func tapAt(_ x: CGFloat, _ y: CGFloat) {
        app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
    }
}
