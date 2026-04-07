//
//  MainViewModelTests.swift
//  MainViewModelTests
//
//  Created by Thiago Monteiro on 3/3/26.
//

import Testing
import Foundation
@testable import ShortenerURL

@Suite
final class MainViewModelTests {
    @Test
    func testShortenWithValidURLAppendsToHistoryAndClearsInput() async {
        let link = ShortenerDTOLink.sample(original: "https://example.com", short: "https://sho.rt/xyz")
        let service = MockShortenerService(mode: .success(link))
        let viewModel = await MainViewModel(service: service)
        await MainActor.run { viewModel.inputURLString = link.originalURL.absoluteString }

        await viewModel.shortenCurrentURL()

        await MainActor.run {
            #expect(viewModel.errorMessage == nil)
            #expect(viewModel.isLoading == false)
            #expect(viewModel.history.count == 1)
            let first = try! #require(viewModel.history.first)
            #expect(first.originalURL == link.originalURL)
            #expect(first.shortURL == link.shortURL)
            #expect(viewModel.inputURLString.isEmpty)
        }
    }

    @Test
    func testShortenWithServiceFailureSetsError() async {
        enum DummyError: Error { case failed }
        let service = MockShortenerService(mode: .failure(DummyError.failed))
        let viewModel = await MainViewModel(service: service)
        await MainActor.run { viewModel.inputURLString = "https://valid.com" }

        await viewModel.shortenCurrentURL()

        await MainActor.run {
            #expect(viewModel.history.isEmpty)
            #expect(viewModel.errorMessage != nil)
            #expect(viewModel.isLoading == false)
        }
    }
}

extension ShortenerDTOLink {
    static func sample(original: String = "https://nubank.com.br", short: String = "https://sho.rt/a1b2") -> ShortenerDTOLink {
        return ShortenerDTOLink(
            id: UUID().uuidString,
            originalURL: URL(string: original)!,
            shortURL: URL(string: short)!,
            createdAt: .now
        )
    }
}
