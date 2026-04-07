//
//  MainFactory.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/5/26.
//

import SwiftUI

enum MainFactory {
    static func make() -> some View {
        let service = ShortenerAPIService()
        let viewModel = MainViewModel(service: service)
        let view = MainContentView(viewModel: viewModel)
        return view
    }
}
