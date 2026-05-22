//
//  ContentView.swift
//  DreamWeaver
//
//  Created by Gazza on 22. 5. 2026..
//

import SwiftUI
import SwiftData

struct ContentView: View {
    let reconstructionService: DreamReconstructionService
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            DreamGradient.background
                .ignoresSafeArea()

            ParticleBackgroundView()
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                CaptureView(reconstructionService: reconstructionService)
                    .tabItem {
                        Image(systemName: "moon.fill")
                        Text("Capture")
                    }
                    .tag(0)

                TimelineView()
                    .tabItem {
                        Image(systemName: "waveform")
                        Text("Timeline")
                    }
                    .tag(1)

                LibraryView()
                    .tabItem {
                        Image(systemName: "books.vertical.fill")
                        Text("Library")
                    }
                    .tag(2)

                InsightsView()
                    .tabItem {
                        Image(systemName: "chart.bar.fill")
                        Text("Insights")
                    }
                    .tag(3)
            }
            .tint(.neonCyan)
        }
    }
}

#Preview {
    ContentView(reconstructionService: MockDreamReconstructionService())
}
