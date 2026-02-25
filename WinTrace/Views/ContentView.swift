//
//  ContentView.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<GameSession> { $0.isActive == true })
    private var activeSessions: [GameSession]
    
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("总览", systemImage: "chart.bar.fill")
                }
            
            ActiveSessionView()
                .tabItem {
                    Label("牌局", systemImage: "suit.spade.fill")
                }
                .badge(activeSessions.isEmpty ? 0 : 1)
            
            HistoryView()
                .tabItem {
                    Label("历史", systemImage: "clock.fill")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape.fill")
                }
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [GameSession.self, Transaction.self], inMemory: true)
}
