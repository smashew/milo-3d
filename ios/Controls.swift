import XCTest

final class Controls: XCTestCase {
    func testFlight() {
        let app = XCUIApplication()
        app.launchEnvironment["STATION_UI_TEST"] = "1"
        app.launch()
        func shot(_ title: String) {
            XCTAssertEqual(app.state, .runningForeground)
            let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            a.name = title
            a.lifetime = .keepAlways
            add(a)
        }
        func point(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
            let f = app.frame
            let scale = min(f.width/1152, f.height/720)
            let edge = max(0,(f.width/scale-1152)/2-100)
            let side: CGFloat = (y==538 || y==64 || y==378 || y==540) ? (x>576 ? 1 : -1) : 0
            let offset = CGVector(dx:(x-576+side*edge)*scale, dy:(y-360)*scale)
            return app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.5)).withOffset(offset)
        }
        func tap(_ x: CGFloat, _ y: CGFloat) {
            point(x,y).tap()
            sleep(1)
        }
        sleep(1)
        shot("intro")
        sleep(4)
        shot("station")
        tap(995,375)
        shot("model")
        point(576,340).press(forDuration:0.1, thenDragTo:point(680,350))
        tap(1010,64)
        tap(374,511)
        shot("robot")
        tap(1047,64)
        shot("pause")
        tap(576,356)
        tap(1052,378)
        tap(990,540)
        shot("fire")
        tap(990,540)
        tap(990,540)
        sleep(3)
        shot("reward")
        tap(260,603)
        tap(576,603)
        tap(892,603)
        shot("upgrade")
        for (name,x) in [("gorilla",576),("tiger",778),("octopus",980),("race",172)] {
            tap(CGFloat(x),511)
            if name == "race" {
                tap(576,585)
                let stick = point(164,538)
                stick.press(forDuration:0.2, thenDragTo:point(245,538), withVelocity:.slow, thenHoldForDuration:0.6)
            }
            if name != "race" {
                point(990,540).press(forDuration:1.7)
            }
            shot(name)
            tap(108,64)
        }
        shot("home")
    }
}
