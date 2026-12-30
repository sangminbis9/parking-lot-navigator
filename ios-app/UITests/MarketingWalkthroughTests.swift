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
        mark("\(tag)-detail"); pause(3); shot("m-\(tag)-detail")
        for i in 1...5 {
            drag(0.5, 0.72, 0.5, 0.40, velocity: 380); pause(4)
            mark("\(tag)-scroll-\(i)"); shot("m-\(tag)-scroll-\(i)")
        }
        let back = app.navigationBars.buttons.firstMatch
        if back.exists { back.tap() }
        pause(6)
        mark("\(tag)-map"); shot("m-\(tag)-map")
    }

    // 첫 실행에는 iOS 키보드 안내가 뜨므로 덜 급한 행사를 맨 앞에 둔다.
    func testA_hwangsan() { searchJourney("hwangsan", typing: ["황", "산", "공", "원"], title: "황산공원 불빛정원") }
    func testB_shop() { searchJourney("shop", typing: ["비", "클", "린"], title: "무료증정") }
    func testC_oncheon() { searchJourney("oncheon", typing: ["온", "천", "천"], title: "온천천 빛축제") }
    func testD_dinner() { searchJourney("dinner", typing: ["황", "실", " ", "만", "찬"], title: "황실 만찬") }
    func testE_lantern() { searchJourney("lantern", typing: ["빛", "초", "롱"], title: "서울빛초롱축제") }

    private func tapAt(_ x: CGFloat, _ y: CGFloat) {
        app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
    }
}
