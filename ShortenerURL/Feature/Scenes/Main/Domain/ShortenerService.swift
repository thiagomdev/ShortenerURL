//
//  ShortenerAPIService.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/3/26.
//

import Foundation

protocol ShortenerServiceProtocol {
    func shorten(url: URL) async throws -> ShortenerDTOLink
}

enum ShortenerServiceError: LocalizedError, Equatable {
    case invalidURL
    case network
    case decoding
    case server(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "A URL informada é inválida."
        case .network:
            return "Não foi possível se conectar ao servidor."
        case .decoding:
            return "Resposta do servidor em formato inesperado."
        case let .server(statusCode):
            return "Erro do servidor (\(statusCode))."
        }
    }
}

final class ShortenerAPIService: ShortenerServiceProtocol {
    private struct ResponseDTO: Decodable {
        struct LinksDTO: Decodable {
            let selfLink: String
            let short: String

            private enum CodingKeys: String, CodingKey {
                case selfLink = "self"
                case short
            }
        }

        let alias: String
        let links: LinksDTO

        private enum CodingKeys: String, CodingKey {
            case alias
            case links = "_links"
        }
    }

    private let baseURL: String = "https://url-shortener-server.onrender.com/api/alias"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func shorten(url: URL) async throws -> ShortenerDTOLink {
        guard let strURL = URL(string: baseURL) else {
            throw ShortenerServiceError.invalidURL
        }
        var request = URLRequest(url: strURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let body: [String: String] = ["url": url.absoluteString]
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw ShortenerServiceError.network
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ShortenerServiceError.network
        }

        #if DEBUG
        if
            let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []),
            let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted]),
            let prettyString = String(data: prettyData, encoding: .utf8)
        {
            print(
                """
                [ShortenerAPIService]
                status: \(httpResponse.statusCode)
                body:
                \(prettyString)
                """
            )
        } else if let bodyString = String(data: data, encoding: .utf8) {
            print(
                """
                [ShortenerAPIService]
                status: \(httpResponse.statusCode)
                raw body:
                \(bodyString)
                """
            )
        } else {
            print("[ShortenerAPIService] status: \(httpResponse.statusCode) body: <non-utf8 data>")
        }
        #endif

        guard (200...299).contains(httpResponse.statusCode) else {
            throw ShortenerServiceError.server(statusCode: httpResponse.statusCode)
        }

        let dto: ResponseDTO
        do {
            dto = try JSONDecoder().decode(ResponseDTO.self, from: data)
        } catch {
            throw ShortenerServiceError.decoding
        }

        guard let originalURL = URL(string: dto.links.selfLink),
              let shortURL = URL(string: dto.links.short) else {
            throw ShortenerServiceError.decoding
        }

        return ShortenerDTOLink(
            id: dto.alias,
            originalURL: originalURL,
            shortURL: shortURL,
            createdAt: Date()
        )
    }
}
