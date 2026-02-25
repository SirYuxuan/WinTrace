//
//  ActiveSessionView.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct ActiveSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<GameSession> { $0.isActive == true })
    private var activeSessions: [GameSession]
    
    @Query(sort: \GameSession.startTime, order: .reverse)
    private var allSessions: [GameSession]
    
    @State private var showNewSessionSheet = false
    @State private var showEndConfirm = false
    @State private var showAddTransaction = false
    @State private var transactionType: TransactionType = .cash
    @State private var transactionAmount: String = ""
    @State private var isWin: Bool = true
    @State private var transactionNote: String = ""
    @State private var showUndoToast = false
    @State private var lastDeletedInfo: String = ""
    
    private var activeSession: GameSession? {
        activeSessions.first
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if let session = activeSession {
                    activeSessionContent(session)
                } else {
                    noSessionView
                }
            }
            .navigationTitle("当前牌局")
            .sheet(isPresented: $showNewSessionSheet) {
                NewSessionSheet(lastSession: allSessions.first(where: { !$0.isActive }))
            }
            .sheet(isPresented: $showAddTransaction) {
                addTransactionSheet
            }
            .alert("结束牌局", isPresented: $showEndConfirm) {
                Button("取消", role: .cancel) {}
                Button("结束", role: .destructive) {
                    endSession()
                }
            } message: {
                if let session = activeSession {
                    Text("当前净盈亏: \(formatAmount(session.netResult))\n确定要结束这场牌局吗？")
                }
            }
            .overlay(alignment: .bottom) {
                if showUndoToast {
                    Text("已撤销: \(lastDeletedInfo)")
                        .font(.subheadline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .shadow(radius: 4)
                        .padding(.bottom, 20)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.3), value: showUndoToast)
        }
    }
    
    // MARK: - 无牌局视图
    
    private var noSessionView: some View {
        VStack(spacing: 20) {
            Image(systemName: "suit.spade.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("暂无进行中的牌局")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            Text("开始一场新牌局来记录你的输赢")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
            
            Button {
                showNewSessionSheet = true
            } label: {
                Label("开始新牌局", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: 240)
                    .background(.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
    
    // MARK: - 活跃牌局内容
    
    private func activeSessionContent(_ session: GameSession) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                // 牌局状态头部
                sessionHeader(session)
                
                // 当前余额卡片
                balanceCards(session)
                
                // 撤销上一笔按钮
                if !(session.transactions?.isEmpty ?? true) {
                    undoLastButton(session)
                }
                
                // 快速操作按钮
                quickActions(session)
                
                // 交易记录
                transactionList(session)
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("结束牌局") {
                    showEndConfirm = true
                }
                .foregroundStyle(.red)
            }
        }
    }
    
    // MARK: - 牌局头部
    
    private func sessionHeader(_ session: GameSession) -> some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(.green)
                    .frame(width: 8, height: 8)
                Text("进行中")
                    .font(.caption)
                    .foregroundStyle(.green)
                Spacer()
                Text("开始于 \(session.startTime.zhHourMinute())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            // 净盈亏
            VStack(spacing: 4) {
                Text("净盈亏")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(formatAmount(session.netResult))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(session.netResult >= 0 ? .green : .red)
            }
            .padding(.vertical, 8)
            
            Text("已进行 \(session.durationText)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    // MARK: - 余额卡片
    
    private func balanceCards(_ session: GameSession) -> some View {
        HStack(spacing: 12) {
            // 现金
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundStyle(.orange)
                    Text("现金")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Text(String(format: "%.0f", session.currentCash))
                    .font(.title3.bold())
                
                HStack(spacing: 4) {
                    Text("初始: \(String(format: "%.0f", session.startingCash))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(formatAmount(session.totalCashChange))
                        .font(.caption2.bold())
                        .foregroundStyle(session.totalCashChange >= 0 ? .green : .red)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // 微信
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "message.circle.fill")
                        .foregroundStyle(.green)
                    Text("微信")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Text(String(format: "%.0f", session.currentWeChat))
                    .font(.title3.bold())
                
                HStack(spacing: 4) {
                    Text("初始: \(String(format: "%.0f", session.startingWeChat))")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(formatAmount(session.totalWeChatChange))
                        .font(.caption2.bold())
                        .foregroundStyle(session.totalWeChatChange >= 0 ? .green : .red)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.horizontal)
    }
    
    // MARK: - 快速操作
    
    private func quickActions(_ session: GameSession) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("快速记录")
                    .font(.headline)
                Spacer()
                Button {
                    showAddTransaction = true
                } label: {
                    Label("自定义", systemImage: "square.and.pencil")
                        .font(.caption)
                }
            }
            .padding(.horizontal)
            
            // 现金快速按钮
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundStyle(.orange)
                    Text("现金")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                
                HStack(spacing: 8) {
                    quickButton(amount: 50, type: .cash, session: session, isWin: true)
                    quickButton(amount: 100, type: .cash, session: session, isWin: true)
                    quickButton(amount: 200, type: .cash, session: session, isWin: true)
                    quickButton(amount: 500, type: .cash, session: session, isWin: true)
                }
                
                HStack(spacing: 8) {
                    quickButton(amount: 50, type: .cash, session: session, isWin: false)
                    quickButton(amount: 100, type: .cash, session: session, isWin: false)
                    quickButton(amount: 200, type: .cash, session: session, isWin: false)
                    quickButton(amount: 500, type: .cash, session: session, isWin: false)
                }
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            
            // 微信快速按钮
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "message.circle.fill")
                        .foregroundStyle(.green)
                    Text("微信")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                
                HStack(spacing: 8) {
                    quickButton(amount: 50, type: .wechat, session: session, isWin: true)
                    quickButton(amount: 100, type: .wechat, session: session, isWin: true)
                    quickButton(amount: 200, type: .wechat, session: session, isWin: true)
                    quickButton(amount: 500, type: .wechat, session: session, isWin: true)
                }
                
                HStack(spacing: 8) {
                    quickButton(amount: 50, type: .wechat, session: session, isWin: false)
                    quickButton(amount: 100, type: .wechat, session: session, isWin: false)
                    quickButton(amount: 200, type: .wechat, session: session, isWin: false)
                    quickButton(amount: 500, type: .wechat, session: session, isWin: false)
                }
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
        }
    }
    
    private func quickButton(amount: Double, type: TransactionType, session: GameSession, isWin: Bool) -> some View {
        Button {
            addTransaction(amount: isWin ? amount : -amount, type: type, session: session)
        } label: {
            Text("\(isWin ? "+" : "-")\(Int(amount))")
                .font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isWin ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                .foregroundStyle(isWin ? .green : .red)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
    
    // MARK: - 交易记录列表
    
    private func transactionList(_ session: GameSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("记录明细")
                    .font(.headline)
                Spacer()
                Text("共\(session.transactions?.count ?? 0)笔")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            
            if session.transactions?.isEmpty ?? true {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("暂无记录")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                let sortedTransactions = (session.transactions ?? []).sorted { $0.timestamp > $1.timestamp }
                ForEach(sortedTransactions) { transaction in
                    transactionRow(transaction, session: session)
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func transactionRow(_ transaction: Transaction, session: GameSession) -> some View {
        HStack {
            Image(systemName: transaction.type.icon)
                .foregroundStyle(transaction.type == .cash ? .orange : .green)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.type.rawValue)
                    .font(.subheadline)
                Text(transaction.timestamp.zhHourMinuteSecond())
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            if !transaction.note.isEmpty {
                Text(transaction.note)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text(transaction.displayAmount)
                .font(.headline)
                .foregroundStyle(transaction.isWin ? .green : .red)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .contextMenu {
            Button(role: .destructive) {
                deleteTransaction(transaction, from: session)
            } label: {
                Label("删除此记录", systemImage: "trash")
            }
        }
    }
    
    // MARK: - 自定义金额弹窗
    
    private var addTransactionSheet: some View {
        NavigationStack {
            Form {
                Section("交易类型") {
                    Picker("类型", selection: $transactionType) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    Picker("输赢", selection: $isWin) {
                        Text("赢 💰").tag(true)
                        Text("输 📉").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("金额") {
                    TextField("输入金额", text: $transactionAmount)
                        .keyboardType(.decimalPad)
                        .font(.title2)
                }
                
                Section("备注（可选）") {
                    TextField("添加备注", text: $transactionNote)
                }
            }
            .navigationTitle("记录输赢")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        showAddTransaction = false
                        resetTransactionForm()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("确认") {
                        if let session = activeSession,
                           let amount = Double(transactionAmount), amount > 0 {
                            let finalAmount = isWin ? amount : -amount
                            addTransaction(amount: finalAmount, type: transactionType, note: transactionNote, session: session)
                            showAddTransaction = false
                            resetTransactionForm()
                        }
                    }
                    .disabled(Double(transactionAmount) == nil || Double(transactionAmount)! <= 0)
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - 操作方法
    
    private func addTransaction(amount: Double, type: TransactionType, note: String = "", session: GameSession) {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        withAnimation {
            let transaction = Transaction(amount: amount, type: type, note: note, session: session)
            modelContext.insert(transaction)
            if session.transactions == nil {
                session.transactions = []
            }
            session.transactions?.append(transaction)
        }
    }
    
    private func undoLastButton(_ session: GameSession) -> some View {
        Button {
            if let last = (session.transactions ?? []).sorted(by: { $0.timestamp > $1.timestamp }).first {
                let info = "\(last.type.rawValue) \(last.displayAmount)"
                deleteTransaction(last, from: session)
                lastDeletedInfo = info
                showUndoToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    showUndoToast = false
                }
            }
        } label: {
            HStack {
                Image(systemName: "arrow.uturn.backward.circle.fill")
                Text("撤销上一笔")
                    .font(.subheadline)
                if let last = (session.transactions ?? []).sorted(by: { $0.timestamp > $1.timestamp }).first {
                    Text("(\(last.type.rawValue) \(last.displayAmount))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(.orange.opacity(0.12))
            .foregroundStyle(.orange)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(.horizontal)
    }
    
    private func deleteTransaction(_ transaction: Transaction, from session: GameSession) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        withAnimation {
            session.transactions?.removeAll { $0.id == transaction.id }
            modelContext.delete(transaction)
        }
    }
    
    private func endSession() {
        guard let session = activeSession else { return }
        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.success)
        withAnimation {
            session.endSession()
        }
    }
    
    private func resetTransactionForm() {
        transactionAmount = ""
        transactionNote = ""
        transactionType = .cash
        isWin = true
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
    ActiveSessionView()
        .modelContainer(for: [GameSession.self, Transaction.self], inMemory: true)
}
