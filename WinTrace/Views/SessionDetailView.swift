//
//  SessionDetailView.swift
//  WinTrace
//
//  Created by Sir丶雨轩 on 2026/2/15.
//

import SwiftUI
import SwiftData

struct SessionDetailView: View {
    @Bindable var session: GameSession
    @Environment(\.modelContext) private var modelContext

    @State private var showEditSession = false
    @State private var editingTransaction: Transaction? = nil
    @State private var showDeleteTransactionConfirm = false
    @State private var transactionToDelete: Transaction? = nil

    private var sortedTransactions: [Transaction] {
        (session.transactions ?? []).sorted { $0.timestamp > $1.timestamp }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 总结卡片
                summaryCard
                
                // 资金变化
                fundsCard
                
                // 交易时间线
                timelineSection
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("牌局详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showEditSession = true
                } label: {
                    Label("编辑牌局", systemImage: "pencil")
                }
            }
        }
        .sheet(isPresented: $showEditSession) {
            EditSessionSheet(session: session)
        }
        .sheet(item: $editingTransaction) { tx in
            EditTransactionSheet(transaction: tx)
        }
        .alert("确认删除记录", isPresented: $showDeleteTransactionConfirm) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                if let tx = transactionToDelete {
                    deleteTransaction(tx)
                }
            }
        } message: {
            if let tx = transactionToDelete {
                Text("删除 \(tx.type.rawValue) \(tx.displayAmount) 这条记录？")
            } else {
                Text("确认删除这条记录？")
            }
        }
    }
    
    // MARK: - 总结卡片
    
    private var summaryCard: some View {
        VStack(spacing: 12) {
            // 净盈亏
            VStack(spacing: 4) {
                Text("净盈亏")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(formatAmount(session.netResult))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(session.netResult >= 0 ? .green : .red)
            }
            
            Divider()
            
            // 时间信息
            HStack(spacing: 24) {
                VStack(spacing: 4) {
                    Text("开始时间")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(session.startTime.zhMonthDayTime())
                        .font(.caption)
                }
                
                VStack(spacing: 4) {
                    Text("结束时间")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    if let endTime = session.endTime {
                        Text(endTime.zhMonthDayTime())
                            .font(.caption)
                    } else {
                        Text("进行中")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    }
                }
                
                VStack(spacing: 4) {
                    Text("时长")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(session.durationText)
                        .font(.caption)
                }
            }
            
            if !session.note.isEmpty {
                Divider()
                HStack {
                    Image(systemName: "note.text")
                        .foregroundStyle(.secondary)
                    Text(session.note)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    // MARK: - 资金变化卡片
    
    private var fundsCard: some View {
        VStack(spacing: 12) {
            Text("资金变化")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                // 现金
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundStyle(.orange)
                        Text("现金")
                            .font(.subheadline)
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("初始")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.0f", session.startingCash))
                                .font(.subheadline)
                        }
                        
                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("最终")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.0f", session.currentCash))
                                .font(.subheadline.bold())
                        }
                    }
                    
                    Text(formatAmount(session.totalCashChange))
                        .font(.headline)
                        .foregroundStyle(session.totalCashChange >= 0 ? .green : .red)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                // 微信
                VStack(spacing: 8) {
                    HStack {
                        Image(systemName: "message.circle.fill")
                            .foregroundStyle(.green)
                        Text("微信")
                            .font(.subheadline)
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("初始")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.0f", session.startingWeChat))
                                .font(.subheadline)
                        }
                        
                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("最终")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(String(format: "%.0f", session.currentWeChat))
                                .font(.subheadline.bold())
                        }
                    }
                    
                    Text(formatAmount(session.totalWeChatChange))
                        .font(.headline)
                        .foregroundStyle(session.totalWeChatChange >= 0 ? .green : .red)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            // 赢输统计
            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text("总赢")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(formatAmount(session.totalWin))
                        .font(.subheadline.bold())
                        .foregroundStyle(.green)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                VStack(spacing: 4) {
                    Text("总输")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(formatAmount(session.totalLoss))
                        .font(.subheadline.bold())
                        .foregroundStyle(.red)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                
                VStack(spacing: 4) {
                    Text("笔数")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(session.transactions?.count ?? 0)")
                        .font(.subheadline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }
    
    // MARK: - 交易时间线
    
    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("交易明细")
                .font(.headline)
                .padding(.horizontal)
            
            if sortedTransactions.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "tray")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("暂无交易记录")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
            } else {
                ForEach(sortedTransactions) { transaction in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(transaction.isWin ? .green : .red)
                            .frame(width: 10, height: 10)

                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Image(systemName: transaction.type.icon)
                                    .font(.caption)
                                    .foregroundStyle(transaction.type == .cash ? .orange : .green)
                                Text(transaction.type.rawValue)
                                    .font(.subheadline)
                            }
                            Text(transaction.timestamp.zhMonthDayTime())
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            if !transaction.note.isEmpty {
                                Text(transaction.note)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer()

                        Text(transaction.displayAmount)
                            .font(.headline)
                            .foregroundStyle(transaction.isWin ? .green : .red)

                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal)
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                    .onTapGesture { editingTransaction = transaction }
                    .contextMenu {
                        Button {
                            editingTransaction = transaction
                        } label: {
                            Label("编辑", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            transactionToDelete = transaction
                            showDeleteTransactionConfirm = true
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func deleteTransaction(_ transaction: Transaction) {
        withAnimation {
            if session.transactions != nil {
                session.transactions?.removeAll { $0.id == transaction.id }
            }
            modelContext.delete(transaction)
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
    @Previewable @State var previewContainer: ModelContainer = {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: GameSession.self, Transaction.self, configurations: config)
        
        let session = GameSession(startingCash: 1000, startingWeChat: 500, note: "周末麻将局")
        container.mainContext.insert(session)
        
        let t1 = Transaction(amount: 200, type: .cash, session: session)
        container.mainContext.insert(t1)
        session.transactions?.append(t1)
        
        let t2 = Transaction(amount: -100, type: .wechat, session: session)
        container.mainContext.insert(t2)
        session.transactions?.append(t2)
        
        return container
    }()
    
    NavigationStack {
        if let session = try? previewContainer.mainContext.fetch(FetchDescriptor<GameSession>()).first {
            SessionDetailView(session: session)
        }
    }
    .modelContainer(previewContainer)
}
