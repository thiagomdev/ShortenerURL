//
//  MainContentView.swift
//  ShortenerURL
//
//  Created by Thiago Monteiro on 3/3/26.
//

import SwiftUI

struct MainContentView: View {
    @ObservedObject var viewModel: MainViewModel
    @FocusState private var isTextFieldFocused: Bool
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                InputSection(viewModel: viewModel)
                HistorySection(viewModel: viewModel)
            }
            .padding()
            .navigationTitle("URL Shortener")
            .alert("Erro", isPresented: Binding<Bool>(
                get: { viewModel.errorMessage != nil },
                set: { newValue in
                    if !newValue { viewModel.clearError() }
                }
            )) {
                Button("OK", role: .cancel) {
                    viewModel.clearError()
                }
                .accessibilityIdentifier("button-ok")
            } message: {
                Text(viewModel.errorMessage ?? "Ocorreu um erro inesperado.")
            }
        }
    }
}

#Preview {
    let service = ShortenerAPIService()
    let viewModel = MainViewModel(service: service)
    MainContentView(viewModel: viewModel)
}
