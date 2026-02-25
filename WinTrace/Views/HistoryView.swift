//
//  HistoryView.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameSession.startTime, order: .reverse)
    private var allSessions: [GameSession]
    
    @State private var showDeleteConfirm = false
    @State private var sessionToDelete: GameSession?
    
    private var completedSessions: [GameSession] {
        allSessions.filter { !$0.isActive }
    }
    
    private var groupedSessions: [(String, [GameSession])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        
        let grouped = Dictionary(grouping: completedSessions) { session in
            formatter.string(from: session.startTime)
        }
        
        return grouped.sorted { a, b in
            a.value.first?.startTime ?? Date() > b.value.first?.startTime ?? Date()
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if completedSessions.isEmpty {
                    emptyView
                } else {
                    sessionList
                }
            }
            .navigationTitle("历史记录")
            .alert("确认删除", isPresented: $showDeleteConfirm) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    if let session = sessionToDelete {
                        deleteSession(session)
                    }
                }
            } message: {
                Text("删除后无法恢复，确定要删除这场牌局记录吗？")
            }
        }
    }
    
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.badge.xmark")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text("暂无历史记录")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("完成一场牌局后将在这里显示")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
    }
    
    private var sessionList: some View {
        List {
            ForEach(groupedSessions, id: \.0) { month, sessions in
                Section(month) {
                    ForEach(sessions) { session in
                        NavigationLink(destination: SessionDetailView(session: session)) {
                            sessionRow(session)
                        }
                    }
                    .onDelete { offsets in
                        if let index = offsets.first {
                            sessionToDelete = sessions[index]
                            showDeleteConfirm = true
                        }
                    }
                }
            }
            
            // 月份统计
            if !completedSessions.isEmpty {
                Section {
                    HStack {
                        Text("总计 \(completedSessions.count) 场")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        let totalNet = completedSessions.reduce(0.0) { $0 + $1.netResult }
                        Text(formatAmount(totalNet))
                            .font(.subheadline.bold())
                            .foregroundStyle(totalNet >= 0 ? .green : .red)
                    }
                }
            }
        }
    }
    
    private func sessionRow(_ session: GameSession) -> some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(session.startTime.zhMonthDay())
                            .font(.headline)
                        Text(session.startTime.zhWeekdayShort())
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.1))
                            .foregroundStyle(.blue)
                            .clipShape(Capsule())
                    }
                    
                    HStack(spacing: 12) {
                        Text("\(session.startTime.zhHourMinute()) - \((session.endTime ?? Date()).zhHourMinute())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(session.durationText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                Text(formatAmount(session.netResult))
                    .font(.title3.bold())
                    .foregroundStyle(session.netResult >= 0 ? .green : .red)
            }
            
            HStack(spacing: 16) {
                Label("现金 \(formatAmount(session.totalCashChange))", systemImage: "dollarsign.circle")
                    .font(.caption)
                    .foregroundStyle(session.totalCashChange >= 0 ? .green : .red)
                
                Label("微信 \(formatAmount(session.totalWeChatChange))", systemImage: "message.circle")
                    .font(.caption)
                    .foregroundStyle(session.totalWeChatChange >= 0 ? .green : .red)
                
                Spacer()
                
                Text("\(session.transactions?.count ?? 0)笔")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            if !session.note.isEmpty {
                HStack {
                    Text(session.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func deleteSession(_ session: GameSession) {
        withAnimation {
            modelContext.delete(session)
        }
    }
    
    private func formatAmount(_ amount: Double) -> String {
        if amount > 0 {
            return "+\(String(format: "%.0f", amount))"
        } else if amount == 0 {
            return "0"
        } else {
            return String(format: "%.0f", amount)
        }
    }
}

#Preview {
    HistoryView()
        .modelContainer(for: [GameSession.self, Transaction.self], inMemory: true)
}
