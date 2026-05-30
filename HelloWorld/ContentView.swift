//
//  ContentView.swift
//  HelloWorld
//
//  Created by Hemal on 30/05/2026.
//

import SwiftUI

struct ContentView: View {
    /// Every `.gif` bundled with the app, sorted by file name.
    /// Just drop GIF files into the `HelloWorld` folder and they show up here.
    private let gifNames: [String] = ContentView.bundledGIFNames()

    /// Index of the GIF currently on screen.
    @State private var index = 0

    var body: some View {
        VStack(spacing: 24) {
            if gifNames.isEmpty {
                ContentUnavailableView(
                    "No GIFs yet",
                    systemImage: "photo.on.rectangle.angled",
                    description: Text("Add .gif files to the HelloWorld folder to get started.")
                )
            } else {
                Text("GIF \(index + 1) of \(gifNames.count)")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                GIFImage(name: gifNames[index])
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
                    .id(gifNames[index]) // restart animation cleanly on change

                HStack(spacing: 16) {
                    Button {
                        showPrevious()
                    } label: {
                        Label("Previous", systemImage: "chevron.left")
                    }
                    .buttonStyle(.bordered)

                    Button {
                        showNext()
                    } label: {
                        Label("Next", systemImage: "chevron.right")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding()
    }

    /// Advance to the next GIF, wrapping back to the first after the last.
    private func showNext() {
        guard !gifNames.isEmpty else { return }
        index = (index + 1) % gifNames.count
    }

    /// Go to the previous GIF, wrapping to the last before the first.
    private func showPrevious() {
        guard !gifNames.isEmpty else { return }
        index = (index - 1 + gifNames.count) % gifNames.count
    }

    /// Discovers all GIF resources bundled in the app, sorted by name.
    private static func bundledGIFNames() -> [String] {
        let urls = Bundle.main.urls(forResourcesWithExtension: "gif", subdirectory: nil) ?? []
        return urls
            .map { $0.deletingPathExtension().lastPathComponent }
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }
}

#Preview {
    ContentView()
}
