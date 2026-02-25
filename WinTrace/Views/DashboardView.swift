//
//  DashboardView.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameSession.startTime, order: .reverse)
    private var allSessions: [GameSession]
    
    @State private var selectedPeriod: StatsPeriod = .all
    
    enum StatsPeriod: String, CaseIterable {
        case week = "本周"
        case month = "本月"
        case all = "全部"
    }
    
    private var filteredSessions: [GameSession] {
        let calendar = Calendar.current
        let now = Date()
        
        switch selectedPeriod {
        case .week:
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            return allSessions.filter { $0.startTime >= weekStart && !$0.isActive }
        case .month:
            let monthStart = calendar.dateInterval(of: .month, for: now)?.start ?? now
            return allSessions.filter { $0.startTime >= monthStart && !$0.isActive }
        case .all:
            return allSessions.filter { !$0.isActive }
        }
    }
    
    private var totalNet: Double {
        filteredSessions.reduce(0) { $0 + $1.netResult }
    }
    
    private var totalWin: Double {
        filteredSessions.reduce(0) { $0 + $1.totalWin }
    }
    
    private var totalLoss: Double {
        filteredSessions.reduce(0) { $0 + $1.totalLoss }
    }
    
    private var totalCashNet: Double {
        filteredSessions.reduce(0) { $0 + $1.totalCashChange }
    }
    
    private var totalWeChatNet: Double {
        filteredSessions.reduce(0) { $0 + $1.totalWeChatChange }
    }
    
    private var winRate: Double {
        let total = filteredSessions.count
        guard total > 0 else { return 0 }
        let wins = filteredSessions.filter { $0.netResult > 0 }.count
        return Double(wins) / Double(total) * 100
    }
    
    private var avgPerSession: Double {
        guard !filteredSessions.isEmpty else { return 0 }
        return totalNet / Double(filteredSessions.count)
    }
    
    private var bestWin: Double {
        filteredSessions.map { $0.netResult }.max() ?? 0
    }
    
    private var worstLoss: Double {
        filteredSessions.map { $0.netResult }.min() ?? 0
    }
    
    /// 当前连胜/连败（正=连胜, 负=连败）
    private var currentStreak: Int {
        var streak = 0
        for session in filteredSessions {
            if session.netResult > 0 {
                if streak >= 0 { streak += 1 } else { break }
            } else if session.netResult < 0 {
                if streak <= 0 { streak -= 1 } else { break }
            } else {
                break
            }
        }
        return streak
    }
    
    private var streakText: String {
        if currentStreak > 0 {
            return "连胜\(currentStreak)场"
        } else if currentStreak < 0 {
            return "连败\(-currentStreak)场"
        } else {
            return "无连胜/败"
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // 时间筛选
                    Picker("统计周期", selection: $selectedPeriod) {
                        ForEach(StatsPeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // 总盈亏卡片
                    netResultCard
                    
                    // 详细统计
                    HStack(spacing: 12) {
                        statCard(title: "总赢", value: totalWin, color: .green)
                        statCard(title: "总输", value: totalLoss, color: .red)
                    }
                    .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        statCard(title: "现金净额", value: totalCashNet, color: totalCashNet >= 0 ? .green : .red)
                        statCard(title: "微信净额", value: totalWeChatNet, color: totalWeChatNet >= 0 ? .green : .red)
                    }
                    .padding(.horizontal)
                    
                    // 场次与胜率
                    HStack(spacing: 12) {
                        infoCard(title: "总场次", value: "\(filteredSessions.count)", icon: "gamecontroller.fill")
                        infoCard(title: "胜率", value: String(format: "%.0f%%", winRate), icon: "trophy.fill")
                    }
                    .padding(.horizontal)
                    
                    // 进阶统计：场均、连胜、单场最高
                    HStack(spacing: 12) {
                        infoCard(title: "场均盈亏", value: formatAmount(avgPerSession), icon: "chart.line.uptrend.xyaxis")
                        infoCard(title: "当前状态", value: streakText, icon: "flame.fill")
                    }
                    .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        statCard(title: "单场最高赢", value: bestWin > 0 ? bestWin : 0, color: .green)
                        statCard(title: "单场最高输", value: worstLoss < 0 ? worstLoss : 0, color: .red)
                    }
                    .padding(.horizontal)
                    
                    // 最近记录
                    if !allSessions.prefix(5).isEmpty {
                        recentSessionsSection
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("WinTrace")
        }
    }
    
    // MARK: - 子视图
    
    private var netResultCard: some View {
        VStack(spacing: 8) {
            Text("净盈亏")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text(formatAmount(totalNet))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(totalNet >= 0 ? .green : .red)
            
            Text(selectedPeriod.rawValue)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    private func statCard(title: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Text(formatAmount(value))
                .font(.title2.bold())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private func infoCard(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(.blue)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Text(value)
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("最近牌局")
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal)
            
            ForEach(Array(allSessions.prefix(5))) { session in
                recentSessionRow(session)
            }
        }
        .padding(.top, 8)
    }
    
    private func recentSessionRow(_ session: GameSession) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(session.startTime.zhMonthDayTime())
                        .font(.subheadline)
                    if session.isActive {
                        Text("进行中")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue.opacity(0.2))
                            .foregroundStyle(.blue)
                            .clipShape(Capsule())
                    }
                }
                Text(session.durationText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatAmount(session.netResult))
                    .font(.headline)
                    .foregroundStyle(session.netResult >= 0 ? .green : .red)
                
                HStack(spacing: 8) {
                    Label(formatAmount(session.totalCashChange), systemImage: "dollarsign.circle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Label(formatAmount(session.totalWeChatChange), systemImage: "message.circle")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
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
    DashboardView()
        .modelContainer(for: [GameSession.self, Transaction.self], inMemory: true)
}
