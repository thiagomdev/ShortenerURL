//
//  MockShortenerService.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/4/26.
//

import Foundation
@testable import ShortenerURL

struct MockShortenerService: ShortenerServiceProtocol {
    enum Mode {
        case success(ShortenerDTOLink)
        case failure(Error)
    }

    var mode: Mode

    func shorten(url: URL) async throws -> ShortenerDTOLink {
        switch mode {
        case .success(let link):
            return link
        case .failure(let error):
            throw error
        }
    }
}
