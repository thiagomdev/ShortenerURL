//
//  InputSection.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/4/26.
//

import SwiftUI

struct InputSection: View {
    @ObservedObject var viewModel: MainViewModel
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cole ou digite a URL para encurtar:")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("https://exemplo.com".description, text: $viewModel.inputURLString)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .autocorrectionDisabled(true)
                    .focused($isTextFieldFocused)
                    .accessibilityIdentifier("urlTextField")

                Button(action: {
                    Task {
                        isTextFieldFocused = false
                        await viewModel.shortenCurrentURL()
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Encurtar")
                            .fontWeight(.semibold)
                    }
                }
                .accessibilityIdentifier("actionButton")
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canSubmit)
                .accessibilityIdentifier("shortenButton")
            }
        }
    }
}
