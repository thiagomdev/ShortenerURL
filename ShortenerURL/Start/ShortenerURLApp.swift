//
//  ShortenerURLApp.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/3/26.
//

import SwiftUI

@main
struct ShortenerURLApp: App {
    @StateObject private var viewModel: MainViewModel

    init() {
        if ProcessInfo.processInfo.arguments.contains("-UITestMock") {
            _viewModel = StateObject(
                wrappedValue: MainViewModel(service: ShortenerAPIService())
            )
        } else {
            _viewModel = StateObject(
                wrappedValue: MainViewModel(service: ShortenerAPIService())
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            MainFactory.make()
        }
    }
}
