//
//  HistorySection.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/4/26.
//

import SwiftUI

struct HistorySection: View {
    @ObservedObject var viewModel: MainViewModel
    @Environment(\.openURL) private var openURL
    
    var body: some View {
        Group {
            if viewModel.history.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "link")
                        .font(.system(size: 32))
                        .foregroundStyle(.secondary)
                    Text("Nenhum link encurtado ainda")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Text("Os links encurtados recentemente aparecerão aqui.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    Section("Recentes") {
                        ForEach(viewModel.history) { item in
                            Button {
                                openURL(item.shortURL)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.originalURL.absoluteString)
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)

                                    Text(item.shortURL.absoluteString)
                                        .font(.body)
                                        .foregroundStyle(.blue)
                                        .lineLimit(1)
                                        .accessibilityIdentifier("shortURLLabel_\(item.id)")
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("linkRow_\(item.id)")
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
}
