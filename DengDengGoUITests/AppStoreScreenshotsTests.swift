import UIKit
import XCTest

/// 上架截图：在 App Store 要求尺寸的 iPhone 或 iPad 上跑
/// （iPhone 灵动岛中/大尺寸，iPad 13 寸或 12.9 寸）。
/// 用 xcodebuild 只跑这一条，再从 xcresult 里导出附件：
/// `xcodebuild test -only-testing:DengDengGoUITests/AppStoreScreenshotsTests`.
final class AppStoreScreenshotsTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCaptureAppStoreScreenshots() throws {
        // 只在上架支持的尺寸上拍：竖屏的像素数要在 App Store 接受的列表里。
        let screen = UIScreen.main.bounds
        let scale = UIScreen.main.scale
        let pixels = (Int(screen.width * scale), Int(screen.height * scale))
        let portrait = (min(pixels.0, pixels.1), max(pixels.0, pixels.1))
        let accepted = [
            [1206, 2622], [1179, 2556], // iPhone 灵动岛中尺寸
            [1320, 2868], [1290, 2796], [1260, 2736], // iPhone 灵动岛大尺寸
            [2048, 2732], [2064, 2752], // iPad 12.9 / 13 寸
        ]
        try XCTSkipUnless(accepted.contains([portrait.0, portrait.1]), "上架截图要用 App Store 要求的尺寸")

        XCUIDevice.shared.orientation = .portrait

        // 01 拍作业：带原图、不标没拍全。竖屏时面板要滚动，先把原图滚到能看见。
        let photoApp = XCUIApplication()
        photoApp.launchArguments = ["-samplePhotoComplete"]
        photoApp.launch()
        let photo = photoApp.images["原图"]
        XCTAssertTrue(photo.waitForExistence(timeout: 15))
        if UIDevice.current.userInterfaceIdiom == .pad {
            // iPad 上面板放得下整张原图，滚到能看见再拍。
            let window = photoApp.windows.firstMatch.frame
            for _ in 0..<8 {
                if photo.frame.maxY <= window.maxY - 24 { break }
                photoApp.scrollViews.firstMatch.swipeUp()
            }
            XCTAssertLessThanOrEqual(photo.frame.maxY, window.maxY - 20, "原图要整个在屏幕里")
        } else {
            // 手机面板放不下整张原图，拍顶部的导入按钮。模拟器没有摄像头，只有“从相册选”。
            XCTAssertTrue(photoApp.buttons["从相册选"].waitForExistence(timeout: 5))
        }
        attach(photoApp, named: "上架截图-01-拍作业")
        photoApp.terminate()

        // 02 逐手打分：例题上执黑下一手，等 KataGo 算完，面板顶上显示得分。
        let scoreApp = XCUIApplication()
        scoreApp.launchArguments = ["-sampleProblem"]
        scoreApp.launch()
        scoreApp.buttons["做题"].tap()
        let solveBoard = boardElement(in: scoreApp)
        XCTAssertTrue(solveBoard.waitForExistence(timeout: 10))
        // 第 7 题下 E2（左数第 5 列、下数第 2 行）；落子前确认开着，点两次。
        let e2 = solveBoard.coordinate(withNormalizedOffset: CGVector(dx: 4.75 / 9.5, dy: 5.75 / 7.5))
        e2.tap()
        e2.tap()
        let score = scoreApp.staticTexts
            .matching(NSPredicate(format: "label CONTAINS %@ OR label CONTAINS %@", "−", "：0 目"))
            .firstMatch
        XCTAssertTrue(score.waitForExistence(timeout: 120), "等 KataGo 算完并显示得分")
        attach(scoreApp, named: "上架截图-02-打分")
        scoreApp.terminate()

        // 03 对弈数子：和 AI 下一手，点“结束，数子”，棋盘上标出每个点归谁。
        let gameApp = XCUIApplication()
        gameApp.launch()
        gameApp.buttons["对弈"].tap()
        let gameBoard = boardElement(in: gameApp)
        XCTAssertTrue(gameBoard.waitForExistence(timeout: 10))
        let corner = gameBoard.coordinate(withNormalizedOffset: CGVector(dx: 2.75 / 9.5, dy: 2.75 / 9.5))
        corner.tap()
        corner.tap()

        let countButton = gameApp.buttons["结束，数子"]
        XCTAssertTrue(countButton.waitForExistence(timeout: 10))
        // 等 AI 应完，按钮可用再点。
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: countButton)
        XCTAssertEqual(XCTWaiter().wait(for: [ready], timeout: 120), .completed)
        countButton.tap()
        let count = gameApp.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "数子：")).firstMatch
        XCTAssertTrue(count.waitForExistence(timeout: 120), "等数子结果")
        attach(gameApp, named: "上架截图-03-对弈")
    }

    @MainActor
    private func boardElement(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", "棋盘，"))
            .firstMatch
    }

    @MainActor
    private func attach(_ app: XCUIApplication, named name: String) {
        // 截图的 UIImage 带着方向标记，size 却是没转过的；直接画会横过去、还留黑边。
        // 按显示方向建画布再画，opaque 同时去掉透明通道（App Store 不接受带透明的截图）。
        let image = app.screenshot().image
        let quarterTurned = switch image.imageOrientation {
        case .left, .right, .leftMirrored, .rightMirrored: true
        default: false
        }
        let displaySize = quarterTurned
            ? CGSize(width: image.size.height, height: image.size.width)
            : image.size
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: displaySize, format: format)
        let upright = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: displaySize))
        }
        XCTAssertLessThan(upright.size.width, upright.size.height, "上架截图应该是竖屏")
        let attachment = XCTAttachment(image: upright)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
