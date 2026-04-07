//
//  MainViewModel.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/3/26.
//

import SwiftUI
import Combine
import Foundation

@MainActor
final class MainViewModel: ObservableObject {
    
    @Published var inputURLString: String = ""
    @Published private(set) var history: [ShortenerDTOLink] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    var hasError: Bool {
        errorMessage != nil
    }

    private let service: ShortenerServiceProtocol

    init(service: ShortenerServiceProtocol) {
        self.service = service
    }

    var canSubmit: Bool {
        guard !isLoading else { return false }
        return URL(string: inputURLString.trimmingCharacters(in: .whitespacesAndNewlines)) != nil
    }

    func shortenCurrentURL() async {
        let trimmed = inputURLString.trimmingCharacters(in: .whitespacesAndNewlines)

        guard let url = URL(string: trimmed) else {
            errorMessage = ShortenerServiceError.invalidURL.errorDescription
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let link = try await service.shorten(url: url)
            history.insert(link, at: 0)
            inputURLString = ""
        } catch {
            if let serviceError = error as? ShortenerServiceError {
                errorMessage = serviceError.errorDescription
            } else {
                errorMessage = ShortenerServiceError.network.errorDescription
            }
        }

        isLoading = false
    }

    func clearError() {
        errorMessage = nil
    }
}
