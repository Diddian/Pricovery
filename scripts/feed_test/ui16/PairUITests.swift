import XCTest
final class PairUITests: XCTestCase {
    func capture(_ app:XCUIApplication,_ name:String) {
        let a=XCTAttachment(screenshot:app.screenshot());a.name=name;a.lifetime = .keepAlways;add(a)
    }
    func testBaselineDirectTeach() {
        let app=XCUIApplication();app.launchArguments=["baseline"];app.launch()
        let teach=app.buttons["Teach website"]
        XCTAssertTrue(teach.waitForExistence(timeout:30));capture(app,"B15 preview")
        let ready=NSPredicate(format:"enabled == true")
        expectation(for:ready,evaluatedWith:teach);waitForExpectations(timeout:25)
        teach.tap()
        XCTAssertTrue(app.staticTexts["Baseline taught without second modal"].waitForExistence(timeout:10))
        capture(app,"B15 direct commit")
    }
    func testTeachPairsAndUndo() {
        let app=XCUIApplication();app.launch();let teach=app.buttons["Pair thumbnail"]
        XCTAssertTrue(teach.waitForExistence(timeout:30))
        expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:teach);waitForExpectations(timeout:25)
        teach.tap()
        XCTAssertTrue(app.navigationBars["Pair media"].waitForExistence(timeout:10))
        capture(app,"B16 second stage")
        let photo=app.buttons["pair.photo.0"], video=app.buttons["pair.video.1"]
        expectation(for:NSPredicate(format:"value == 'Still preview, tap to play'"),evaluatedWith:video);waitForExpectations(timeout:20)
        expectation(for:NSPredicate(format:"value == 'Photo preview ready'"),evaluatedWith:photo);waitForExpectations(timeout:20)
        capture(app,"B17 real no-poster video first frame")
        photo.tap()
        let status=app.staticTexts["pair.status"]
        XCTAssertEqual(status.label,"Choose its full video.")
        video.tap() // Different post IDs: explicit A→B must be accepted.
        let add = app.buttons["pair.add"]
        XCTAssertTrue(add.waitForExistence(timeout:15))
        XCTAssertFalse(app.buttons["pair.confirm"].isEnabled,"Uncommitted preview cannot save a pairing")
        expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:add);waitForExpectations(timeout:20)
        XCTAssertFalse(app.buttons.matching(NSPredicate(format:"label CONTAINS 'Undo'")).firstMatch.exists,"Preview alone must not stage a pair")
        add.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format:"label CONTAINS 'Undo'")).firstMatch.waitForExistence(timeout:15))
        XCTAssertTrue(status.label.contains("Pair added"))
        capture(app,"B17 verified manual different-URL pair")
        app.buttons["pair.photo.1"].tap();app.buttons["pair.video.0"].tap()
        XCTAssertTrue(add.waitForExistence(timeout:15))
        expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:add);waitForExpectations(timeout:20)
        add.tap()
        let undo=app.buttons.matching(NSPredicate(format:"label CONTAINS 'Undo'"))
        for _ in 0..<4 where undo.count<2 { app.swipeUp() }
        XCTAssertEqual(undo.count,2);capture(app,"B16 repeated pairs")
        undo.element(boundBy:1).tap();XCTAssertEqual(undo.count,1)
        app.buttons["pair.confirm"].tap()
        XCTAssertTrue(app.staticTexts["Manual pair confirmed"].waitForExistence(timeout:15))
    }
    func testCurrentFeedCorrection() {
        let app=XCUIApplication();app.launchArguments=["correction"];app.launch()
        let more=app.buttons["More tools"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout:30));more.tap()
        let correct=app.buttons["Correct this media"];XCTAssertTrue(correct.waitForExistence(timeout:5));correct.tap()
        let pair=app.buttons["This is a thumbnail"];XCTAssertTrue(pair.waitForExistence(timeout:5));pair.tap()
        XCTAssertTrue(app.navigationBars["Correct thumbnail"].waitForExistence(timeout:10))
        capture(app,"B16 loaded feed picker")
        app.buttons["pair.video.1"].tap()
        let add = app.buttons["pair.add"]
        XCTAssertTrue(add.waitForExistence(timeout:15))
        expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:add);waitForExpectations(timeout:20)
        add.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format:"label CONTAINS 'Undo'")).firstMatch.waitForExistence(timeout:15))
        app.buttons["pair.confirm"].tap()
        XCTAssertTrue(app.staticTexts["Manual correction playing without navigation"].waitForExistence(timeout:15))
        capture(app,"B16 existing item corrected")
        let refresh=app.buttons["pair.refreshExact"]
        XCTAssertTrue(refresh.waitForExistence(timeout:10));refresh.tap()
        XCTAssertTrue(app.staticTexts["PASS detached exact pair refresh"].waitForExistence(timeout:35))
        capture(app,"Exact paired thumbnail suppressed, fresh video and unrelated real photo validated after detached refresh")

    }
    func testCurrentFeedCorrectionAppliesTwoPairs() {
        let app = XCUIApplication()
        app.launchArguments = ["correction"]
        app.launch()
        let more = app.buttons["More tools"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout:30)); more.tap()
        let correct = app.buttons["Correct this media"]
        XCTAssertTrue(correct.waitForExistence(timeout:5)); correct.tap()
        let pair = app.buttons["This is a thumbnail"]
        XCTAssertTrue(pair.waitForExistence(timeout:5)); pair.tap()
        let picker = app.navigationBars["Correct thumbnail"]
        XCTAssertTrue(picker.waitForExistence(timeout:10))
        let add = app.buttons["pair.add"]
        let enabled = NSPredicate(format:"enabled == true")
        app.buttons["pair.video.1"].tap()
        expectation(for:enabled,evaluatedWith:add); waitForExpectations(timeout:20)
        add.tap()
        app.buttons["pair.photo.1"].tap()
        app.buttons["pair.video.0"].tap()
        expectation(for:enabled,evaluatedWith:add); waitForExpectations(timeout:20)
        add.tap()
        let apply = app.buttons["pair.confirm"]
        XCTAssertEqual(apply.label,"Apply 2 pairs")
        apply.tap()
        XCTAssertTrue(app.staticTexts["Manual correction playing without navigation"].waitForExistence(timeout:20))
    }
    func testClassifiedCurrentMediaPair() {
        let app=XCUIApplication();app.launchArguments=["classified"];app.launch()
        let more=app.buttons["More tools"].firstMatch
        XCTAssertTrue(more.waitForExistence(timeout:30));more.tap()
        let correct=app.buttons["Correct this media"];XCTAssertTrue(correct.waitForExistence(timeout:5));correct.tap()
        let pair=app.buttons["This is a thumbnail"];XCTAssertTrue(pair.waitForExistence(timeout:5));pair.tap()
        XCTAssertTrue(app.navigationBars["Correct thumbnail"].waitForExistence(timeout:10))
        capture(app,"B17 current video-classified Pair action")
        app.buttons["pair.video.1"].tap()
        let add = app.buttons["pair.add"]
        XCTAssertTrue(add.waitForExistence(timeout:15))
        expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:add);waitForExpectations(timeout:20)
        add.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format:"label CONTAINS 'Undo'")).firstMatch.waitForExistence(timeout:15))
        app.buttons["pair.confirm"].tap()
        XCTAssertTrue(app.staticTexts["Manual correction playing without navigation"].waitForExistence(timeout:20))
    }
    func testDebugToastSettingPersistence() {
        let app=XCUIApplication();app.launchArguments=["debug","resetDebug"];app.launch()
        let toggle=app.switches["Debug Toast"]
        XCTAssertTrue(toggle.waitForExistence(timeout:20));XCTAssertEqual(toggle.value as? String,"0")
        // SwiftUI accessibility exposes the whole row as a Switch; tap the
        // actual trailing thumb, then wait for the real persisted value.
        toggle.coordinate(withNormalizedOffset:CGVector(dx:0.92,dy:0.5)).tap()
        expectation(for:NSPredicate(format:"value == '1'"),evaluatedWith:toggle);waitForExpectations(timeout:5)
        app.terminate();app.launchArguments=["debug"];app.launch()
        XCTAssertTrue(toggle.waitForExistence(timeout:10));XCTAssertEqual(toggle.value as? String,"1")
        capture(app,"B17 actual Advanced Debug Toast enabled")
        toggle.coordinate(withNormalizedOffset:CGVector(dx:0.92,dy:0.5)).tap()
        expectation(for:NSPredicate(format:"value == '0'"),evaluatedWith:toggle);waitForExpectations(timeout:5)
        app.terminate();app.launch()
        XCTAssertTrue(toggle.waitForExistence(timeout:10));XCTAssertEqual(toggle.value as? String,"0")
    }
    func testNativeVideoPhotoTransitions() {
        let app=XCUIApplication();app.launchArguments=["transition"];app.launch()
        let result=app.staticTexts["transition.result"]
        XCTAssertTrue(result.waitForExistence(timeout:30))
        expectation(for:NSPredicate(format:"label BEGINSWITH 'PASS native transition'"),evaluatedWith:result);waitForExpectations(timeout:90)
        print(result.label);capture(app,"B15 vs B16 actual AVPlayer/photo transition metrics")
    }
    func testLibraryExploreAndEdgeBack() {
        let app=XCUIApplication();app.launchArguments=["context"];app.launch()
        let liked=app.buttons["Liked"]
        XCTAssertTrue(liked.waitForExistence(timeout:30));liked.tap()
        let first=app.buttons["Fixture A"]
        XCTAssertTrue(first.waitForExistence(timeout:15));capture(app,"B16 Library liked grid")
        first.tap()
        let libraryBack=app.buttons["Back to Library"]
        XCTAssertTrue(libraryBack.waitForExistence(timeout:10));capture(app,"B16 Library Tapes")
        app.swipeUp();XCTAssertTrue(libraryBack.exists)
        let origin=app.coordinate(withNormalizedOffset:CGVector(dx:0.02,dy:0.50))
        print("MID_GESTURE_CAPTURE")
        origin.press(forDuration:0.10,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.25,dy:0.50)),withVelocity:.slow,thenHoldForDuration:1.2)
        XCTAssertTrue(libraryBack.exists);capture(app,"B17 cancelled edge preserves Tapes")
        origin.press(forDuration:0.05,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.65,dy:0.50)))
        XCTAssertTrue(liked.waitForExistence(timeout:10));capture(app,"B17 committed edge returned to Library")
        app.tabBars.buttons["Explore"].tap()
        let search=app.buttons["Search loaded posts"]
        XCTAssertTrue(search.waitForExistence(timeout:10));search.tap()
        let field=app.textFields["Search loaded posts"]
        XCTAssertTrue(field.waitForExistence(timeout:5));field.tap();field.typeText("fixture\n")
        let explore=app.buttons["Fixture 8"]
        for _ in 0..<4 where !explore.isHittable { app.swipeUp() }
        XCTAssertTrue(explore.isHittable);capture(app,"B16 Explore query and anchor")
        explore.tap()
        let tapesTab = app.tabBars.buttons["Tapes"]
        expectation(for:NSPredicate(format:"isSelected == true"),evaluatedWith:tapesTab)
        waitForExpectations(timeout:10)
        XCTAssertFalse(app.buttons["Back to Explore"].exists)
        capture(app,"Explore opens the main Tapes feed")
        app.tabBars.buttons["Explore"].tap()
        XCTAssertTrue(explore.waitForExistence(timeout:10))
        XCTAssertEqual(field.value as? String,"fixture")
        XCTAssertTrue(explore.isHittable);capture(app,"B16 Explore restored query and position")
        app.tabBars.buttons["Tapes"].tap()
        origin.press(forDuration:0.05,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.65,dy:0.50)))
        XCTAssertTrue(liked.waitForExistence(timeout:10))
    }

    func testNativeMediaControlsAndDownloadTarget() {
        let app=XCUIApplication();app.launchArguments=["media","resetMediaMute"];app.launch()
        let state=app.staticTexts["media.state"]
        func waitState(_ value:String,_ timeout:TimeInterval=15) {
            expectation(for:NSPredicate(format:"label == %@",value),evaluatedWith:state)
            waitForExpectations(timeout:timeout)
        }
        let unmute=app.buttons["Unmute video"].firstMatch
        XCTAssertTrue(unmute.waitForExistence(timeout:30))
        // Autoplay=false ensures initial paused player; actual AVPlayer status
        // is exposed by fixture, not inferred from a speaker glyph.
        waitState("Paused muted",30)
        let play=app.buttons["Play video"].firstMatch
        XCTAssertTrue(play.waitForExistence(timeout:10))
        XCTAssertLessThan(unmute.frame.midY,play.frame.midY)
        unmute.tap(); waitState("Paused audible")
        // Ensure mute toggle itself never starts the player.
        Thread.sleep(forTimeInterval:0.6); XCTAssertEqual(state.label,"Paused audible")
        play.tap();waitState("Playing audible",30)
        app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.35)).doubleTap()
        waitState("Playing audible")
        XCTAssertFalse(app.buttons["Mute video"].exists,"Speaker must be absent while playing")
        XCTAssertFalse(app.buttons["Unmute video"].exists)
        app.descendants(matching:.any)["Pause video"].firstMatch.tap()
        waitState("Paused audible")
        let mute=app.buttons["Mute video"].firstMatch
        XCTAssertTrue(mute.waitForExistence(timeout:5));mute.tap();waitState("Paused muted")
        XCTAssertTrue(app.buttons["Play video"].firstMatch.waitForExistence(timeout:5))
        app.buttons["Play video"].firstMatch.tap();waitState("Playing muted")
        XCTAssertFalse(app.buttons["Unmute video"].exists)
        let expand=app.buttons["Expand description"].firstMatch
        XCTAssertTrue(expand.waitForExistence(timeout:5));expand.tap()
        let collapse=app.buttons["Collapse description"].firstMatch
        XCTAssertTrue(collapse.waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["A long synthetic caption for testing inline expansion."].waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["Creator: Local creator"].exists)
        capture(app,"Combined17 expanded actual inline caption")
        collapse.tap();XCTAssertTrue(expand.waitForExistence(timeout:5))
        let more=app.buttons["More tools"].firstMatch
        more.tap()
        XCTAssertTrue(app.buttons["Open Original"].waitForExistence(timeout:5))
        XCTAssertTrue(app.buttons["Teach location"].exists)
        XCTAssertFalse(app.buttons["Full description"].exists)
        XCTAssertFalse(app.buttons["Source diagnostics"].exists)
        app.buttons["Download media"].tap()
        let download=app.staticTexts["media.download"]
        expectation(for:NSPredicate(format:"label == 'Video 1-audio.mp4'"),evaluatedWith:download);waitForExpectations(timeout:12)
        app.swipeUp();waitState("Photo ready",30)
        let visibleMore=app.buttons.matching(identifier:"More tools").allElementsBoundByIndex.filter { $0.isHittable && $0.frame.midY > app.frame.height*0.5 && $0.frame.midY < app.frame.height }
        XCTAssertEqual(visibleMore.count,1,"Current photo must expose exactly one hittable lower-screen More action");guard let photoMore=visibleMore.first else {capture(app,"Visible photo More failure");return};photoMore.tap()
        XCTAssertTrue(app.buttons["Download media"].waitForExistence(timeout:5));app.buttons["Download media"].tap()
        expectation(for:NSPredicate(format:"label == 'Photo 2.png'"),evaluatedWith:download);waitForExpectations(timeout:12)
        capture(app,"Combined17 actual photo download target")
        app.swipeUp()
        waitState("Paused muted",30)
        XCTAssertTrue(app.staticTexts["No audio"].waitForExistence(timeout:8))
        XCTAssertFalse(app.buttons["Unmute video"].exists)
        XCTAssertFalse(app.buttons["Mute video"].exists)
        capture(app,"Build18 verified silent video badge")
        app.swipeDown();waitState("Photo ready",30)
        XCTAssertFalse(app.staticTexts["No audio"].exists)
        app.swipeDown()
        let returned=NSPredicate(format:"label == 'Playing muted' OR label == 'Paused muted'")
        expectation(for:returned,evaluatedWith:state);waitForExpectations(timeout:30)
        if state.label == "Playing muted" {
            XCTAssertFalse(app.buttons["Unmute video"].exists)
            app.descendants(matching:.any)["Pause video"].firstMatch.tap()
        }
        waitState("Paused muted",30)
        XCTAssertTrue(app.buttons["Unmute video"].firstMatch.waitForExistence(timeout:5))
        app.buttons["Unmute video"].firstMatch.tap();waitState("Paused audible")
        app.terminate();app.launchArguments=["media"];app.launch()
        XCTAssertTrue(app.buttons["Mute video"].firstMatch.waitForExistence(timeout:30))
        waitState("Paused audible",30)
    }


    // Actual user actions on native SwiftUI/UIKit surfaces with local synthetic media.
    func testB28DoubleTapLikeAcrossFullscreenPhotoAndVideo() {
        let app=XCUIApplication();app.launchArguments=["media","resetMediaMute"];app.launch()
        let like=app.staticTexts["media.like"]
        let state=app.staticTexts["media.state"]
        let identity=app.staticTexts["media.identity"]
        let center=app.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.35))
        func wait(_ element:XCUIElement,_ value:String,_ timeout:TimeInterval=10) {
            expectation(for:NSPredicate(format:"label == %@",value),evaluatedWith:element)
            waitForExpectations(timeout:timeout)
        }
        let fullscreen=app.buttons["Full screen · Tap the media to return"].firstMatch
        XCTAssertTrue(app.buttons["Play video"].firstMatch.waitForExistence(timeout:30))
        wait(like,"Not liked")
        let currentID=identity.label
        app.buttons["Play video"].firstMatch.tap();wait(state,"Playing muted")
        center.doubleTap();wait(like,"Liked")
        XCTAssertEqual(identity.label,currentID);wait(state,"Playing muted")
        center.doubleTap();wait(like,"Liked")
        XCTAssertTrue(fullscreen.waitForExistence(timeout:5));fullscreen.tap()
        XCTAssertFalse(fullscreen.exists)
        center.doubleTap();wait(like,"Liked")
        XCTAssertFalse(fullscreen.exists,"Double tap in clean full-screen must not dismiss it")
        XCTAssertEqual(identity.label,currentID)
        wait(state,"Playing muted")
        center.tap();XCTAssertTrue(fullscreen.waitForExistence(timeout:5))
        // New photo: its own local like; full-screen must allow media double tap.
        app.swipeUp();wait(state,"Photo ready",30);wait(like,"Not liked")
        let photoID=identity.label
        XCTAssertNotEqual(photoID,currentID)
        fullscreen.tap();XCTAssertFalse(fullscreen.exists)
        center.doubleTap();wait(like,"Liked")
        XCTAssertFalse(fullscreen.exists,"Transparent fullscreen exit must not intercept photo double tap")
        XCTAssertEqual(identity.label,photoID)
        center.doubleTap();wait(like,"Liked")
        center.tap();XCTAssertTrue(fullscreen.waitForExistence(timeout:5))
        app.swipeDown()
        wait(like,"Liked");XCTAssertEqual(identity.label,currentID)
    }

    func testListActionsAndSourceEdit() {
        let app=XCUIApplication();app.launchArguments=["lists"];app.launch()
        let state=app.staticTexts["lists.state"]
        XCTAssertTrue(state.waitForExistence(timeout:20))
        func waitState(_ fragment:String,timeout:TimeInterval=10) {
            let predicate=NSPredicate(format:"label CONTAINS %@",fragment)
            expectation(for:predicate,evaluatedWith:state);waitForExpectations(timeout:timeout)
        }
        func reveal(_ label:String) -> XCUIElement {
            let row=app.descendants(matching:.any).matching(NSPredicate(format:"label BEGINSWITH %@",label)).firstMatch
            for _ in 0..<4 where !row.isHittable { app.swipeUp() }
            XCTAssertTrue(row.waitForExistence(timeout:10));XCTAssertTrue(row.isHittable)
            return row
        }
        func removeRow(_ label:String) {
            let row=reveal(label);row.swipeLeft()
            let remove=app.buttons["Remove"].firstMatch
            XCTAssertTrue(remove.waitForExistence(timeout:5));remove.tap()
        }
        func replaceURL(_ url:String) {
            let fields=app.textFields.matching(identifier:"Website or feed URL")
            let field=fields.allElementsBoundByIndex.first(where:{ $0.isHittable }) ?? fields.firstMatch
            XCTAssertTrue(field.waitForExistence(timeout:10));field.tap()
            // Tap the trailing edge to put the insertion point at the end of the field.
            field.coordinate(withNormalizedOffset:CGVector(dx:0.98,dy:0.5)).tap()
            let old=field.value as? String ?? ""
            field.typeText(String(repeating:XCUIKeyboardKey.delete.rawValue,count:old.count)+url)
            XCTAssertEqual(field.value as? String,url)
        }
        waitState("sources=2");waitState("learned=true")
        removeRow("preferredone");waitState("preferred=preferredtwo")
        XCTAssertFalse(app.staticTexts["preferredone"].exists)
        removeRow("learnedfixture");waitState("learned=false")
        capture(app,"B18 interest row trailing removal")
        app.tabBars.buttons["Fixture History"].tap()
        let history=app.buttons["History"]
        XCTAssertTrue(history.waitForExistence(timeout:10));history.tap()
        removeRow("List history one");waitState("history=List history two | like=true")
        capture(app,"B18 one history item removed, other item and related like preserved")
        app.tabBars.buttons["Fixture Sources"].tap()
        func openSourceEditor(_ address:String) {
            let source = app.buttons["source.row." + address]
            XCTAssertTrue(source.waitForExistence(timeout:10)); source.tap()
            let edit = app.buttons["Edit source address"]
            XCTAssertTrue(edit.waitForExistence(timeout:10)); edit.tap()
            XCTAssertTrue(app.navigationBars["Edit source URL"].waitForExistence(timeout:10))
        }
        openSourceEditor("https://source-list.fixture.test/original")
        replaceURL("https://duplicate-list.fixture.test/reserved")
        let save=app.buttons["Save"]
        XCTAssertFalse(save.isEnabled);XCTAssertTrue(app.staticTexts["This website is already in this profile."].exists)
        app.buttons["Cancel"].tap();waitState("source=https://source-list.fixture.test/original")
        app.navigationBars["Source Control"].buttons["Done"].tap()
        openSourceEditor("https://source-list.fixture.test/original")
        replaceURL("https://source-list.fixture.test/updated");XCTAssertTrue(save.isEnabled);save.tap()
        waitState("source=https://source-list.fixture.test/updated | session=true | taught=false | sources=2")
        capture(app,"B18 same HTTPS-origin edit preserved session/slot, reset teaching")
        openSourceEditor("https://source-list.fixture.test/updated")
        replaceURL("https://other-list.fixture.test/new");XCTAssertTrue(save.isEnabled);save.tap()
        waitState("source=https://other-list.fixture.test/new | session=false | taught=false | sources=2")
        capture(app,"B18 cross-host source edit session off")
        app.tabBars.buttons["Fixture Profiles"].tap()
        let target=app.descendants(matching:.any).matching(NSPredicate(format:"label BEGINSWITH %@","List target")).firstMatch
        for _ in 0..<5 where !target.isHittable { app.swipeDown() }
        XCTAssertTrue(target.waitForExistence(timeout:10));target.swipeLeft()
        let delete=app.buttons["Delete profile"].firstMatch
        XCTAssertTrue(delete.waitForExistence(timeout:5));delete.tap()
        let dialog=app.alerts["Delete profile?"]
        XCTAssertTrue(dialog.waitForExistence(timeout:10));dialog.buttons["Cancel"].tap()
        XCTAssertTrue(target.exists);capture(app,"B18 profile deletion Cancel leaves target")
        target.swipeLeft();delete.tap();XCTAssertTrue(dialog.waitForExistence(timeout:10));dialog.buttons["Delete profile"].tap()
        waitState("PASS synthetic profile deleted and fallback safe",timeout:25)
        XCTAssertFalse(target.exists);XCTAssertTrue(app.staticTexts["List survivor"].exists)
        capture(app,"B18 confirmed synthetic profile removed; durable owner cleanup and safe fallback")
    }

    func testNativeProfileDeleteVisibleRow() {
        let app=XCUIApplication();app.launchArguments=["lists"];app.launch()
        let state=app.staticTexts["lists.state"]
        XCTAssertTrue(state.waitForExistence(timeout:20))
        expectation(for:NSPredicate(format:"label CONTAINS 'sources=2'"),evaluatedWith:state);waitForExpectations(timeout:20)
        let target=app.buttons.matching(NSPredicate(format:"label BEGINSWITH 'List target'")).firstMatch
        let nav=app.navigationBars["Profiles"]
        XCTAssertTrue(target.waitForExistence(timeout:10));XCTAssertTrue(nav.exists)
        for _ in 0..<4 where !target.isHittable || target.frame.minY <= nav.frame.maxY+12 { app.swipeDown() }
        XCTAssertTrue(target.isHittable);XCTAssertGreaterThan(target.frame.minY,nav.frame.maxY+12)
        capture(app,"Fully visible target profile row")
        func reveal() {
            target.coordinate(withNormalizedOffset:CGVector(dx:0.80,dy:0.50)).press(forDuration:0.03,thenDragTo:target.coordinate(withNormalizedOffset:CGVector(dx:0.15,dy:0.50)))
        }
        reveal()
        let delete=app.buttons["Delete profile"].firstMatch
        XCTAssertTrue(delete.waitForExistence(timeout:5));guard delete.exists else {capture(app,"Visible row swipe failure");return};delete.tap()
        let dialog=app.alerts["Delete profile?"]
        XCTAssertTrue(dialog.waitForExistence(timeout:10));dialog.buttons["Cancel"].tap()
        XCTAssertTrue(target.exists);capture(app,"Profile deletion Cancel retains target")
        reveal();XCTAssertTrue(delete.waitForExistence(timeout:5));delete.tap()
        XCTAssertTrue(dialog.waitForExistence(timeout:10));dialog.buttons["Delete profile"].tap()
        expectation(for:NSPredicate(format:"label CONTAINS 'PASS synthetic profile deleted and fallback safe'"),evaluatedWith:state);waitForExpectations(timeout:25)
        XCTAssertFalse(target.exists);XCTAssertTrue(app.staticTexts["List survivor"].exists)
        capture(app,"Confirmed exact synthetic profile deletion and fallback")
    }

    func testHot18MixedRefillAndReset() {
        let app=XCUIApplication();app.launchArguments=["hot18refill"];app.launch()
        let result=app.staticTexts["hot18.result"]
        XCTAssertTrue(result.waitForExistence(timeout:30))
        func phase(_ prefix:String,_ timeout:TimeInterval) -> Bool {
            expectation(for:NSPredicate(format:"label BEGINSWITH %@ OR label BEGINSWITH 'FAIL'",prefix),evaluatedWith:result);waitForExpectations(timeout:timeout)
            XCTAssertTrue(result.label.hasPrefix(prefix),result.label);capture(app,prefix);return result.label.hasPrefix(prefix)
        }
        guard phase("READY initial",75) else{return}
        app.buttons["hot18.advance"].tap()
        guard phase("READY appended",165) else{return}
        app.buttons["hot18.refresh"].tap()
        guard phase("READY refreshed",55) else { return }
        app.buttons["hot18.blocked"].tap()
        _=phase("PASS hot18",55)
    }

}
