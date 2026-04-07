//
//  ShortenerURLUITests.swift
//  ShortenerURLUITests
//
//  Created by Thiago Monteiro on 3/3/26.
//


import XCTest

final class ShortenerURLUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testShortenFlowWithMockService() throws {
        let app = XCUIApplication()
        app.launchArguments.append("-UITestMock")
        app.launch()

        let textField = app.textFields["urlTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 2))

        textField.tap()
        textField.typeText("https://www.nubank.com.br")

        let button = app.buttons["shortenButton"]
        XCTAssertTrue(button.exists)
        button.tap()

        XCUIDevice.shared.orientation = .landscapeLeft
        XCUIDevice.shared.orientation = .landscapeRight
        XCUIDevice.shared.orientation = .portrait
        XCUIDevice.shared.orientation = .portraitUpsideDown
    }
}
